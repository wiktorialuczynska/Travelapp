// Logika funkcji weather bez sieci, żeby dało się ją testować.
//
// Prognoza: MET Norway Locationforecast 2.0 (compact), do 9 dni, licencja CC BY 4.0.
//   Warunki: własny User-Agent z kontaktem, współrzędne najwyżej 4 miejsca po przecinku,
//   nie pytać ponownie przed czasem z nagłówka Expires (pamiętamy odpowiedź w weather_cache).
// Klimat: NASA POWER, średnie miesięczne z wielu lat, CC BY 4.0 (pamiętamy na stałe w climate_cache).

export const MET_URL = "https://api.met.no/weatherapi/locationforecast/2.0/compact";
export const POWER_URL = "https://power.larc.nasa.gov/api/temporal/climatology/point";

export type Query =
  | { action: "forecast"; lat: number; lon: number }
  | { action: "climate"; lat: number; lon: number };

function coord(v: unknown, max: number): number | null {
  return typeof v === "number" && Number.isFinite(v) && Math.abs(v) <= max ? v : null;
}

export function parseQuery(body: unknown): Query | null {
  if (typeof body !== "object" || body === null) return null;
  const b = body as Record<string, unknown>;
  const lat = coord(b.lat, 90), lon = coord(b.lon, 180);
  if (lat === null || lon === null) return null;
  if (b.action === "forecast" || b.action === "climate") return { action: b.action, lat, lon };
  return null;
}

/** Prognoza: siatka 0,01° (ok. 1 km), żeby sąsiednie zapytania trafiały w tę samą pamięć. */
export function forecastKey(lat: number, lon: number): { key: string; lat: string; lon: string } {
  const la = lat.toFixed(2), lo = lon.toFixed(2);
  return { key: `met:${la},${lo}`, lat: la, lon: lo };
}

/** Klimat: siatka 0,5° (taka jest rozdzielczość NASA POWER). */
export function climateCell(lat: number, lon: number): { lat: number; lon: number } {
  const snap = (v: number) => Math.round(v * 2) / 2;
  return { lat: snap(lat), lon: snap(lon) };
}

export function metUrl(lat: string, lon: string): string {
  return `${MET_URL}?lat=${lat}&lon=${lon}`;
}

export function powerUrl(lat: number, lon: number): string {
  const u = new URL(POWER_URL);
  u.searchParams.set("parameters", "T2M_MAX,T2M_MIN,PRECTOTCORR,RH2M");
  u.searchParams.set("community", "RE");
  u.searchParams.set("latitude", String(lat));
  u.searchParams.set("longitude", String(lon));
  u.searchParams.set("format", "JSON");
  return u.toString();
}

export type Day = {
  date: string; // YYYY-MM-DD w przybliżonym czasie lokalnym miejsca
  tmax: number;
  tmin: number;
  precip: number; // mm na dobę
  symbol: string; // kod MET bez _day/_night, np. "partlycloudy", "lightrain"
};

function num(v: unknown): number | null {
  return typeof v === "number" && Number.isFinite(v) ? v : null;
}

function symbolOf(o: Record<string, unknown> | undefined): string | null {
  const code = (o?.summary as Record<string, unknown> | undefined)?.symbol_code;
  return typeof code === "string" ? code.replace(/_(day|night|polartwilight)$/, "") : null;
}

/**
 * Dni z prognozy MET. Czas lokalny liczymy w przybliżeniu ze strefy długości geograficznej (lon / 15 h);
 * do podziału na dni to wystarcza. Opady: godzinowe, a gdzie ich nie ma (dalsze dni), 6-godzinne.
 */
export function parseForecast(raw: unknown, lon: number): Day[] {
  const series = ((raw as Record<string, unknown> | null)?.properties as Record<string, unknown> | undefined)
    ?.timeseries;
  if (!Array.isArray(series)) return [];
  const offsetMs = Math.round(lon / 15) * 3600_000;
  type Acc = { tmax: number; tmin: number; precip: number; symbol: string | null; symbolScore: number };
  const days = new Map<string, Acc>();
  for (const e of series) {
    const time = Date.parse((e as Record<string, unknown>)?.time as string);
    if (Number.isNaN(time)) continue;
    const data = (e as Record<string, unknown>).data as Record<string, unknown> | undefined;
    const t = num(((data?.instant as Record<string, unknown> | undefined)?.details as Record<string, unknown> | undefined)
      ?.air_temperature);
    if (t === null) continue;
    const local = new Date(time + offsetMs);
    const date = local.toISOString().slice(0, 10);
    const hour = local.getUTCHours();
    const acc = days.get(date) ?? { tmax: t, tmin: t, precip: 0, symbol: null, symbolScore: 99 };
    acc.tmax = Math.max(acc.tmax, t);
    acc.tmin = Math.min(acc.tmin, t);
    const n1 = data?.next_1_hours as Record<string, unknown> | undefined;
    const n6 = data?.next_6_hours as Record<string, unknown> | undefined;
    const p1 = num((n1?.details as Record<string, unknown> | undefined)?.precipitation_amount);
    const p6 = num((n6?.details as Record<string, unknown> | undefined)?.precipitation_amount);
    if (n1) acc.precip += p1 ?? 0;
    else if (n6) acc.precip += p6 ?? 0;
    // Symbol dnia: prognoza 6-godzinna zaczynająca się najbliżej południa.
    const s = symbolOf(n6) ?? symbolOf(n1);
    const score = Math.abs(hour - 12);
    if (s && score < acc.symbolScore) {
      acc.symbol = s;
      acc.symbolScore = score;
    }
    days.set(date, acc);
  }
  return [...days.entries()]
    .sort(([a], [b]) => a.localeCompare(b))
    .filter(([, a]) => a.symbol !== null)
    .slice(0, 10)
    .map(([date, a]) => ({
      date,
      tmax: Math.round(a.tmax),
      tmin: Math.round(a.tmin),
      precip: Math.round(a.precip * 10) / 10,
      symbol: a.symbol!,
    }));
}

/** Ile sekund trzymać prognozę: z nagłówka Expires, najmniej 30 min, najwyżej 6 h. */
export function expiresAt(expiresHeader: string | null, now: number): Date {
  const parsed = expiresHeader ? Date.parse(expiresHeader) : NaN;
  const min = now + 30 * 60_000, max = now + 6 * 3600_000;
  const at = Number.isNaN(parsed) ? now + 3 * 3600_000 : parsed;
  return new Date(Math.min(max, Math.max(min, at)));
}

export type Month = {
  month: number; // 1–12
  tmax: number | null;
  tmin: number | null;
  precip: number | null; // mm w miesiącu
  humidity: number | null; // %
};

const MONTHS = ["JAN", "FEB", "MAR", "APR", "MAY", "JUN", "JUL", "AUG", "SEP", "OCT", "NOV", "DEC"];
const DAYS = [31, 28.25, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];

export function parseClimate(raw: unknown): Month[] | null {
  const p = ((raw as Record<string, unknown> | null)?.properties as Record<string, unknown> | undefined)
    ?.parameter as Record<string, Record<string, unknown>> | undefined;
  if (!p) return null;
  const val = (name: string, m: string): number | null => {
    const v = num(p[name]?.[m]);
    return v === null || v <= -999 ? null : v;
  };
  const months = MONTHS.map((m, i) => {
    const perDay = val("PRECTOTCORR", m);
    const r = (v: number | null) => (v === null ? null : Math.round(v * 10) / 10);
    return {
      month: i + 1,
      tmax: r(val("T2M_MAX", m)),
      tmin: r(val("T2M_MIN", m)),
      precip: perDay === null ? null : Math.round(perDay * DAYS[i]),
      humidity: val("RH2M", m) === null ? null : Math.round(val("RH2M", m)!),
    };
  });
  return months.some((m) => m.tmax !== null) ? months : null;
}

/** MET Norway wymaga identyfikacji: nazwa aplikacji i kontakt (sekret WEATHER_CONTACT, np. strona albo e-mail). */
export function userAgent(contact: string | undefined): string {
  const c = contact?.trim();
  return c ? `Podrozniczy/1.0 ${c}` : "Podrozniczy/1.0";
}
