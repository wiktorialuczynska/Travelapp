// Dostawcy AI dla planera. Który działa, ustawia sekret PLANNER_PROVIDER:
//   "gemini"    → Google Gemini (darmowy limit na czas testów; klucz GEMINI_API_KEY)
//   "anthropic" → Claude (płatny; klucz ANTHROPIC_API_KEY)
// Model w obu przypadkach można zmienić sekretem PLANNER_MODEL.
import Anthropic from "@anthropic-ai/sdk";
import { zodOutputFormat } from "@anthropic-ai/sdk/helpers/zod";
import { z } from "zod";
import { type Plan, PlanSchema, SYSTEM_PROMPT } from "./planner.ts";

export interface ChatMessage {
  role: "user" | "assistant";
  content: string;
}

export interface PlanResult {
  plan: Plan;
  inputTokens: number;
  outputTokens: number;
}

/** Błąd z kodem, który aplikacja tłumaczy na komunikat. */
export class PlannerError extends Error {
  constructor(readonly code: "not_configured" | "busy" | "refused" | "ai_error", readonly usage?: Usage) {
    super(code);
  }
}

interface Usage {
  inputTokens: number;
  outputTokens: number;
}

export interface PlanProvider {
  readonly name: string;
  readonly model: string;
  generate(messages: ChatMessage[]): Promise<PlanResult>;
}

export const DEFAULT_MODELS = {
  gemini: "gemini-3.8-flash",
  anthropic: "claude-haiku-5-5",
} as const;

type ProviderName = keyof typeof DEFAULT_MODELS;

/** Wybiera dostawcę z ustawień; null, gdy brakuje klucza. */
export function providerFromEnv(env: (name: string) => string | undefined): PlanProvider | null {
  const name = (env("PLANNER_PROVIDER") ?? "gemini") as ProviderName;
  const model = env("PLANNER_MODEL") || DEFAULT_MODELS[name];
  if (name === "anthropic") {
    const key = env("ANTHROPIC_API_KEY");
    return key ? new AnthropicProvider(key, model) : null;
  }
  if (name === "gemini") {
    const key = env("GEMINI_API_KEY");
    return key ? new GeminiProvider(key, model) : null;
  }
  return null;
}

class AnthropicProvider implements PlanProvider {
  readonly name = "anthropic";
  private readonly client: Anthropic;

  constructor(apiKey: string, readonly model: string) {
    this.client = new Anthropic({ apiKey });
  }

  async generate(messages: ChatMessage[]): Promise<PlanResult> {
    try {
      const response = await this.client.messages.parse({
        model: this.model,
        max_tokens: 16000,
        system: SYSTEM_PROMPT,
        messages,
        output_config: { effort: "medium", format: zodOutputFormat(PlanSchema) },
      });
      const usage = { inputTokens: response.usage.input_tokens, outputTokens: response.usage.output_tokens };
      if (response.stop_reason === "refusal") throw new PlannerError("refused", usage);
      if (!response.parsed_output) throw new PlannerError("ai_error", usage);
      return { plan: response.parsed_output, ...usage };
    } catch (e) {
      if (e instanceof PlannerError) throw e;
      if (e instanceof Anthropic.RateLimitError) throw new PlannerError("busy");
      if (e instanceof Anthropic.APIError) {
        console.error("Anthropic API", e.status, e.message);
        throw new PlannerError("ai_error");
      }
      throw e;
    }
  }
}

/** Schemat planu jako JSON Schema dla Gemini: bez pola $schema i sztucznych granic liczb całkowitych z zoda. */
export function geminiSchema(): Record<string, unknown> {
  const json = JSON.stringify(z.toJSONSchema(PlanSchema), (key, value) => {
    if (key === "$schema") return undefined;
    if ((key === "minimum" || key === "maximum") && Math.abs(value) === Number.MAX_SAFE_INTEGER) return undefined;
    return value;
  });
  return JSON.parse(json);
}

export function geminiRequest(messages: ChatMessage[]): Record<string, unknown> {
  return {
    systemInstruction: { parts: [{ text: SYSTEM_PROMPT }] },
    contents: messages.map((m) => ({ role: m.role === "assistant" ? "model" : "user", parts: [{ text: m.content }] })),
    generationConfig: {
      responseMimeType: "application/json",
      responseJsonSchema: geminiSchema(),
      maxOutputTokens: 16000,
    },
  };
}

interface GeminiResponse {
  candidates?: { content?: { parts?: { text?: string }[] }; finishReason?: string }[];
  promptFeedback?: { blockReason?: string };
  usageMetadata?: { promptTokenCount?: number; candidatesTokenCount?: number; thoughtsTokenCount?: number };
}

/** Wyciąga plan z odpowiedzi Gemini albo rzuca PlannerError. */
export function parseGeminiResponse(data: GeminiResponse): PlanResult {
  const usage = {
    inputTokens: data.usageMetadata?.promptTokenCount ?? 0,
    outputTokens: (data.usageMetadata?.candidatesTokenCount ?? 0) + (data.usageMetadata?.thoughtsTokenCount ?? 0),
  };
  const candidate = data.candidates?.[0];
  if (data.promptFeedback?.blockReason || candidate?.finishReason === "SAFETY") {
    throw new PlannerError("refused", usage);
  }
  const text = candidate?.content?.parts?.map((p) => p.text ?? "").join("") ?? "";
  try {
    return { plan: PlanSchema.parse(JSON.parse(text)), ...usage };
  } catch {
    throw new PlannerError("ai_error", usage);
  }
}

class GeminiProvider implements PlanProvider {
  readonly name = "gemini";

  constructor(private readonly apiKey: string, readonly model: string) {}

  async generate(messages: ChatMessage[]): Promise<PlanResult> {
    const url = `https://generativelanguage.googleapis.com/v1beta/models/${
      encodeURIComponent(this.model)
    }:generateContent`;
    const res = await fetch(url, {
      method: "POST",
      headers: { "Content-Type": "application/json", "x-goog-api-key": this.apiKey },
      body: JSON.stringify(geminiRequest(messages)),
    });
    if (res.status === 429 || res.status === 503) throw new PlannerError("busy");
    if (!res.ok) {
      console.error("Gemini API", res.status, await res.text());
      throw new PlannerError("ai_error");
    }
    return parseGeminiResponse(await res.json());
  }
}
