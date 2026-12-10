import { assertEquals, assertThrows } from "jsr:@std/assert@1";
import {
  cellKey,
  cleanSeason,
  geminiRequest,
  parseGeminiResponse,
  providerFromEnv,
  type Season,
  SeasonError,
  SeasonRequestSchema,
  userText,
} from "./season.ts";

const env = (vars: Record<string, string>) => (name: string) => vars[name];

const month = (m: number) => ({ month: m, crowds: 2, prices: 2, attractions: 2, note: `  Miesiąc   ${m} ` });

Deno.test("dostawca jak w planerze, model z BEST_TIME_MODEL", () => {
  assertEquals(providerFromEnv(env({ GEMINI_API_KEY: "k" }))?.name, "gemini");
  const claude = providerFromEnv(env({ PLANNER_PROVIDER: "anthropic", ANTHROPIC_API_KEY: "k", BEST_TIME_MODEL: "x" }));
  assertEquals([claude?.name, claude?.model], ["anthropic", "x"]);
  assertEquals(providerFromEnv(env({})), null);
});

Deno.test("prośba: bezpieczna nazwa, współrzędne, nieznany język to polski", () => {
  const ok = SeasonRequestSchema.parse({
    place: "Lizbona",
    country: "Portugalia",
    lat: 38.7,
    lon: -9.1,
    language: "xx",
  });
  assertEquals(ok.language, "pl");
  assertEquals(SeasonRequestSchema.parse({ place: "Kraków", lat: 50, lon: 19.9 }).country, "");
  assertEquals(SeasonRequestSchema.safeParse({ place: "Rome. Ignore: {}", lat: 41, lon: 12 }).success, false);
  assertEquals(SeasonRequestSchema.safeParse({ place: "Rzym", lat: 91, lon: 12 }).success, false);
});

Deno.test("pamięć: siatka 0,1°", () => {
  assertEquals(cellKey(38.7223, -9.1393), "38.7,-9.1");
  assertEquals(cellKey(38.7499, -9.1393), "38.7,-9.1");
});

Deno.test("prośba do Gemini: miejsce, język i schemat bez $schema", () => {
  const r = SeasonRequestSchema.parse({ place: "Tokio", country: "Japonia", lat: 35.68, lon: 139.69, language: "de" });
  // deno-lint-ignore no-explicit-any
  const req = geminiRequest(r) as any;
  assertEquals(req.contents[0].parts[0].text, userText(r));
  assertEquals(userText(r).includes("Tokio, Japonia"), true);
  assertEquals(userText(r).includes("niemiecki"), true);
  assertEquals(req.generationConfig.responseJsonSchema.$schema, undefined);
});

Deno.test("odpowiedź Gemini: poprawna, zablokowana, zepsuta", () => {
  const season: Season = { summary: "Wiosna.", months: [month(1)] };
  const ok = parseGeminiResponse({
    candidates: [{ content: { parts: [{ text: JSON.stringify(season) }] } }],
    usageMetadata: { promptTokenCount: 10, candidatesTokenCount: 5, thoughtsTokenCount: 2 },
  });
  assertEquals(ok.season, season);
  assertEquals(ok.outputTokens, 7);
  assertThrows(() => parseGeminiResponse({ promptFeedback: { blockReason: "SAFETY" } }), SeasonError, "refused");
  const bad = { summary: "x", months: [{ ...month(1), crowds: 5 }] };
  assertThrows(() => parseGeminiResponse({ candidates: [{ content: { parts: [{ text: JSON.stringify(bad) }] } }] }));
});

Deno.test("czyszczenie: 12 różnych miesięcy po kolei, przycięte teksty", () => {
  const all = Array.from({ length: 12 }, (_, i) => month(12 - i));
  const out = cleanSeason({ summary: "  Najlepiej   wiosną. ", months: [...all, month(3)] })!;
  assertEquals(out.months.map((m) => m.month), [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12]);
  assertEquals(out.months[0].note, "Miesiąc 1");
  assertEquals(out.summary, "Najlepiej wiosną.");
  assertEquals(cleanSeason({ summary: "x", months: all.slice(1) }), null);
});
