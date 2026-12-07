import { assert, assertEquals, assertThrows } from "jsr:@std/assert@1";
import { geminiRequest, geminiSchema, parseGeminiResponse, PlannerError, providerFromEnv } from "./providers.ts";

const env = (vars: Record<string, string>) => (name: string) => vars[name];

const samplePlan = {
  title: "Kraków",
  summary: "Jeden dzień.",
  days: [{ day: 1, theme: "Wawel", stops: [] }],
  totalCostPln: 0,
  tips: [],
};

Deno.test("domyślnie Gemini, gdy jest klucz", () => {
  const p = providerFromEnv(env({ GEMINI_API_KEY: "k" }));
  assertEquals(p?.name, "gemini");
  assertEquals(p?.model, "gemini-3.8-flash");
});

Deno.test("Claude po przełączeniu jednym ustawieniem", () => {
  const p = providerFromEnv(env({ PLANNER_PROVIDER: "anthropic", ANTHROPIC_API_KEY: "k" }));
  assertEquals(p?.name, "anthropic");
  assertEquals(p?.model, "claude-haiku-5-5");
  assertEquals(
    providerFromEnv(env({ PLANNER_PROVIDER: "anthropic", PLANNER_MODEL: "claude-sonnet-5-5", ANTHROPIC_API_KEY: "k" }))
      ?.model,
    "claude-sonnet-5-5",
  );
});

Deno.test("bez klucza brak dostawcy", () => {
  assertEquals(providerFromEnv(env({})), null);
  assertEquals(providerFromEnv(env({ PLANNER_PROVIDER: "anthropic", GEMINI_API_KEY: "k" })), null);
});

Deno.test("prośba do Gemini: role, system i schemat JSON", () => {
  const req = geminiRequest([
    { role: "user", content: "a" },
    { role: "assistant", content: "b" },
    { role: "user", content: "c" },
  ]) as { contents: { role: string }[]; generationConfig: Record<string, unknown> };
  assertEquals(req.contents.map((c) => c.role), ["user", "model", "user"]);
  assertEquals(req.generationConfig.responseMimeType, "application/json");
  const schema = geminiSchema();
  assert(!("$schema" in schema));
  assert(!JSON.stringify(schema).includes("9007199254740991"));
  assert(JSON.stringify(schema).includes("hiddenGem"));
});

Deno.test("odpowiedź Gemini z planem", () => {
  const r = parseGeminiResponse({
    candidates: [{ content: { parts: [{ text: JSON.stringify(samplePlan) }] }, finishReason: "STOP" }],
    usageMetadata: { promptTokenCount: 100, candidatesTokenCount: 50, thoughtsTokenCount: 20 },
  });
  assertEquals(r.plan.title, "Kraków");
  assertEquals(r.inputTokens, 100);
  assertEquals(r.outputTokens, 70);
});

Deno.test("zablokowana albo zepsuta odpowiedź Gemini", () => {
  const blocked = assertThrows(() => parseGeminiResponse({ promptFeedback: { blockReason: "SAFETY" } }), PlannerError);
  assertEquals(blocked.code, "refused");
  const broken = assertThrows(
    () => parseGeminiResponse({ candidates: [{ content: { parts: [{ text: "{nie json" }] } }] }),
    PlannerError,
  );
  assertEquals(broken.code, "ai_error");
});
