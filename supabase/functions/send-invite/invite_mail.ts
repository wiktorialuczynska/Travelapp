// Treść maila z zaproszeniem na wyjazd (po polsku albo angielsku).

export interface InviteMail {
  inviter: string;
  trip: string;
  nickname: string;
  email: string;
  appUrl: string;
  language: "pl" | "en";
}

export function escapeHtml(s: string): string {
  return s.replace(/[&<>"']/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" })[c]!);
}

/** Usuwa znaki nowej linii, żeby nikt nie wstrzyknął nagłówków do tematu maila. */
function oneLine(s: string): string {
  return s.replace(/[\r\n]+/g, " ").trim();
}

export function inviteSubject(m: InviteMail): string {
  return m.language === "en"
    ? oneLine(`${m.inviter} invites you to “${m.trip}” on Podróżniczy`)
    : oneLine(`${m.inviter} zaprasza Cię na „${m.trip}” w Podróżniczym`);
}

export function inviteText(m: InviteMail): string {
  return m.language === "en"
    ? [
      `${m.inviter} invites you to the trip “${m.trip}” in Podróżniczy, an app for planning trips and sharing costs.`,
      `Your nickname on this trip: ${m.nickname}`,
      "",
      `Open the app and sign in with this address (${m.email}): ${m.appUrl}`,
      "After signing in you will see the invitation and can join with one tap.",
      "",
      "If you don't know this person, just ignore this e-mail.",
    ].join("\n")
    : [
      `${m.inviter} zaprasza Cię na wyjazd „${m.trip}” w Podróżniczym, aplikacji do planowania podróży i wspólnych rozliczeń.`,
      `Twój nick na tym wyjeździe: ${m.nickname}`,
      "",
      `Otwórz aplikację i zaloguj się tym adresem (${m.email}): ${m.appUrl}`,
      "Po zalogowaniu zobaczysz zaproszenie i dołączysz jednym kliknięciem.",
      "",
      "Jeśli nie znasz tej osoby, zignoruj tę wiadomość.",
    ].join("\n");
}

export function inviteHtml(m: InviteMail): string {
  const e = { ...m, inviter: escapeHtml(m.inviter), trip: escapeHtml(m.trip), nickname: escapeHtml(m.nickname) };
  const en = m.language === "en";
  const lead = en
    ? `<b>${e.inviter}</b> invites you to the trip <b>“${e.trip}”</b> in Podróżniczy.`
    : `<b>${e.inviter}</b> zaprasza Cię na wyjazd <b>„${e.trip}”</b> w Podróżniczym.`;
  const nick = en ? `Your nickname on this trip: ${e.nickname}` : `Twój nick na tym wyjeździe: ${e.nickname}`;
  const how = en
    ? `Sign in with <b>${escapeHtml(m.email)}</b>. After signing in you will see the invitation and can join with one tap.`
    : `Zaloguj się adresem <b>${escapeHtml(m.email)}</b>. Po zalogowaniu zobaczysz zaproszenie i dołączysz jednym kliknięciem.`;
  const button = en ? "Open Podróżniczy" : "Otwórz Podróżniczy";
  const ignore = en
    ? "If you don't know this person, just ignore this e-mail."
    : "Jeśli nie znasz tej osoby, zignoruj tę wiadomość.";
  return `<div style="font-family:system-ui,sans-serif;background:#FFF0EA;padding:24px;color:#23142B">
<div style="max-width:480px;margin:0 auto;background:#fff;border-radius:22px;padding:24px">
<p style="font-size:18px">${lead}</p>
<p>${nick}</p>
<p>${how}</p>
<p><a href="${escapeHtml(m.appUrl)}" style="display:inline-block;background:#E2302C;color:#fff;padding:12px 22px;border-radius:99px;text-decoration:none;font-weight:700">${button}</a></p>
<p style="font-size:12px;color:#6A5665">${ignore}</p>
</div></div>`;
}
