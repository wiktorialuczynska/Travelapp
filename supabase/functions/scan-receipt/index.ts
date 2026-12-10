// Funkcja scan-receipt: odczytuje zdjęcie paragonu i zwraca dane wydatku do sprawdzenia w aplikacji.
//
// POST { image (base64), mimeType, language } z tokenem użytkownika
//   → { title, total, currency, category } albo { error }
// Zdjęcie trafia tylko do modelu AI i nie jest zapisywane. Limit: SCAN_DAILY_LIMIT skanów na dobę (domyślnie 30).
import { createClient } from "@supabase/supabase-js";
import { providerFromEnv, ScanError, ScanRequestSchema, toScanResult, type Usage } from "./receipt.ts";

const DAILY_LIMIT = Number(Deno.env.get("SCAN_DAILY_LIMIT") ?? "30");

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
  if (!ai) return json({ error: "not_configured" }, 503);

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
  const parsed = ScanRequestSchema.safeParse(body);
  if (!parsed.success) return json({ error: "bad_request" }, 400);

  const since = new Date(Date.now() - 24 * 60 * 60 * 1000).toISOString();
  const { count } = await admin
    .from("receipt_scans")
    .select("id", { count: "exact", head: true })
    .eq("user_id", userId)
    .gte("created_at", since);
  if ((count ?? 0) >= DAILY_LIMIT) return json({ error: "daily_limit" }, 429);

  let usage: Usage = { inputTokens: 0, outputTokens: 0 };
  try {
    const result = await ai.read(parsed.data);
    usage = result;
    const scan = toScanResult(result.receipt);
    return json(scan, "error" in scan ? 422 : 200);
  } catch (e) {
    if (!(e instanceof ScanError)) throw e;
    if (e.usage) usage = e.usage;
    const status = { busy: 503, refused: 422, ai_error: 502 }[e.code];
    return json({ error: e.code === "refused" ? "not_receipt" : e.code }, status);
  } finally {
    await admin.from("receipt_scans").insert({
      user_id: userId,
      model: `${ai.name}/${ai.model}`,
      input_tokens: usage.inputTokens,
      output_tokens: usage.outputTokens,
    });
  }
});
