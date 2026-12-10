// Funkcja send-invite: wysyła maila z zaproszeniem na wyjazd do osoby zaproszonej po adresie.
//
// POST { member_id, language? } z tokenem użytkownika → { sent: true } albo { sent: false, reason }
// Wysyła tylko uczestnik tego samego wyjazdu, tylko na adres z zaproszenia, najwyżej raz na 10 minut
// dla jednej osoby i 30 maili na dobę od jednego użytkownika.
//
// Poczta przez SMTP (sekrety SMTP_USER, SMTP_PASS, opcjonalnie SMTP_HOST, domyślnie smtp.gmail.com, port 465,
// i MAIL_FROM). Bez sekretów odpowiada { sent: false, reason: "not_configured" }, a aplikacja proponuje
// wysłanie zaproszenia samemu.
import { createClient } from "@supabase/supabase-js";
import nodemailer from "nodemailer";
import { inviteHtml, inviteSubject, inviteText, mailLanguage } from "./invite_mail.ts";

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
const APP_URL = Deno.env.get("APP_URL") ?? "https://wiktorialuczynska.github.io/podrozniczy-web/";
const RESEND_AFTER_MS = 10 * 60 * 1000;
const DAILY_LIMIT = 30;

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  if (req.method !== "POST") return json({ error: "method_not_allowed" }, 405);

  const token = (req.headers.get("Authorization") ?? "").replace(/^Bearer\s+/i, "");
  const { data: userData } = await admin.auth.getUser(token);
  const uid = userData?.user?.id;
  if (!uid) return json({ error: "unauthorized" }, 401);

  let body: { member_id?: unknown; language?: unknown } = {};
  try {
    body = await req.json();
  } catch {
    return json({ error: "bad_request" }, 400);
  }
  const memberId = typeof body.member_id === "string" ? body.member_id : "";
  const language = mailLanguage(body.language);
  if (!/^[0-9a-f-]{36}$/i.test(memberId)) return json({ error: "bad_request" }, 400);

  const { data: invited } = await admin
    .from("trip_members")
    .select("id, trip_id, display_name, invite_email, invite_sent_at, user_id, trips(name)")
    .eq("id", memberId)
    .maybeSingle();
  if (!invited || !invited.invite_email || invited.user_id) return json({ error: "not_found" }, 404);

  const { data: me } = await admin
    .from("trip_members")
    .select("id")
    .eq("trip_id", invited.trip_id)
    .eq("user_id", uid)
    .maybeSingle();
  if (!me) return json({ error: "not_found" }, 404);

  if (invited.invite_sent_at && Date.now() - Date.parse(invited.invite_sent_at) < RESEND_AFTER_MS) {
    return json({ sent: false, reason: "too_soon" });
  }
  const since = new Date(Date.now() - 24 * 3600 * 1000).toISOString();
  const { count } = await admin
    .from("trip_members")
    .select("id", { count: "exact", head: true })
    .eq("invited_by", uid)
    .gte("invite_sent_at", since);
  if ((count ?? 0) >= DAILY_LIMIT) return json({ sent: false, reason: "daily_limit" });

  const smtpUser = Deno.env.get("SMTP_USER");
  const smtpPass = Deno.env.get("SMTP_PASS");
  if (!smtpUser || !smtpPass) return json({ sent: false, reason: "not_configured" });

  const { data: profile } = await admin.from("profiles").select("display_name").eq("id", uid).maybeSingle();
  const trip = (invited.trips as unknown as { name: string } | null)?.name ?? "";
  const mail = {
    inviter: profile?.display_name || userData!.user!.email || "Podróżniczy",
    trip,
    nickname: invited.display_name,
    email: invited.invite_email,
    appUrl: APP_URL,
    language,
  } as const;

  try {
    // Port 465 (SSL): porty 25 i 587 są zablokowane w funkcjach Supabase.
    const transport = nodemailer.createTransport({
      host: Deno.env.get("SMTP_HOST") ?? "smtp.gmail.com",
      port: 465,
      secure: true,
      auth: { user: smtpUser, pass: smtpPass },
    });
    await transport.sendMail({
      from: Deno.env.get("MAIL_FROM") ?? `Podróżniczy <${smtpUser}>`,
      to: invited.invite_email,
      subject: inviteSubject(mail),
      text: inviteText(mail),
      html: inviteHtml(mail),
    });
  } catch (e) {
    console.error("smtp", e instanceof Error ? e.message : e);
    return json({ sent: false, reason: "send_failed" });
  }

  await admin.from("trip_members").update({ invite_sent_at: new Date().toISOString() }).eq("id", memberId);
  return json({ sent: true });
});
