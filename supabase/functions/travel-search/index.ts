// Funkcja travel-search: wyszukiwarka lotów (Travelpayouts / Aviasales) i linki partnerskie.
//
// POST z tokenem użytkownika (verify_jwt):
//   { action: "places", term, language }                       → { places: [...] }
//   { action: "flights", origin, destination, departDate, returnDate?, currency, direct } → { offers: [...] }
//   { action: "link", url }                                    → { url } (link partnerski albo ten sam)
// Sekrety (ustawia Wika w panelu Supabase): TRAVELPAYOUTS_TOKEN, TRAVELPAYOUTS_MARKER, TRAVELPAYOUTS_TRS,
// opcjonalnie TRAVELPAYOUTS_MARKET. Bez nich „flights” odpowiada not_configured, a „link” zwraca zwykły link.
import {
  configFromEnv,
  flightsUrl,
  linkRequest,
  parseFlights,
  parseLink,
  parsePlaces,
  parseQuery,
  placesUrl,
} from "./travel.ts";

const config = configFromEnv((name) => Deno.env.get(name));

const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};

function json(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), { status, headers: { ...cors, "Content-Type": "application/json" } });
}

async function getJson(url: string, init?: RequestInit): Promise<unknown> {
  const res = await fetch(url, { ...init, signal: AbortSignal.timeout(10_000) });
  if (res.status === 429) throw new Error("busy");
  if (!res.ok) throw new Error(`http_${res.status}`);
  return await res.json();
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
    switch (q.action) {
      case "places":
        return json({ places: parsePlaces(await getJson(placesUrl(q))) });
      case "flights": {
        if (!config) return json({ error: "not_configured" }, 503);
        const raw = await getJson(flightsUrl(q, config), {
          headers: { "X-Access-Token": config.token, "Accept-Encoding": "gzip, deflate" },
        });
        return json({ offers: parseFlights(raw, q.currency) });
      }
      case "link": {
        if (!config?.trs) return json({ url: q.url });
        try {
          const { url, init } = linkRequest(q, config);
          return json({ url: parseLink(await getJson(url, init)) ?? q.url });
        } catch {
          return json({ url: q.url });
        }
      }
    }
  } catch (e) {
    const busy = e instanceof Error && e.message === "busy";
    return json({ error: busy ? "busy" : "upstream_error" }, busy ? 503 : 502);
  }
});
