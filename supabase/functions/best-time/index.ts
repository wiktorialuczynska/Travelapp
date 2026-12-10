// Funkcja best-time: „Kiedy najlepiej jechać?” – tłumy, ceny i atrakcje miesiąc po miesiącu.
//
// POST { place, country, lat, lon, language } z tokenem użytkownika → { summary, months: [...] } albo { error }
// Oceny są wspólne dla wszystkich: pierwsze zapytanie o miejsce (siatka ok. 10 km) w danym języku pisze je
// modelem AI i zapisuje w tabeli season_notes, kolejne czytają z bazy.
// Limit nowych miejsc: BEST_TIME_DAILY_LIMIT na osobę na dobę (domyślnie 20).
import { createClient } from "@supabase/supabase-js";
import { cellKey, cleanSeason, providerFromEnv, SeasonError, SeasonRequestSchema, type Usage } from "./season.ts";

const DAILY_LIMIT = Number(Deno.env.get("BEST_TIME_DAILY_LIMIT") ?? "20");

const ai = providerFromEnv((name) => Deno.env.get(name));

const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};

function json(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), { status, headers: { ...cors, "Content-Type": "application/json" } });
}

function adminKey(): string {
  const keys = Deno.env.get("SUPABASE_SECRET_KEYS");
  if (keys) return JSON.parse(keys)["default"];
  return Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
}

const admin = createClient(Deno.env.get("SUPABASE_URL")!, adminKey(), { auth: { persistSession: false } });

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  if (req.method !== "POST") return json({ error: "method_not_allowed" }, 405);

  const token = (req.headers.get("Authorization") ?? "").replace(/^Bearer\s+/i, "");
  const { data: userData } = await admin.auth.getUser(token);
  const userId = userData?.user?.id;
  if (!userId) return json({ error: "unauthorized" }, 401);

  let body: unknown;
  try {
    body = await req.json();
  } catch {
    return json({ error: "bad_request" }, 400);
  }
  const parsed = SeasonRequestSchema.safeParse(body);
  if (!parsed.success) return json({ error: "bad_request" }, 400);
  const { lat, lon, language, place } = parsed.data;
  const cell = cellKey(lat, lon);

  const { data: cached } = await admin
    .from("season_notes")
    .select("notes")
    .eq("cell", cell)
    .eq("language", language)
    .maybeSingle();
  if (cached) return json(cached.notes);

  if (!ai) return json({ error: "not_configured" }, 503);

  const since = new Date(Date.now() - 24 * 60 * 60 * 1000).toISOString();
  const { count } = await admin
    .from("season_requests")
    .select("id", { count: "exact", head: true })
    .eq("user_id", userId)
    .gte("created_at", since);
  if ((count ?? 0) >= DAILY_LIMIT) return json({ error: "daily_limit" }, 429);

  let usage: Usage = { inputTokens: 0, outputTokens: 0 };
  try {
    const result = await ai.write(parsed.data);
    usage = result;
    const notes = cleanSeason(result.season);
    if (!notes) return json({ error: "ai_error" }, 502);
    // Dwie osoby naraz: zostaje pierwszy zapis, obie dostają poprawne oceny.
    await admin
      .from("season_notes")
      .upsert({ cell, language, place, notes, model: `${ai.name}/${ai.model}` }, {
        onConflict: "cell,language",
        ignoreDuplicates: true,
      });
    return json(notes);
  } catch (e) {
    if (!(e instanceof SeasonError)) throw e;
    if (e.usage) usage = e.usage;
    const status = { busy: 503, refused: 422, ai_error: 502 }[e.code];
    return json({ error: e.code }, status);
  } finally {
    await admin.from("season_requests").insert({
      user_id: userId,
      cell,
      language,
      model: `${ai.name}/${ai.model}`,
      input_tokens: usage.inputTokens,
      output_tokens: usage.outputTokens,
    });
  }
});
