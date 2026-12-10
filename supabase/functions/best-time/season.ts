// Podpowiedź najlepszego terminu: AI ocenia miesiąc po miesiącu tłumy, ceny i atrakcje w miejscu.
// Pogodę (średnie z NASA POWER) dokłada aplikacja z funkcji weather, więc model jej nie zgaduje.
// Ci sami dostawcy i klucze co w planerze (PLANNER_PROVIDER, GEMINI_API_KEY, ANTHROPIC_API_KEY);
// model można zmienić sekretem BEST_TIME_MODEL. Do modelu idzie tylko nazwa miejsca i kraju.
import Anthropic from "@anthropic-ai/sdk";
import { zodOutputFormat } from "@anthropic-ai/sdk/helpers/zod";
import { z } from "zod";

export const LANGUAGES = ["pl", "en", "de", "es", "fr", "it", "uk"] as const;
export type Language = (typeof LANGUAGES)[number];

const NAME = /^[\p{L}\p{M} .,'’()-]+$/u;

export const SeasonRequestSchema = z.object({
  place: z.string().trim().min(2).max(60).regex(NAME),
  country: z.string().trim().max(60).regex(/^[\p{L}\p{M} .,'’()-]*$/u).catch(""),
  lat: z.number().min(-90).max(90),
  lon: z.number().min(-180).max(180),
  language: z.enum(LANGUAGES).catch("pl"),
});

export type SeasonRequest = z.infer<typeof SeasonRequestSchema>;

/** Pamięć wspólna dla wszystkich: siatka 0,1° (ok. 10 km) i język. */
export function cellKey(lat: number, lon: number): string {
  return `${lat.toFixed(1)},${lon.toFixed(1)}`;
}

const level = z.number().int().min(1).max(3);

export const SeasonSchema = z.object({
  summary: z.string().describe("Jedno lub dwa zdania o tym, kiedy najlepiej jechać i dlaczego, do 240 znaków"),
  months: z.array(z.object({
    month: z.number().int().min(1).max(12),
    crowds: level.describe("Tłok turystów w tym miesiącu: 1 mało, 2 średnio, 3 dużo"),
    prices: level.describe("Ceny noclegów i lotów w porównaniu z resztą roku: 1 niskie, 2 średnie, 3 wysokie"),
    attractions: level.describe("Ile ciekawego się dzieje (festiwale, sezonowa przyroda, otwarte atrakcje): 1–3"),
    note: z.string().describe("Co warto wiedzieć o tym miesiącu: wydarzenie, sezon, coś zamkniętego; do 120 znaków"),
  })).describe("Dokładnie 12 miesięcy, od stycznia do grudnia"),
});

export type Season = z.infer<typeof SeasonSchema>;
export type SeasonMonth = Season["months"][number];

const LANGUAGE_NAMES: Record<Language, string> = {
  pl: "polski",
  en: "angielski",
  de: "niemiecki",
  es: "hiszpański",
  fr: "francuski",
  it: "włoski",
  uk: "ukraiński",
};

export const SYSTEM_PROMPT = `Pomagasz podróżnym wybrać miesiąc wyjazdu. Oceniasz każdy miesiąc w danym miejscu.

Zasady:
- Tłok i ceny oceniaj względem reszty roku w tym samym miejscu (szczyt sezonu = 3, poza sezonem = 1).
  Uwzględnij wakacje szkolne, święta i długie weekendy w kraju i w krajach, z których przyjeżdża najwięcej turystów.
- Atrakcje: festiwale i święta, które co roku są w tym samym miesiącu, sezonowa przyroda (kwitnienie, migracje,
  zorza), sezon na plaże, narty, nurkowanie; zamknięte szlaki lub atrakcje poza sezonem obniżają ocenę.
- Pogody nie opisuj liczbami (aplikacja ma dane z pomiarów), ale możesz wspomnieć porę deszczową, monsuny,
  huragany albo upały, jeśli wpływają na podróż.
- Tylko wydarzenia, które odbywają się regularnie i są dobrze znane. Bez dokładnych dat i cen, bez polityki.
- Jeśli miejsce jest mało znane, oceniaj według regionu i kraju; nie wymyślaj lokalnych wydarzeń.`;

export function userText(req: SeasonRequest): string {
  const where = req.country ? `${req.place}, ${req.country}` : req.place;
  return `Miejsce: ${where} (współrzędne ${req.lat.toFixed(1)}, ${
    req.lon.toFixed(1)
  }). Oceń 12 miesięcy. Teksty pisz w języku: ${LANGUAGE_NAMES[req.language]}.`;
}

/** Sprawdza odpowiedź modelu: 12 różnych miesięcy, przycięte teksty; null, gdy czegoś brakuje. */
export function cleanSeason(s: Season): Season | null {
  const byMonth = new Map<number, SeasonMonth>();
  for (const m of s.months) {
    if (byMonth.has(m.month)) continue;
    byMonth.set(m.month, { ...m, note: m.note.trim().replace(/\s+/g, " ").slice(0, 160) });
  }
  if (byMonth.size !== 12) return null;
  const summary = s.summary.trim().replace(/\s+/g, " ").slice(0, 320);
  return { summary, months: [...byMonth.values()].sort((a, b) => a.month - b.month) };
}

export class SeasonError extends Error {
  constructor(readonly code: "busy" | "refused" | "ai_error", readonly usage?: Usage) {
    super(code);
  }
}

export interface Usage {
  inputTokens: number;
  outputTokens: number;
}

export interface SeasonProvider {
  readonly name: string;
  readonly model: string;
  write(req: SeasonRequest): Promise<{ season: Season } & Usage>;
}

export const DEFAULT_MODELS = {
  gemini: "gemini-3.8-flash",
  anthropic: "claude-haiku-5-5",
} as const;

/** Wybiera dostawcę z ustawień planera; null, gdy brakuje klucza. */
export function providerFromEnv(env: (name: string) => string | undefined): SeasonProvider | null {
  const name = env("PLANNER_PROVIDER") ?? "gemini";
  if (name === "anthropic") {
    const key = env("ANTHROPIC_API_KEY");
    return key ? new AnthropicProvider(key, env("BEST_TIME_MODEL") || DEFAULT_MODELS.anthropic) : null;
  }
  if (name === "gemini") {
    const key = env("GEMINI_API_KEY");
    return key ? new GeminiProvider(key, env("BEST_TIME_MODEL") || DEFAULT_MODELS.gemini) : null;
  }
  return null;
}

class AnthropicProvider implements SeasonProvider {
  readonly name = "anthropic";
  private readonly client: Anthropic;

  constructor(apiKey: string, readonly model: string) {
    this.client = new Anthropic({ apiKey });
  }

  async write(req: SeasonRequest) {
    try {
      const response = await this.client.messages.parse({
        model: this.model,
        max_tokens: 3000,
        system: SYSTEM_PROMPT,
        messages: [{ role: "user", content: userText(req) }],
        output_config: { effort: "low", format: zodOutputFormat(SeasonSchema) },
      });
      const usage = { inputTokens: response.usage.input_tokens, outputTokens: response.usage.output_tokens };
      if (response.stop_reason === "refusal") throw new SeasonError("refused", usage);
      if (!response.parsed_output) throw new SeasonError("ai_error", usage);
      return { season: response.parsed_output, ...usage };
    } catch (e) {
      if (e instanceof SeasonError) throw e;
      if (e instanceof Anthropic.RateLimitError) throw new SeasonError("busy");
      if (e instanceof Anthropic.APIError) {
        console.error("Anthropic API", e.status, e.message);
        throw new SeasonError("ai_error");
      }
      throw e;
    }
  }
}

/** Schemat jako JSON Schema dla Gemini (bez pola $schema). */
export function geminiSchema(): Record<string, unknown> {
  const json = JSON.stringify(z.toJSONSchema(SeasonSchema), (key, value) => key === "$schema" ? undefined : value);
  return JSON.parse(json);
}

export function geminiRequest(req: SeasonRequest): Record<string, unknown> {
  return {
    systemInstruction: { parts: [{ text: SYSTEM_PROMPT }] },
    contents: [{ role: "user", parts: [{ text: userText(req) }] }],
    generationConfig: {
      responseMimeType: "application/json",
      responseJsonSchema: geminiSchema(),
      maxOutputTokens: 4000,
    },
  };
}

interface GeminiResponse {
  candidates?: { content?: { parts?: { text?: string }[] }; finishReason?: string }[];
  promptFeedback?: { blockReason?: string };
  usageMetadata?: { promptTokenCount?: number; candidatesTokenCount?: number; thoughtsTokenCount?: number };
}

export function parseGeminiResponse(data: GeminiResponse): { season: Season } & Usage {
  const usage = {
    inputTokens: data.usageMetadata?.promptTokenCount ?? 0,
    outputTokens: (data.usageMetadata?.candidatesTokenCount ?? 0) + (data.usageMetadata?.thoughtsTokenCount ?? 0),
  };
  const candidate = data.candidates?.[0];
  if (data.promptFeedback?.blockReason || candidate?.finishReason === "SAFETY") {
    throw new SeasonError("refused", usage);
  }
  const text = candidate?.content?.parts?.map((p) => p.text ?? "").join("") ?? "";
  try {
    return { season: SeasonSchema.parse(JSON.parse(text)), ...usage };
  } catch {
    throw new SeasonError("ai_error", usage);
  }
}

class GeminiProvider implements SeasonProvider {
  readonly name = "gemini";

  constructor(private readonly apiKey: string, readonly model: string) {}

  async write(req: SeasonRequest) {
    const url = `https://generativelanguage.googleapis.com/v1beta/models/${
      encodeURIComponent(this.model)
    }:generateContent`;
    const res = await fetch(url, {
      method: "POST",
      headers: { "Content-Type": "application/json", "x-goog-api-key": this.apiKey },
      body: JSON.stringify(geminiRequest(req)),
    });
    if (res.status === 429 || res.status === 503) throw new SeasonError("busy");
    if (!res.ok) {
      console.error("Gemini API", res.status, await res.text());
      throw new SeasonError("ai_error");
    }
    return parseGeminiResponse(await res.json());
  }
}
