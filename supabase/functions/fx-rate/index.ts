// Funkcja fx-rate: kurs waluty na dany dzień (EBC przez frankfurter.dev), z pamięcią w tabeli fx_rates.
//
// POST { from: "EUR", to: "PLN", day?: "2026-12-09" } → { rate, rateDate }
import { createClient } from "@supabase/supabase-js";
import { frankfurterUrl, parseFrankfurter, parseQuery } from "./rates.ts";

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

  let body: unknown;
  try {
    body = await req.json();
  } catch {
    return json({ error: "bad_request" }, 400);
  }
  const today = new Date().toISOString().slice(0, 10);
  const q = parseQuery(body, today);
  if (!q) return json({ error: "bad_request" }, 400);
  if (q.from === q.to) return json({ rate: 1, rateDate: q.day });

  const { data: cached } = await admin
    .from("fx_rates")
    .select("rate, rate_date")
    .eq("day", q.day)
    .eq("base", q.from)
    .eq("quote", q.to)
    .maybeSingle();
  // Dzisiejszy kurs może się jeszcze zmienić (EBC publikuje ok. 16:00), więc go nie trzymamy na stałe.
  if (cached && q.day !== today) return json({ rate: Number(cached.rate), rateDate: cached.rate_date });

  let result = null;
  try {
    const res = await fetch(frankfurterUrl(q));
    if (res.ok) result = parseFrankfurter(await res.json(), q.to);
    else console.error("frankfurter", res.status, await res.text());
  } catch (e) {
    console.error("frankfurter", e);
  }
  if (!result) {
    if (cached) return json({ rate: Number(cached.rate), rateDate: cached.rate_date });
    return json({ error: "unavailable" }, 502);
  }

  await admin.from("fx_rates").upsert({
    day: q.day,
    base: q.from,
    quote: q.to,
    rate: result.rate,
    rate_date: result.rateDate,
    fetched_at: new Date().toISOString(),
  });
  return json(result);
});
