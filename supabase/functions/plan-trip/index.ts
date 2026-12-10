// Funkcja plan-trip: układa plan podróży przez AI i zapisuje go jako nową wersję.
//
// POST { destination, days, startDate?, notes? }          → nowy plan (wersja 1)
// POST { planId, feedback }                                → poprawiony plan (kolejna wersja)
// Odpowiedź: { planId, version, plan }
//
// Klucze AI są tylko tutaj, w sekretach Supabase, nigdy w aplikacji. Dostawcę wybiera providers.ts.
import { createClient } from "@supabase/supabase-js";
import { z } from "zod";
import {
  feedbackText,
  firstRequestText,
  planLanguage,
  type TravelerProfile,
  type TravelRequest,
  TravelRequestSchema,
} from "./planner.ts";
import { type ChatMessage, PlannerError, type PlanResult, providerFromEnv } from "./providers.ts";

const DAILY_LIMIT = Number(Deno.env.get("PLANNER_DAILY_LIMIT") ?? "20");

const RefineSchema = z.object({
  planId: z.string().uuid(),
  feedback: z.string().trim().min(1).max(1000),
});

// Bez klucza funkcja odpowiada „not_configured”, zamiast się wywracać.
const ai = providerFromEnv((name) => Deno.env.get(name));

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
  if (!ai) return json({ error: "not_configured" }, 503);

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
  let messages: ChatMessage[];

  const refine = RefineSchema.safeParse(body);
  if (refine.success) {
    // Poprawka istniejącego planu: bierzemy jego dane i ostatnią wersję.
    const { data: plan } = await admin
      .from("trip_plans")
      .select("id, destination, days, start_date, language")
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

    const original: TravelRequest = {
      destination: plan.destination,
      days: plan.days,
      startDate: plan.start_date,
      language: planLanguage(plan.language),
    };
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
        language: parsed.data.language,
      })
      .select("id")
      .single();
    if (error || !plan) return json({ error: "db_error" }, 500);
    planId = plan.id;
    version = 1;
    messages = [{ role: "user", content: firstRequestText(parsed.data, profile) }];
  }

  let result: PlanResult | null = null;
  let usage = { inputTokens: 0, outputTokens: 0 };
  try {
    result = await ai.generate(messages);
    usage = result;
  } catch (e) {
    if (!(e instanceof PlannerError)) throw e;
    if (e.usage) usage = e.usage;
    const status = { not_configured: 503, busy: 503, refused: 422, ai_error: 502 }[e.code];
    return json({ error: e.code }, status);
  } finally {
    // Nieudany pierwszy plan nie zostawia pustego wpisu.
    if (!result && version === 1) await admin.from("trip_plans").delete().eq("id", planId);
    await admin.from("planner_requests").insert({
      user_id: userId,
      model: `${ai.name}/${ai.model}`,
      input_tokens: usage.inputTokens,
      output_tokens: usage.outputTokens,
    });
  }
  const plan = result.plan;
  const model = `${ai.name}/${ai.model}`;

  const { error: saveError } = await admin
    .from("trip_plan_versions")
    .insert({ plan_id: planId, version, feedback, plan, model });
  if (saveError) return json({ error: "db_error" }, 500);

  return json({ planId, version, plan });
});
