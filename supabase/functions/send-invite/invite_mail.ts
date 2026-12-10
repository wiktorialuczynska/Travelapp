// Treść maila z zaproszeniem na wyjazd, w języku aplikacji osoby zapraszającej (7 języków).

export const MAIL_LANGUAGES = ["pl", "en", "de", "es", "fr", "it", "uk"] as const;
export type MailLanguage = typeof MAIL_LANGUAGES[number];

/** Język z żądania; nieznany albo brak → polski (jak dotąd). */
export function mailLanguage(value: unknown): MailLanguage {
  return MAIL_LANGUAGES.includes(value as MailLanguage) ? value as MailLanguage : "pl";
}

export interface InviteMail {
  inviter: string;
  trip: string;
  nickname: string;
  email: string;
  appUrl: string;
  language: MailLanguage;
}

interface Texts {
  /** Temat; {inviter} i {trip} wstawiane przy budowie. */
  subject: string;
  /** Pierwsze zdanie w treści tekstowej. */
  intro: string;
  /** To samo zdanie w HTML ({inviter} i {trip} pogrubione). */
  lead: string;
  nick: string;
  /** Instrukcja w treści tekstowej: {email}, {url}. */
  openText: string;
  /** Instrukcja w HTML: {email} pogrubiony. */
  signIn: string;
  join: string;
  button: string;
  ignore: string;
}

const TEXTS: Record<MailLanguage, Texts> = {
  pl: {
    subject: "{inviter} zaprasza Cię na „{trip}” w Podróżniczym",
    intro:
      "{inviter} zaprasza Cię na wyjazd „{trip}” w Podróżniczym, aplikacji do planowania podróży i wspólnych rozliczeń.",
    lead: "{inviter} zaprasza Cię na wyjazd „{trip}” w Podróżniczym.",
    nick: "Twój nick na tym wyjeździe:",
    openText: "Otwórz aplikację i zaloguj się tym adresem ({email}): {url}",
    signIn: "Zaloguj się adresem {email}.",
    join: "Po zalogowaniu zobaczysz zaproszenie i dołączysz jednym kliknięciem.",
    button: "Otwórz Podróżniczy",
    ignore: "Jeśli nie znasz tej osoby, zignoruj tę wiadomość.",
  },
  en: {
    subject: "{inviter} invites you to “{trip}” on Podróżniczy",
    intro: "{inviter} invites you to the trip “{trip}” in Podróżniczy, an app for planning trips and sharing costs.",
    lead: "{inviter} invites you to the trip “{trip}” in Podróżniczy.",
    nick: "Your nickname on this trip:",
    openText: "Open the app and sign in with this address ({email}): {url}",
    signIn: "Sign in with {email}.",
    join: "After signing in you will see the invitation and can join with one tap.",
    button: "Open Podróżniczy",
    ignore: "If you don't know this person, just ignore this e-mail.",
  },
  de: {
    subject: "{inviter} lädt dich zu „{trip}“ in Podróżniczy ein",
    intro:
      "{inviter} lädt dich zur Reise „{trip}“ in Podróżniczy ein, einer App zum Planen von Reisen und Teilen von Kosten.",
    lead: "{inviter} lädt dich zur Reise „{trip}“ in Podróżniczy ein.",
    nick: "Dein Spitzname auf dieser Reise:",
    openText: "Öffne die App und melde dich mit dieser Adresse an ({email}): {url}",
    signIn: "Melde dich mit {email} an.",
    join: "Nach der Anmeldung siehst du die Einladung und kannst mit einem Tipp beitreten.",
    button: "Podróżniczy öffnen",
    ignore: "Wenn du diese Person nicht kennst, ignoriere diese E-Mail einfach.",
  },
  es: {
    subject: "{inviter} te invita a «{trip}» en Podróżniczy",
    intro:
      "{inviter} te invita al viaje «{trip}» en Podróżniczy, una app para planificar viajes y repartir gastos.",
    lead: "{inviter} te invita al viaje «{trip}» en Podróżniczy.",
    nick: "Tu apodo en este viaje:",
    openText: "Abre la app e inicia sesión con esta dirección ({email}): {url}",
    signIn: "Inicia sesión con {email}.",
    join: "Después de iniciar sesión verás la invitación y podrás unirte con un toque.",
    button: "Abrir Podróżniczy",
    ignore: "Si no conoces a esta persona, ignora este e-mail.",
  },
  fr: {
    subject: "{inviter} t’invite à « {trip} » sur Podróżniczy",
    intro:
      "{inviter} t’invite au voyage « {trip} » sur Podróżniczy, une app pour planifier des voyages et partager les dépenses.",
    lead: "{inviter} t’invite au voyage « {trip} » sur Podróżniczy.",
    nick: "Ton pseudo pour ce voyage :",
    openText: "Ouvre l’app et connecte-toi avec cette adresse ({email}) : {url}",
    signIn: "Connecte-toi avec {email}.",
    join: "Une fois connecté·e, tu verras l’invitation et pourras rejoindre le voyage en un geste.",
    button: "Ouvrir Podróżniczy",
    ignore: "Si tu ne connais pas cette personne, ignore simplement cet e-mail.",
  },
  it: {
    subject: "{inviter} ti invita a «{trip}» su Podróżniczy",
    intro:
      "{inviter} ti invita al viaggio «{trip}» su Podróżniczy, un’app per pianificare viaggi e dividere le spese.",
    lead: "{inviter} ti invita al viaggio «{trip}» su Podróżniczy.",
    nick: "Il tuo nickname in questo viaggio:",
    openText: "Apri l’app e accedi con questo indirizzo ({email}): {url}",
    signIn: "Accedi con {email}.",
    join: "Dopo l’accesso vedrai l’invito e potrai unirti con un tocco.",
    button: "Apri Podróżniczy",
    ignore: "Se non conosci questa persona, ignora questa e-mail.",
  },
  uk: {
    subject: "{inviter} запрошує тебе до «{trip}» у Podróżniczy",
    intro:
      "{inviter} запрошує тебе в поїздку «{trip}» у Podróżniczy, застосунку для планування подорожей і спільних витрат.",
    lead: "{inviter} запрошує тебе в поїздку «{trip}» у Podróżniczy.",
    nick: "Твій нікнейм у цій поїздці:",
    openText: "Відкрий застосунок і увійди з цією адресою ({email}): {url}",
    signIn: "Увійди з адресою {email}.",
    join: "Після входу ти побачиш запрошення і зможеш приєднатися одним дотиком.",
    button: "Відкрити Podróżniczy",
    ignore: "Якщо ти не знаєш цієї людини, просто проігноруй цей лист.",
  },
};

export function escapeHtml(s: string): string {
  return s.replace(/[&<>"']/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" })[c]!);
}

/** Usuwa znaki nowej linii, żeby nikt nie wstrzyknął nagłówków do tematu maila. */
function oneLine(s: string): string {
  return s.replace(/[\r\n]+/g, " ").trim();
}

/** Wstawia wartości w {pola} jednym przebiegiem, więc tekst użytkownika nie jest drugi raz podmieniany. */
function fill(template: string, values: Record<string, string>): string {
  return template.replace(/\{(\w+)\}/g, (all, key: string) => values[key] ?? all);
}

function texts(m: InviteMail): Texts {
  return TEXTS[m.language] ?? TEXTS.pl;
}

export function inviteSubject(m: InviteMail): string {
  return oneLine(fill(texts(m).subject, { inviter: m.inviter, trip: m.trip }));
}

export function inviteText(m: InviteMail): string {
  const t = texts(m);
  return [
    fill(t.intro, { inviter: m.inviter, trip: m.trip }),
    `${t.nick} ${m.nickname}`,
    "",
    fill(t.openText, { email: m.email, url: m.appUrl }),
    t.join,
    "",
    t.ignore,
  ].join("\n");
}

export function inviteHtml(m: InviteMail): string {
  const t = texts(m);
  const lead = fill(escapeHtml(t.lead), {
    inviter: `<b>${escapeHtml(m.inviter)}</b>`,
    trip: `<b>${escapeHtml(m.trip)}</b>`,
  });
  const signIn = fill(escapeHtml(t.signIn), { email: `<b>${escapeHtml(m.email)}</b>` });
  // Kolory jak w lib/theme/app_tokens.dart (wariant A, kontrast WCAG AA).
  return `<div lang="${m.language}" style="font-family:system-ui,sans-serif;background:#FFF0EA;padding:24px;color:#23142B">
<div style="max-width:480px;margin:0 auto;background:#fff;border-radius:22px;padding:24px">
<p style="font-size:18px">${lead}</p>
<p>${escapeHtml(t.nick)} ${escapeHtml(m.nickname)}</p>
<p>${signIn} ${escapeHtml(t.join)}</p>
<p><a href="${escapeHtml(m.appUrl)}" style="display:inline-block;background:#CA201C;color:#fff;padding:12px 22px;border-radius:99px;text-decoration:none;font-weight:700">${
    escapeHtml(t.button)
  }</a></p>
<p style="font-size:13px;color:#5F4D5A">${escapeHtml(t.ignore)}</p>
</div></div>`;
}
