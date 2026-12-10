import { assertEquals, assertThrows } from "jsr:@std/assert@1";
import {
  geminiRequest,
  parseGeminiResponse,
  providerFromEnv,
  ScanError,
  ScanRequestSchema,
  toScanResult,
  userText,
} from "./receipt.ts";

const env = (vars: Record<string, string>) => (name: string) => vars[name];
const image = "A".repeat(200);

Deno.test("dostawca jak w planerze, model z RECEIPT_MODEL", () => {
  assertEquals(providerFromEnv(env({ GEMINI_API_KEY: "k" }))?.name, "gemini");
  const claude = providerFromEnv(env({ PLANNER_PROVIDER: "anthropic", ANTHROPIC_API_KEY: "k", RECEIPT_MODEL: "x" }));
  assertEquals([claude?.name, claude?.model], ["anthropic", "x"]);
  assertEquals(providerFromEnv(env({})), null);
});

Deno.test("prośba: tylko obrazy jpeg/png/webp, nieznany język to polski", () => {
  const ok = ScanRequestSchema.parse({ image, mimeType: "image/jpeg", language: "xx" });
  assertEquals(ok.language, "pl");
  assertEquals(ScanRequestSchema.safeParse({ image, mimeType: "image/gif" }).success, false);
  assertEquals(ScanRequestSchema.safeParse({ image: "<script>", mimeType: "image/png" }).success, false);
});

Deno.test("prośba do Gemini: zdjęcie, tekst w języku aplikacji i schemat", () => {
  const req = geminiRequest({ image, mimeType: "image/png", language: "de" });
  // deno-lint-ignore no-explicit-any
  const parts = (req as any).contents[0].parts;
  assertEquals(parts[0].inlineData, { mimeType: "image/png", data: image });
  assertEquals(parts[1].text, userText("de"));
  // deno-lint-ignore no-explicit-any
  assertEquals((req as any).generationConfig.responseJsonSchema.$schema, undefined);
});

const receipt = {
  isReceipt: true,
  title: " Obiad – Bar Mleczny ",
  total: 48.499,
  currency: "pln",
  category: "food",
} as const;

Deno.test("wynik: zaokrąglona kwota, kod waluty wielkimi literami", () => {
  assertEquals(toScanResult(receipt), { title: "Obiad – Bar Mleczny", total: 48.5, currency: "PLN", category: "food" });
});

Deno.test("to nie paragon albo brak kwoty lub waluty", () => {
  assertEquals(toScanResult({ ...receipt, isReceipt: false }), { error: "not_receipt" });
  assertEquals(toScanResult({ ...receipt, total: 0 }), { error: "not_receipt" });
  assertEquals(toScanResult({ ...receipt, currency: "zł" }), { error: "not_receipt" });
});

Deno.test("odpowiedź Gemini: dane, blokada, zły JSON", () => {
  const ok = parseGeminiResponse({
    candidates: [{ content: { parts: [{ text: JSON.stringify(receipt) }] } }],
    usageMetadata: { promptTokenCount: 900, candidatesTokenCount: 40 },
  });
  assertEquals([ok.receipt.total, ok.inputTokens, ok.outputTokens], [48.499, 900, 40]);
  assertThrows(() => parseGeminiResponse({ promptFeedback: { blockReason: "OTHER" } }), ScanError, "refused");
  assertThrows(() => parseGeminiResponse({ candidates: [{ content: { parts: [{ text: "{" }] } }] }), ScanError);
});
