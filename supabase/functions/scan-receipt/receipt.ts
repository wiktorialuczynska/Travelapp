// Odczyt paragonu ze zdjęcia: schemat odpowiedzi, polecenie dla modelu i dostawcy AI.
// Ci sami dostawcy i klucze co w planerze (PLANNER_PROVIDER, GEMINI_API_KEY, ANTHROPIC_API_KEY);
// model można zmienić sekretem RECEIPT_MODEL. Zdjęcie nie jest nigdzie zapisywane.
import Anthropic from "@anthropic-ai/sdk";
import { zodOutputFormat } from "@anthropic-ai/sdk/helpers/zod";
import { z } from "zod";

export const RECEIPT_LANGUAGES = ["pl", "en", "de", "es", "fr", "it", "uk"] as const;
export type ReceiptLanguage = (typeof RECEIPT_LANGUAGES)[number];

export const IMAGE_TYPES = ["image/jpeg", "image/png", "image/webp"] as const;
export type ImageType = (typeof IMAGE_TYPES)[number];

/** Najwięcej znaków base64 (ok. 3 MB zdjęcia). Aplikacja i tak zmniejsza zdjęcie przed wysłaniem. */
export const MAX_IMAGE_BASE64 = 4_000_000;

export const ScanRequestSchema = z.object({
  image: z.string().min(100).max(MAX_IMAGE_BASE64).regex(/^[A-Za-z0-9+/=]+$/),
  mimeType: z.enum(IMAGE_TYPES),
  language: z.enum(RECEIPT_LANGUAGES).catch("pl"),
});

export type ScanRequest = z.infer<typeof ScanRequestSchema>;

export const ReceiptSchema = z.object({
  isReceipt: z.boolean().describe("false, gdy na zdjęciu nie ma paragonu, rachunku ani faktury"),
  title: z.string().describe("Krótki tytuł wydatku do listy (do 40 znaków), np. „Kolacja – Trattoria Roma”"),
  total: z.number().describe("Kwota do zapłaty (suma) w walucie paragonu; 0, gdy nieczytelna"),
  currency: z.string().describe("Kod waluty ISO 4217, np. PLN, EUR, CZK; ustal z symbolu, kraju albo języka paragonu"),
  category: z.enum(["food", "lodging", "transport", "tickets", "shopping", "other"]),
});

export type Receipt = z.infer<typeof ReceiptSchema>;

const LANGUAGE_NAMES: Record<ReceiptLanguage, string> = {
  pl: "polski",
  en: "angielski",
  de: "niemiecki",
  es: "hiszpański",
  fr: "francuski",
  it: "włoski",
  uk: "ukraiński",
};

export const SYSTEM_PROMPT = `Odczytujesz zdjęcia paragonów w aplikacji do rozliczania wspólnych wyjazdów.
Zwracasz tylko dane potrzebne do zapisania wydatku: tytuł, kwotę do zapłaty, walutę i kategorię.

Zasady:
- Kwota to suma do zapłaty po rabatach, z napiwkiem tylko, gdy jest wliczony w sumę.
- Walutę ustal z symbolu lub kodu na paragonie, a gdy go brak, z kraju, adresu lub języka paragonu.
- Kategorie: food (restauracje, kawiarnie, sklepy spożywcze), lodging (noclegi), transport (paliwo, taksówki,
  bilety na przejazdy, parkingi), tickets (wstęp do muzeów, atrakcji, koncertów), shopping (pozostałe zakupy),
  other (wszystko inne).
- Nie przepisuj danych osobowych ani numerów kart.`;

export function userText(language: ReceiptLanguage): string {
  return `Odczytaj ten paragon. Tytuł wydatku napisz w języku: ${
    LANGUAGE_NAMES[language]
  }; nazwę sklepu lub lokalu zostaw oryginalną.`;
}

/** Wynik dla aplikacji: dane wydatku albo kod błędu. */
export type ScanResult =
  | { title: string; total: number; currency: string; category: Receipt["category"] }
  | { error: "not_receipt" };

/** Sprawdza odpowiedź modelu, zanim trafi do aplikacji. */
export function toScanResult(r: Receipt): ScanResult {
  const currency = r.currency.trim().toUpperCase();
  if (!r.isReceipt || !(r.total > 0) || r.total >= 1e9 || !/^[A-Z]{3}$/.test(currency)) {
    return { error: "not_receipt" };
  }
  return {
    title: r.title.trim().slice(0, 80),
    total: Math.round(r.total * 100) / 100,
    currency,
    category: r.category,
  };
}

export class ScanError extends Error {
  constructor(readonly code: "busy" | "refused" | "ai_error", readonly usage?: Usage) {
    super(code);
  }
}

export interface Usage {
  inputTokens: number;
  outputTokens: number;
}

export interface ReceiptProvider {
  readonly name: string;
  readonly model: string;
  read(req: ScanRequest): Promise<{ receipt: Receipt } & Usage>;
}

export const DEFAULT_MODELS = {
  gemini: "gemini-3.8-flash",
  anthropic: "claude-haiku-5-5",
} as const;

/** Wybiera dostawcę z ustawień planera; null, gdy brakuje klucza. */
export function providerFromEnv(env: (name: string) => string | undefined): ReceiptProvider | null {
  const name = env("PLANNER_PROVIDER") ?? "gemini";
  if (name === "anthropic") {
    const key = env("ANTHROPIC_API_KEY");
    return key ? new AnthropicProvider(key, env("RECEIPT_MODEL") || DEFAULT_MODELS.anthropic) : null;
  }
  if (name === "gemini") {
    const key = env("GEMINI_API_KEY");
    return key ? new GeminiProvider(key, env("RECEIPT_MODEL") || DEFAULT_MODELS.gemini) : null;
  }
  return null;
}

class AnthropicProvider implements ReceiptProvider {
  readonly name = "anthropic";
  private readonly client: Anthropic;

  constructor(apiKey: string, readonly model: string) {
    this.client = new Anthropic({ apiKey });
  }

  async read(req: ScanRequest) {
    try {
      const response = await this.client.messages.parse({
        model: this.model,
        max_tokens: 2000,
        system: SYSTEM_PROMPT,
        messages: [{
          role: "user",
          content: [
            { type: "image", source: { type: "base64", media_type: req.mimeType, data: req.image } },
            { type: "text", text: userText(req.language) },
          ],
        }],
        output_config: { effort: "low", format: zodOutputFormat(ReceiptSchema) },
      });
      const usage = { inputTokens: response.usage.input_tokens, outputTokens: response.usage.output_tokens };
      if (response.stop_reason === "refusal") throw new ScanError("refused", usage);
      if (!response.parsed_output) throw new ScanError("ai_error", usage);
      return { receipt: response.parsed_output, ...usage };
    } catch (e) {
      if (e instanceof ScanError) throw e;
      if (e instanceof Anthropic.RateLimitError) throw new ScanError("busy");
      if (e instanceof Anthropic.APIError) {
        console.error("Anthropic API", e.status, e.message);
        throw new ScanError("ai_error");
      }
      throw e;
    }
  }
}

/** Schemat jako JSON Schema dla Gemini (bez pola $schema). */
export function geminiSchema(): Record<string, unknown> {
  const json = JSON.stringify(z.toJSONSchema(ReceiptSchema), (key, value) => key === "$schema" ? undefined : value);
  return JSON.parse(json);
}

export function geminiRequest(req: ScanRequest): Record<string, unknown> {
  return {
    systemInstruction: { parts: [{ text: SYSTEM_PROMPT }] },
    contents: [{
      role: "user",
      parts: [{ inlineData: { mimeType: req.mimeType, data: req.image } }, { text: userText(req.language) }],
    }],
    generationConfig: {
      responseMimeType: "application/json",
      responseJsonSchema: geminiSchema(),
      maxOutputTokens: 2000,
    },
  };
}

interface GeminiResponse {
  candidates?: { content?: { parts?: { text?: string }[] }; finishReason?: string }[];
  promptFeedback?: { blockReason?: string };
  usageMetadata?: { promptTokenCount?: number; candidatesTokenCount?: number; thoughtsTokenCount?: number };
}

export function parseGeminiResponse(data: GeminiResponse): { receipt: Receipt } & Usage {
  const usage = {
    inputTokens: data.usageMetadata?.promptTokenCount ?? 0,
    outputTokens: (data.usageMetadata?.candidatesTokenCount ?? 0) + (data.usageMetadata?.thoughtsTokenCount ?? 0),
  };
  const candidate = data.candidates?.[0];
  if (data.promptFeedback?.blockReason || candidate?.finishReason === "SAFETY") throw new ScanError("refused", usage);
  const text = candidate?.content?.parts?.map((p) => p.text ?? "").join("") ?? "";
  try {
    return { receipt: ReceiptSchema.parse(JSON.parse(text)), ...usage };
  } catch {
    throw new ScanError("ai_error", usage);
  }
}

class GeminiProvider implements ReceiptProvider {
  readonly name = "gemini";

  constructor(private readonly apiKey: string, readonly model: string) {}

  async read(req: ScanRequest) {
    const url = `https://generativelanguage.googleapis.com/v1beta/models/${
      encodeURIComponent(this.model)
    }:generateContent`;
    const res = await fetch(url, {
      method: "POST",
      headers: { "Content-Type": "application/json", "x-goog-api-key": this.apiKey },
      body: JSON.stringify(geminiRequest(req)),
    });
    if (res.status === 429 || res.status === 503) throw new ScanError("busy");
    if (!res.ok) {
      console.error("Gemini API", res.status, await res.text());
      throw new ScanError("ai_error");
    }
    return parseGeminiResponse(await res.json());
  }
}
