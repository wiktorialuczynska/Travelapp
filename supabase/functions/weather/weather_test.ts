import { assertEquals } from "jsr:@std/assert@1";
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

Deno.test("zapytanie: akcja i współrzędne", () => {
  assertEquals(parseQuery({ action: "forecast", lat: 38.7223, lon: -9.1393 }), {
    action: "forecast",
    lat: 38.7223,
    lon: -9.1393,
  });
  assertEquals(parseQuery({ action: "climate", lat: 91, lon: 0 }), null);
  assertEquals(parseQuery({ action: "forecast", lat: "38", lon: 0 }), null);
  assertEquals(parseQuery({ action: "hack", lat: 1, lon: 1 }), null);
});

Deno.test("siatki: prognoza 0,01°, klimat 0,5°, najwyżej 4 miejsca po przecinku", () => {
  const k = forecastKey(38.72234, -9.13934);
  assertEquals(k, { key: "met:38.72,-9.14", lat: "38.72", lon: "-9.14" });
  assertEquals(metUrl(k.lat, k.lon), "https://api.met.no/weatherapi/locationforecast/2.0/compact?lat=38.72&lon=-9.14");
  assertEquals(climateCell(38.72, -9.14), { lat: 38.5, lon: -9 });
  const u = new URL(powerUrl(38.5, -9));
  assertEquals(u.searchParams.get("parameters"), "T2M_MAX,T2M_MIN,PRECTOTCORR,RH2M");
  assertEquals(u.searchParams.get("latitude"), "38.5");
});

function entry(time: string, t: number, opts: { p1?: number; p6?: number; s6?: string; s1?: string } = {}) {
  const data: Record<string, unknown> = { instant: { details: { air_temperature: t } } };
  if (opts.p1 !== undefined || opts.s1) {
    data.next_1_hours = { summary: { symbol_code: opts.s1 ?? "cloudy" }, details: { precipitation_amount: opts.p1 ?? 0 } };
  }
  if (opts.p6 !== undefined || opts.s6) {
    data.next_6_hours = { summary: { symbol_code: opts.s6 ?? "cloudy" }, details: { precipitation_amount: opts.p6 ?? 0 } };
  }
  return { time, data };
}

Deno.test("prognoza: dni, min/max, opady bez podwójnego liczenia, symbol z południa", () => {
  const raw = {
    properties: {
      timeseries: [
        // Lizbona (lon -9 → przesunięcie 0 h w przybliżeniu -9/15 = -0,6 → -1 h).
        entry("2027-03-15T07:00:00Z", 11, { p1: 0.2, s1: "lightrain", p6: 1.5, s6: "rain_day" }),
        entry("2027-03-15T13:00:00Z", 19, { p1: 0, s1: "fair_day", p6: 0, s6: "partlycloudy_day" }),
        entry("2027-03-15T20:00:00Z", 14, { p1: 0.3, s1: "lightrain_night" }),
        entry("2027-03-16T12:00:00Z", 21, { p6: 2.4, s6: "rainshowers_day" }),
        entry("2027-03-16T18:00:00Z", 15, { p6: 0.6, s6: "cloudy" }),
        { time: "zły", data: {} },
      ],
    },
  };
  const days = parseForecast(raw, -9.14);
  assertEquals(days, [
    { date: "2027-03-15", tmax: 19, tmin: 11, precip: 0.5, symbol: "partlycloudy" },
    { date: "2027-03-16", tmax: 21, tmin: 15, precip: 3, symbol: "rainshowers" },
  ]);
  assertEquals(parseForecast({}, 0), []);
});

Deno.test("pamięć prognozy: Expires, ale między 30 min a 6 h", () => {
  const now = Date.parse("2027-03-15T10:00:00Z");
  assertEquals(expiresAt("Mon, 15 Mar 2027 10:40:00 GMT", now).toISOString(), "2027-03-15T10:40:00.000Z");
  assertEquals(expiresAt("Mon, 15 Mar 2027 10:01:00 GMT", now).toISOString(), "2027-03-15T10:30:00.000Z");
  assertEquals(expiresAt(null, now).toISOString(), "2027-03-15T13:00:00.000Z");
  assertEquals(expiresAt("Wed, 17 Mar 2027 10:00:00 GMT", now).toISOString(), "2027-03-15T16:00:00.000Z");
});

Deno.test("klimat NASA POWER: miesiące, -999 jako brak, opady na miesiąc", () => {
  const months = ["JAN", "FEB", "MAR", "APR", "MAY", "JUN", "JUL", "AUG", "SEP", "OCT", "NOV", "DEC", "ANN"];
  const series = (v: (i: number) => number) => Object.fromEntries(months.map((m, i) => [m, v(i)]));
  const raw = {
    properties: {
      parameter: {
        T2M_MAX: series((i) => 15 + i),
        T2M_MIN: series((i) => (i === 1 ? -999 : 8 + i)),
        PRECTOTCORR: series(() => 2),
        RH2M: series(() => 70.4),
      },
    },
  };
  const out = parseClimate(raw)!;
  assertEquals(out.length, 12);
  assertEquals(out[0], { month: 1, tmax: 15, tmin: 8, precip: 62, humidity: 70 });
  assertEquals(out[1].tmin, null);
  assertEquals(parseClimate({ properties: {} }), null);
});

Deno.test("User-Agent dla MET Norway", () => {
  assertEquals(userAgent(undefined), "Podrozniczy/1.0");
  assertEquals(userAgent(" kontakt@example.com "), "Podrozniczy/1.0 kontakt@example.com");
});
