// Funkcja delete-account: usuwa konto zalogowanej osoby i jej dane.
//
// POST { confirm: true } z tokenem użytkownika → { deleted: true }
// Kolejność: przekazanie wspólnych wyjazdów innym, usunięcie zdjęć profilowych, usunięcie użytkownika
// (kaskada usuwa profil, mapę, plany i wyjazdy bez innych osób z kontem).
import { createClient } from "@supabase/supabase-js";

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

  const token = (req.headers.get("Authorization") ?? "").replace(/^Bearer\s+/i, "");
  const { data: userData, error: userError } = await admin.auth.getUser(token);
  const uid = userData?.user?.id;
  if (userError || !uid) return json({ error: "unauthorized" }, 401);

  let body: { confirm?: unknown } = {};
  try {
    body = await req.json();
  } catch {
    // brak treści = brak potwierdzenia
  }
  if (body.confirm !== true) return json({ error: "confirm_required" }, 400);

  const { error: prepError } = await admin.rpc("prepare_account_deletion", { p_uid: uid });
  if (prepError) {
    console.error("prepare_account_deletion", prepError);
    return json({ error: "failed" }, 500);
  }

  const { data: files } = await admin.storage.from("avatars").list(uid, { limit: 100 });
  if (files && files.length > 0) {
    const { error } = await admin.storage.from("avatars").remove(files.map((f) => `${uid}/${f.name}`));
    if (error) console.error("avatars", error);
  }

  const { error: deleteError } = await admin.auth.admin.deleteUser(uid);
  if (deleteError) {
    console.error("deleteUser", deleteError);
    return json({ error: "failed" }, 500);
  }
  return json({ deleted: true });
});
