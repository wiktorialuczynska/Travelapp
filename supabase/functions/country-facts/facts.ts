// Ciekawostki o kraju do zakładki „Czy wiesz, że…”: schemat, polecenie dla modelu i dostawcy AI.
// Ci sami dostawcy i klucze co w planerze (PLANNER_PROVIDER, GEMINI_API_KEY, ANTHROPIC_API_KEY);
// model można zmienić sekretem FACTS_MODEL. Do modelu idzie tylko kod i nazwa kraju, bez danych osoby.
import Anthropic from "@anthropic-ai/sdk";
import { zodOutputFormat } from "@anthropic-ai/sdk/helpers/zod";
import { z } from "zod";

export const FACT_LANGUAGES = ["pl", "en", "de", "es", "fr", "it", "uk"] as const;
export type FactLanguage = (typeof FACT_LANGUAGES)[number];

export const CATEGORIES = ["history", "food", "nature", "culture", "curious"] as const;

export const FactsRequestSchema = z.object({
  country: z.string().regex(/^[A-Z]{2}$/),
  // Nazwa tylko pomaga modelowi (np. przy rzadkich kodach); litery, spacje i kilka znaków.
  countryName: z.string().min(2).max(60).regex(/^[\p{L}\p{M} .,'’()-]+$/u),
  language: z.enum(FACT_LANGUAGES).catch("pl"),
});

export type FactsRequest = z.infer<typeof FactsRequestSchema>;

export const FactsSchema = z.object({
  facts: z.array(z.object({
    title: z.string().describe("Krótki nagłówek, do 60 znaków"),
    text: z.string().describe("Jedno lub dwa zdania, do 260 znaków"),
    category: z.enum(CATEGORIES),
  })).describe("Od 6 do 8 ciekawostek"),
});

export type Facts = z.infer<typeof FactsSchema>;
export type Fact = Facts["facts"][number];

const LANGUAGE_NAMES: Record<FactLanguage, string> = {
  pl: "polski",
  en: "angielski",
  de: "niemiecki",
  es: "hiszpański",
  fr: "francuski",
  it: "włoski",
  uk: "ukraiński",
};

export const SYSTEM_PROMPT = `Piszesz ciekawostki podróżnicze do zakładki „Czy wiesz, że…” w aplikacji dla podróżników.

Zasady:
- Tylko fakty dobrze udokumentowane i łatwe do sprawdzenia (encyklopedie, UNESCO, oficjalne źródła).
  Jeśli nie masz pewności, pomiń fakt. Lepiej mniej ciekawostek niż jedna nieprawdziwa.
- Bez liczb, które szybko się zmieniają (ceny, liczba mieszkańców, rankingi z danego roku).
- Bez polityki bieżącej, konfliktów i stereotypów o mieszkańcach.
- Różne tematy: historia, jedzenie, przyroda, kultura, coś zaskakującego. Takie, które przydadzą się w podróży
  albo zachęcą do odwiedzin.
- Nagłówek krótki i konkretny, bez „Czy wiesz, że”. Tekst w jednym lub dwóch zdaniach.`;

export function userText(req: FactsRequest): string {
  return `Kraj: ${req.countryName} (kod ISO ${req.country}). Napisz 6–8 ciekawostek w języku: ${
    LANGUAGE_NAMES[req.language]
  }.`;
}

/** Sprawdza i przycina odpowiedź modelu; pusta lista znaczy, że nie ma czego zapisać. */
export function cleanFacts(f: Facts): Fact[] {
  const seen = new Set<string>();
  const out: Fact[] = [];
  for (const fact of f.facts) {
    const title = fact.title.trim().replace(/\s+/g, " ").slice(0, 80);
    const text = fact.text.trim().replace(/\s+/g, " ").slice(0, 320);
    if (title.length < 3 || text.length < 20 || seen.has(title.toLowerCase())) continue;
    seen.add(title.toLowerCase());
    out.push({ title, text, category: fact.category });
    if (out.length === 8) break;
  }
  return out;
}

export class FactsError extends Error {
  constructor(readonly code: "busy" | "refused" | "ai_error", readonly usage?: Usage) {
    super(code);
  }
}

export interface Usage {
  inputTokens: number;
  outputTokens: number;
}

export interface FactsProvider {
  readonly name: string;
  readonly model: string;
  write(req: FactsRequest): Promise<{ facts: Facts } & Usage>;
}

export const DEFAULT_MODELS = {
  gemini: "gemini-3.8-flash",
  anthropic: "claude-haiku-5-5",
} as const;

/** Wybiera dostawcę z ustawień planera; null, gdy brakuje klucza. */
export function providerFromEnv(env: (name: string) => string | undefined): FactsProvider | null {
  const name = env("PLANNER_PROVIDER") ?? "gemini";
  if (name === "anthropic") {
    const key = env("ANTHROPIC_API_KEY");
    return key ? new AnthropicProvider(key, env("FACTS_MODEL") || DEFAULT_MODELS.anthropic) : null;
  }
  if (name === "gemini") {
    const key = env("GEMINI_API_KEY");
    return key ? new GeminiProvider(key, env("FACTS_MODEL") || DEFAULT_MODELS.gemini) : null;
  }
  return null;
}

class AnthropicProvider implements FactsProvider {
  readonly name = "anthropic";
  private readonly client: Anthropic;

  constructor(apiKey: string, readonly model: string) {
    this.client = new Anthropic({ apiKey });
  }

  async write(req: FactsRequest) {
    try {
      const response = await this.client.messages.parse({
        model: this.model,
        max_tokens: 3000,
        system: SYSTEM_PROMPT,
        messages: [{ role: "user", content: userText(req) }],
        output_config: { effort: "low", format: zodOutputFormat(FactsSchema) },
      });
      const usage = { inputTokens: response.usage.input_tokens, outputTokens: response.usage.output_tokens };
      if (response.stop_reason === "refusal") throw new FactsError("refused", usage);
      if (!response.parsed_output) throw new FactsError("ai_error", usage);
      return { facts: response.parsed_output, ...usage };
    } catch (e) {
      if (e instanceof FactsError) throw e;
      if (e instanceof Anthropic.RateLimitError) throw new FactsError("busy");
      if (e instanceof Anthropic.APIError) {
        console.error("Anthropic API", e.status, e.message);
        throw new FactsError("ai_error");
      }
      throw e;
    }
  }
}

/** Schemat jako JSON Schema dla Gemini (bez pola $schema). */
export function geminiSchema(): Record<string, unknown> {
  const json = JSON.stringify(z.toJSONSchema(FactsSchema), (key, value) => key === "$schema" ? undefined : value);
  return JSON.parse(json);
}

export function geminiRequest(req: FactsRequest): Record<string, unknown> {
  return {
    systemInstruction: { parts: [{ text: SYSTEM_PROMPT }] },
    contents: [{ role: "user", parts: [{ text: userText(req) }] }],
    generationConfig: {
      responseMimeType: "application/json",
      responseJsonSchema: geminiSchema(),
      maxOutputTokens: 3000,
    },
  };
}

interface GeminiResponse {
  candidates?: { content?: { parts?: { text?: string }[] }; finishReason?: string }[];
  promptFeedback?: { blockReason?: string };
  usageMetadata?: { promptTokenCount?: number; candidatesTokenCount?: number; thoughtsTokenCount?: number };
}

export function parseGeminiResponse(data: GeminiResponse): { facts: Facts } & Usage {
  const usage = {
    inputTokens: data.usageMetadata?.promptTokenCount ?? 0,
    outputTokens: (data.usageMetadata?.candidatesTokenCount ?? 0) + (data.usageMetadata?.thoughtsTokenCount ?? 0),
  };
  const candidate = data.candidates?.[0];
  if (data.promptFeedback?.blockReason || candidate?.finishReason === "SAFETY") throw new FactsError("refused", usage);
  const text = candidate?.content?.parts?.map((p) => p.text ?? "").join("") ?? "";
  try {
    return { facts: FactsSchema.parse(JSON.parse(text)), ...usage };
  } catch {
    throw new FactsError("ai_error", usage);
  }
}

class GeminiProvider implements FactsProvider {
  readonly name = "gemini";

  constructor(private readonly apiKey: string, readonly model: string) {}

  async write(req: FactsRequest) {
    const url = `https://generativelanguage.googleapis.com/v1beta/models/${
      encodeURIComponent(this.model)
    }:generateContent`;
    const res = await fetch(url, {
      method: "POST",
      headers: { "Content-Type": "application/json", "x-goog-api-key": this.apiKey },
      body: JSON.stringify(geminiRequest(req)),
    });
    if (res.status === 429 || res.status === 503) throw new FactsError("busy");
    if (!res.ok) {
      console.error("Gemini API", res.status, await res.text());
      throw new FactsError("ai_error");
    }
    return parseGeminiResponse(await res.json());
  }
}
