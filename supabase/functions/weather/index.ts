// Funkcja weather: prognoza (MET Norway) i średnie klimatyczne (NASA POWER) dla miejsca.
//
// POST z tokenem użytkownika (verify_jwt):
//   { action: "forecast", lat, lon } → { days: [...], source: "MET Norway" }
//   { action: "climate", lat, lon }  → { months: [...], source: "NASA POWER" }
// Obie odpowiedzi są pamiętane w bazie (weather_cache, climate_cache), więc źródła dostają mało zapytań.
// Sekret WEATHER_CONTACT (opcjonalny, zalecany): kontakt do User-Agent, którego wymaga MET Norway.
import { createClient } from "@supabase/supabase-js";
import {
  climateCell,
  expiresAt,
  forecastKey,
  metUrl,
  parseClimate,
  parseForecast,
  parseQuery,
  powerUrl,
  userAgent,
} from "./weather.ts";

const UA = userAgent(Deno.env.get("WEATHER_CONTACT"));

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

async function forecast(lat: number, lon: number): Promise<Response> {
  const k = forecastKey(lat, lon);
  const { data: cached } = await admin
    .from("weather_cache")
    .select("payload, expires_at, last_modified")
    .eq("key", k.key)
    .maybeSingle();
  if (cached && Date.parse(cached.expires_at) > Date.now()) return json(cached.payload);

  const headers: Record<string, string> = { "User-Agent": UA, "Accept-Encoding": "gzip" };
  if (cached?.last_modified) headers["If-Modified-Since"] = cached.last_modified;
  const res = await fetch(metUrl(k.lat, k.lon), { headers, signal: AbortSignal.timeout(10_000) });
  const expires = expiresAt(res.headers.get("Expires"), Date.now()).toISOString();
  if (res.status === 304 && cached) {
    await admin.from("weather_cache").update({ expires_at: expires, updated_at: new Date().toISOString() })
      .eq("key", k.key);
    return json(cached.payload);
  }
  if (!res.ok) {
    // Stara prognoza jest lepsza niż żadna.
    if (cached) return json(cached.payload);
    return json({ error: res.status === 429 ? "busy" : "upstream_error" }, res.status === 429 ? 503 : 502);
  }
  const days = parseForecast(await res.json(), lon);
  const payload = { days, source: "MET Norway" };
  await admin.from("weather_cache").upsert({
    key: k.key,
    payload,
    expires_at: expires,
    last_modified: res.headers.get("Last-Modified"),
    updated_at: new Date().toISOString(),
  });
  return json(payload);
}

async function climate(lat: number, lon: number): Promise<Response> {
  const cell = climateCell(lat, lon);
  const { data: cached } = await admin
    .from("climate_cache")
    .select("payload")
    .eq("lat", cell.lat)
    .eq("lon", cell.lon)
    .maybeSingle();
  if (cached) return json(cached.payload);

  const res = await fetch(powerUrl(cell.lat, cell.lon), { signal: AbortSignal.timeout(20_000) });
  if (!res.ok) return json({ error: res.status === 429 ? "busy" : "upstream_error" }, 502);
  const months = parseClimate(await res.json());
  if (!months) return json({ error: "upstream_error" }, 502);
  const payload = { months, source: "NASA POWER" };
  await admin.from("climate_cache").upsert({ lat: cell.lat, lon: cell.lon, payload }, { ignoreDuplicates: true });
  return json(payload);
}

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  if (req.method !== "POST") return json({ error: "method_not_allowed" }, 405);

  let body: unknown;
  try {
    body = await req.json();
  } catch {
    return json({ error: "bad_request" }, 400);
  }
  const q = parseQuery(body);
  if (!q) return json({ error: "bad_request" }, 400);
  try {
    return q.action === "forecast" ? await forecast(q.lat, q.lon) : await climate(q.lat, q.lon);
  } catch {
    return json({ error: "upstream_error" }, 502);
  }
});
