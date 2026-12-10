// Kursy walut z Europejskiego Banku Centralnego przez frankfurter.dev (bez klucza, za darmo).

export interface RateQuery {
  day: string; // YYYY-MM-DD
  from: string; // np. EUR
  to: string; // np. PLN
}

export interface RateResult {
  rate: number;
  rateDate: string; // dzień, z którego jest kurs (w weekend: ostatni dzień roboczy)
}

const CURRENCY = /^[A-Z]{3}$/;
const DAY = /^\d{4}-\d{2}-\d{2}$/;

/** Sprawdza zapytanie; null, gdy niepoprawne. Dzień z przyszłości zamienia na dzisiejszy. */
export function parseQuery(body: unknown, today: string): RateQuery | null {
  if (!body || typeof body !== "object") return null;
  const b = body as Record<string, unknown>;
  const from = String(b.from ?? "").toUpperCase();
  const to = String(b.to ?? "").toUpperCase();
  const day = b.day == null ? today : String(b.day);
  if (!CURRENCY.test(from) || !CURRENCY.test(to) || !DAY.test(day)) return null;
  return { from, to, day: day > today ? today : day };
}

/** Adres zapytania do frankfurter.dev (API v1). */
export function frankfurterUrl(q: RateQuery): string {
  return `https://api.frankfurter.dev/v1/${q.day}?base=${q.from}&symbols=${q.to}`;
}

/** Wyciąga kurs z odpowiedzi frankfurter.dev; null, gdy go nie ma. */
export function parseFrankfurter(data: unknown, to: string): RateResult | null {
  if (!data || typeof data !== "object") return null;
  const d = data as { date?: unknown; rates?: Record<string, unknown> };
  const rate = d.rates?.[to];
  if (typeof rate !== "number" || !(rate > 0) || typeof d.date !== "string") return null;
  return { rate, rateDate: d.date };
}
