// Funkcja plan-trip: układa plan podróży przez Claude i zapisuje go jako nową wersję.
//
// POST { destination, days, startDate?, notes? }          → nowy plan (wersja 1)
// POST { planId, feedback }                                → poprawiony plan (kolejna wersja)
// Odpowiedź: { planId, version, plan }
//
// Klucz ANTHROPIC_API_KEY jest tylko tutaj, w sekretach Supabase, nigdy w aplikacji.
import Anthropic from "@anthropic-ai/sdk";
import { zodOutputFormat } from "@anthropic-ai/sdk/helpers/zod";
import { createClient } from "@supabase/supabase-js";
import { z } from "zod";
import {
  feedbackText,
  firstRequestText,
  type Plan,
  PlanSchema,
  SYSTEM_PROMPT,
  type TravelerProfile,
  type TravelRequest,
  TravelRequestSchema,
} from "./planner.ts";

// Model zmienia się sekretem PLANNER_MODEL, bez wdrażania kodu.
const MODEL = Deno.env.get("PLANNER_MODEL") ?? "claude-haiku-5-5";
const DAILY_LIMIT = Number(Deno.env.get("PLANNER_DAILY_LIMIT") ?? "20");

const RefineSchema = z.object({
  planId: z.string().uuid(),
  feedback: z.string().trim().min(1).max(1000),
});

// Bez klucza funkcja odpowiada „not_configured”, zamiast się wywracać.
const API_KEY = Deno.env.get("ANTHROPIC_API_KEY");
const anthropic = API_KEY ? new Anthropic({ apiKey: API_KEY }) : null;

const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};

function json(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), { status, headers: { ...cors, "Content-Type": "application/json" } });
}

function adminKey(): string {
  const keys = Deno.env.get("SUPABASE_SECRET_KEYS");
  if (keys) return JSON.parse(keys)["default"];
  return Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
}

const admin = createClient(Deno.env.get("SUPABASE_URL")!, adminKey(), { auth: { persistSession: false } });

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  if (req.method !== "POST") return json({ error: "method_not_allowed" }, 405);
  if (!anthropic) return json({ error: "not_configured" }, 503);

  // Kto pyta: sprawdzamy token użytkownika.
  const token = req.headers.get("Authorization")?.replace(/^Bearer\s+/i, "");
  if (!token) return json({ error: "unauthorized" }, 401);
  const { data: userData, error: userError } = await admin.auth.getUser(token);
  if (userError || !userData.user) return json({ error: "unauthorized" }, 401);
  const userId = userData.user.id;

  let body: unknown;
  try {
    body = await req.json();
  } catch {
    return json({ error: "bad_request" }, 400);
  }

  // Limit dzienny chroni przed nieoczekiwanymi kosztami.
  const since = new Date(Date.now() - 24 * 60 * 60 * 1000).toISOString();
  const { count } = await admin
    .from("planner_requests")
    .select("id", { count: "exact", head: true })
    .eq("user_id", userId)
    .gte("created_at", since);
  if ((count ?? 0) >= DAILY_LIMIT) return json({ error: "daily_limit" }, 429);

  const { data: profile } = await admin
    .from("traveler_profiles")
    .select("interests, birth_year, style, tempo, daily_budget")
    .eq("user_id", userId)
    .maybeSingle<TravelerProfile>();

  let planId: string;
  let version: number;
  let feedback: string | null = null;
  let messages: Anthropic.MessageParam[];

  const refine = RefineSchema.safeParse(body);
  if (refine.success) {
    // Poprawka istniejącego planu: bierzemy jego dane i ostatnią wersję.
    const { data: plan } = await admin
      .from("trip_plans")
      .select("id, destination, days, start_date")
      .eq("id", refine.data.planId)
      .eq("user_id", userId)
      .maybeSingle();
    if (!plan) return json({ error: "not_found" }, 404);
    const { data: last } = await admin
      .from("trip_plan_versions")
      .select("version, plan")
      .eq("plan_id", plan.id)
      .order("version", { ascending: false })
      .limit(1)
      .single();
    if (!last) return json({ error: "not_found" }, 404);

    const original: TravelRequest = { destination: plan.destination, days: plan.days, startDate: plan.start_date };
    planId = plan.id;
    version = last.version + 1;
    feedback = refine.data.feedback;
    messages = [
      { role: "user", content: firstRequestText(original, profile) },
      { role: "assistant", content: JSON.stringify(last.plan) },
      { role: "user", content: feedbackText(feedback) },
    ];
  } else {
    const parsed = TravelRequestSchema.safeParse(body);
    if (!parsed.success) return json({ error: "bad_request" }, 400);
    const { data: plan, error } = await admin
      .from("trip_plans")
      .insert({
        user_id: userId,
        destination: parsed.data.destination,
        days: parsed.data.days,
        start_date: parsed.data.startDate ?? null,
      })
      .select("id")
      .single();
    if (error || !plan) return json({ error: "db_error" }, 500);
    planId = plan.id;
    version = 1;
    messages = [{ role: "user", content: firstRequestText(parsed.data, profile) }];
  }

  let plan: Plan | null = null;
  let usage = { input_tokens: 0, output_tokens: 0 };
  try {
    const response = await anthropic.messages.parse({
      model: MODEL,
      max_tokens: 16000,
      system: SYSTEM_PROMPT,
      messages,
      output_config: { effort: "medium", format: zodOutputFormat(PlanSchema) },
    });
    usage = response.usage;
    if (response.stop_reason === "refusal") return json({ error: "refused" }, 422);
    if (!response.parsed_output) return json({ error: "ai_error" }, 502);
    plan = response.parsed_output;
  } catch (e) {
    if (e instanceof Anthropic.RateLimitError) return json({ error: "busy" }, 503);
    if (e instanceof Anthropic.APIError) {
      console.error("Anthropic API", e.status, e.message);
      return json({ error: "ai_error" }, 502);
    }
    throw e;
  } finally {
    // Nieudany pierwszy plan nie zostawia pustego wpisu.
    if (!plan && version === 1) await admin.from("trip_plans").delete().eq("id", planId);
    await admin.from("planner_requests").insert({
      user_id: userId,
      model: MODEL,
      input_tokens: usage.input_tokens,
      output_tokens: usage.output_tokens,
    });
  }

  const { error: saveError } = await admin
    .from("trip_plan_versions")
    .insert({ plan_id: planId, version, feedback, plan, model: MODEL });
  if (saveError) return json({ error: "db_error" }, 500);

  return json({ planId, version, plan });
});
