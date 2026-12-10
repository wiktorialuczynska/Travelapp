// Logika funkcji travel-search bez sieci i bez Deno.serve, żeby dało się ją testować.
//
// Dane: Travelpayouts (Aviasales). Ceny lotów pochodzą z Data API (aviasales/v3/prices_for_dates):
// to najtańsze bilety, które ktoś znalazł w ostatnich 48 godzinach, a nie ceny na żywo.
// Linki partnerskie (prowizja) robi links/v1/create, dopiero gdy ktoś stuknie „Sprawdź”.

export const API = "https://api.travelpayouts.com";
export const AUTOCOMPLETE = "https://autocomplete.travelpayouts.com/places2";

/** Języki aplikacji; autocomplete zna je wszystkie. */
export const LANGUAGES = ["pl", "en", "de", "es", "fr", "it", "uk"] as const;
export type Language = (typeof LANGUAGES)[number];

export const CURRENCIES = ["pln", "eur", "usd", "gbp", "uah", "chf", "czk"] as const;

/** Strony, na które wolno zrobić link partnerski (żeby funkcja nie podpisywała dowolnych adresów). */
export const PARTNER_HOSTS = [/^(www\.)?(aviasales|omio)\.(com|pl|de|es|fr|it|co\.uk|ua)$/];

export type Config = { token: string; marker: string; trs: string; market?: string };

export function configFromEnv(get: (name: string) => string | undefined): Config | null {
  const token = get("TRAVELPAYOUTS_TOKEN")?.trim();
  const marker = get("TRAVELPAYOUTS_MARKER")?.trim();
  const trs = get("TRAVELPAYOUTS_TRS")?.trim();
  if (!token || !marker) return null;
  return { token, marker, trs: trs ?? "", market: get("TRAVELPAYOUTS_MARKET")?.trim() || undefined };
}

export type PlacesQuery = { action: "places"; term: string; language: Language };
export type FlightsQuery = {
  action: "flights";
  origin: string;
  destination: string;
  departDate: string;
  returnDate?: string;
  currency: string;
  direct: boolean;
};
export type LinkQuery = { action: "link"; url: string };
export type Query = PlacesQuery | FlightsQuery | LinkQuery;

const IATA = /^[A-Z]{3}$/;
const DAY = /^\d{4}-\d{2}-\d{2}$/;

function validDay(s: unknown): s is string {
  return typeof s === "string" && DAY.test(s) && !Number.isNaN(Date.parse(`${s}T00:00:00Z`));
}

/** Sprawdza zapytanie z aplikacji; null = złe zapytanie. */
export function parseQuery(body: unknown): Query | null {
  if (typeof body !== "object" || body === null) return null;
  const b = body as Record<string, unknown>;
  switch (b.action) {
    case "places": {
      const term = typeof b.term === "string" ? b.term.trim() : "";
      if (term.length < 2 || term.length > 60) return null;
      const language = LANGUAGES.includes(b.language as Language) ? (b.language as Language) : "en";
      return { action: "places", term, language };
    }
    case "flights": {
      const origin = typeof b.origin === "string" ? b.origin.toUpperCase() : "";
      const destination = typeof b.destination === "string" ? b.destination.toUpperCase() : "";
      if (!IATA.test(origin) || !IATA.test(destination) || origin === destination) return null;
      if (!validDay(b.departDate)) return null;
      if (b.returnDate !== undefined && b.returnDate !== null) {
        if (!validDay(b.returnDate) || b.returnDate < b.departDate) return null;
      }
      const currency = typeof b.currency === "string" ? b.currency.toLowerCase() : "pln";
      return {
        action: "flights",
        origin,
        destination,
        departDate: b.departDate,
        returnDate: (b.returnDate as string | null | undefined) ?? undefined,
        currency: (CURRENCIES as readonly string[]).includes(currency) ? currency : "pln",
        direct: b.direct === true,
      };
    }
    case "link": {
      if (typeof b.url !== "string" || b.url.length > 500) return null;
      let url: URL;
      try {
        url = new URL(b.url);
      } catch {
        return null;
      }
      if (url.protocol !== "https:" || !PARTNER_HOSTS.some((h) => h.test(url.hostname))) return null;
      return { action: "link", url: url.toString() };
    }
  }
  return null;
}

export type Place = {
  code: string;
  name: string;
  city: string;
  country: string;
  type: "city" | "airport";
  lat?: number;
  lon?: number;
};

export function placesUrl(q: PlacesQuery): string {
  const u = new URL(AUTOCOMPLETE);
  u.searchParams.set("term", q.term);
  u.searchParams.set("locale", q.language);
  u.searchParams.append("types[]", "city");
  u.searchParams.append("types[]", "airport");
  return u.toString();
}

export function parsePlaces(raw: unknown): Place[] {
  if (!Array.isArray(raw)) return [];
  const out: Place[] = [];
  for (const r of raw) {
    if (typeof r !== "object" || r === null) continue;
    const p = r as Record<string, unknown>;
    const code = typeof p.code === "string" ? p.code.toUpperCase() : "";
    if (!IATA.test(code) || (p.type !== "city" && p.type !== "airport")) continue;
    const name = typeof p.name === "string" ? p.name : code;
    const c = p.coordinates as Record<string, unknown> | undefined;
    const lat = typeof c?.lat === "number" ? c.lat : undefined;
    const lon = typeof c?.lon === "number" ? c.lon : undefined;
    out.push({
      code,
      name,
      city: typeof p.city_name === "string" ? p.city_name : name,
      country: typeof p.country_name === "string" ? p.country_name : "",
      type: p.type,
      ...(lat !== undefined && lon !== undefined ? { lat, lon } : {}),
    });
    if (out.length >= 10) break;
  }
  return out;
}

export type Offer = {
  price: number;
  currency: string;
  airline: string;
  flightNumber: string;
  origin: string;
  destination: string;
  departureAt: string;
  returnAt: string | null;
  transfers: number;
  returnTransfers: number | null;
  durationTo: number | null;
  durationBack: number | null;
  url: string;
};

export function flightsUrl(q: FlightsQuery, config: Config): string {
  const u = new URL(`${API}/aviasales/v3/prices_for_dates`);
  u.searchParams.set("origin", q.origin);
  u.searchParams.set("destination", q.destination);
  u.searchParams.set("departure_at", q.departDate);
  if (q.returnDate) u.searchParams.set("return_at", q.returnDate);
  u.searchParams.set("one_way", q.returnDate ? "false" : "true");
  u.searchParams.set("direct", q.direct ? "true" : "false");
  u.searchParams.set("currency", q.currency);
  u.searchParams.set("sorting", "price");
  u.searchParams.set("limit", "15");
  if (config.market) u.searchParams.set("market", config.market);
  return u.toString();
}

function num(v: unknown): number | null {
  return typeof v === "number" && Number.isFinite(v) ? v : null;
}

export function parseFlights(raw: unknown, currency: string): Offer[] {
  if (typeof raw !== "object" || raw === null) return [];
  const data = (raw as Record<string, unknown>).data;
  if (!Array.isArray(data)) return [];
  const out: Offer[] = [];
  for (const r of data) {
    if (typeof r !== "object" || r === null) continue;
    const o = r as Record<string, unknown>;
    const price = num(o.price);
    if (price === null || typeof o.departure_at !== "string" || typeof o.link !== "string") continue;
    if (!o.link.startsWith("/")) continue;
    out.push({
      price,
      currency: currency.toUpperCase(),
      airline: typeof o.airline === "string" ? o.airline : "",
      flightNumber: o.flight_number == null ? "" : String(o.flight_number),
      origin: typeof o.origin_airport === "string" ? o.origin_airport : String(o.origin ?? ""),
      destination: typeof o.destination_airport === "string" ? o.destination_airport : String(o.destination ?? ""),
      departureAt: o.departure_at,
      returnAt: typeof o.return_at === "string" ? o.return_at : null,
      transfers: num(o.transfers) ?? 0,
      returnTransfers: num(o.return_transfers),
      durationTo: num(o.duration_to),
      durationBack: num(o.duration_back),
      url: `https://www.aviasales.com${o.link}`,
    });
  }
  return out.sort((a, b) => a.price - b.price);
}

export function linkRequest(q: LinkQuery, config: Config): { url: string; init: RequestInit } {
  return {
    url: `${API}/links/v1/create`,
    init: {
      method: "POST",
      headers: { "X-Access-Token": config.token, "Content-Type": "application/json" },
      body: JSON.stringify({
        trs: Number(config.trs) || config.trs,
        marker: Number(config.marker) || config.marker,
        shorten: false,
        links: [{ url: q.url, sub_id: "app" }],
      }),
    },
  };
}

/** Link partnerski z odpowiedzi; null, gdy się nie udało (wtedy aplikacja otwiera zwykły link). */
export function parseLink(raw: unknown): string | null {
  if (typeof raw !== "object" || raw === null) return null;
  const links = ((raw as Record<string, unknown>).result as Record<string, unknown> | undefined)?.links;
  if (!Array.isArray(links) || links.length === 0) return null;
  const l = links[0] as Record<string, unknown>;
  return l.code === "success" && typeof l.partner_url === "string" && l.partner_url.startsWith("https://")
    ? l.partner_url
    : null;
}
