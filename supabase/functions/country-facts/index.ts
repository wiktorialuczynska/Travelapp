// Funkcja country-facts: ciekawostki o kraju do zakładki „Czy wiesz, że…”.
//
// POST { country (ISO alfa-2), countryName, language } z tokenem użytkownika → { facts: [...] } albo { error }
// Ciekawostki są wspólne dla wszystkich: pierwsze zapytanie o kraj w danym języku pisze je modelem AI
// i zapisuje w tabeli country_facts, a kolejne czytają już z bazy (aplikacja czyta ją też sama).
// Limit nowych krajów: FACTS_DAILY_LIMIT na osobę na dobę (domyślnie 20).
import { createClient } from "@supabase/supabase-js";
import { cleanFacts, FactsError, FactsRequestSchema, providerFromEnv, type Usage } from "./facts.ts";

const DAILY_LIMIT = Number(Deno.env.get("FACTS_DAILY_LIMIT") ?? "20");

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
  const parsed = FactsRequestSchema.safeParse(body);
  if (!parsed.success) return json({ error: "bad_request" }, 400);
  const { country, language } = parsed.data;

  const { data: cached } = await admin
    .from("country_facts")
    .select("facts")
    .eq("country", country)
    .eq("language", language)
    .maybeSingle();
  if (cached) return json({ facts: cached.facts });

  if (!ai) return json({ error: "not_configured" }, 503);

  const since = new Date(Date.now() - 24 * 60 * 60 * 1000).toISOString();
  const { count } = await admin
    .from("fact_requests")
    .select("id", { count: "exact", head: true })
    .eq("user_id", userId)
    .gte("created_at", since);
  if ((count ?? 0) >= DAILY_LIMIT) return json({ error: "daily_limit" }, 429);

  let usage: Usage = { inputTokens: 0, outputTokens: 0 };
  try {
    const result = await ai.write(parsed.data);
    usage = result;
    const facts = cleanFacts(result.facts);
    if (facts.length === 0) return json({ error: "ai_error" }, 502);
    // Dwie osoby naraz: zostaje pierwszy zapis, obie dostają poprawne ciekawostki.
    await admin
      .from("country_facts")
      .upsert({ country, language, facts, model: `${ai.name}/${ai.model}` }, {
        onConflict: "country,language",
        ignoreDuplicates: true,
      });
    return json({ facts });
  } catch (e) {
    if (!(e instanceof FactsError)) throw e;
    if (e.usage) usage = e.usage;
    const status = { busy: 503, refused: 422, ai_error: 502 }[e.code];
    return json({ error: e.code }, status);
  } finally {
    await admin.from("fact_requests").insert({
      user_id: userId,
      country,
      language,
      model: `${ai.name}/${ai.model}`,
      input_tokens: usage.inputTokens,
      output_tokens: usage.outputTokens,
    });
  }
});
