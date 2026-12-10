// Wspólna logika planera: schemat planu i treść poleceń dla modelu.
// Bez zależności od Deno, żeby dało się ją testować osobno.
import { z } from "zod";

/** Języki planu (te same co języki aplikacji). */
export const PLAN_LANGUAGES = ["pl", "en", "de", "es", "fr", "it", "uk"] as const;
export type PlanLanguage = (typeof PLAN_LANGUAGES)[number];

export const StopSchema = z.object({
  time: z.string().describe("Godzina rozpoczęcia w formacie HH:MM"),
  name: z.string(),
  description: z.string().describe("1-2 zdania: co tu robić i dlaczego warto"),
  category: z.enum(["sight", "food", "nature", "museum", "nightlife", "shopping", "activity", "transport"]),
  durationMinutes: z.number().int(),
  costPln: z.number().describe("Szacowany koszt na osobę w PLN, 0 gdy za darmo"),
  openingHours: z.string().describe("Godziny otwarcia w ten dzień albo pusty tekst, gdy nie dotyczy"),
  transport: z.string().describe("Jak dojechać z poprzedniego punktu: środek, linia, czas"),
  hiddenGem: z.boolean().describe("true dla miejsc mało znanych turystom"),
  funFact: z.string().describe("Ciekawostka o miejscu albo pusty tekst"),
});

export const DaySchema = z.object({
  day: z.number().int(),
  theme: z.string().describe("Krótki temat dnia, np. Stare miasto i punkty widokowe"),
  stops: z.array(StopSchema),
});

export const PlanSchema = z.object({
  title: z.string(),
  summary: z.string().describe("2-3 zdania o całym planie"),
  days: z.array(DaySchema),
  totalCostPln: z.number().describe("Suma kosztów punktów planu na osobę w PLN"),
  tips: z.array(z.string()).describe("3-5 praktycznych rad, np. bilety, zwyczaje, bezpieczeństwo"),
});

export type Plan = z.infer<typeof PlanSchema>;

export const TravelRequestSchema = z.object({
  destination: z.string().trim().min(1).max(120),
  days: z.number().int().min(1).max(14),
  startDate: z.string().regex(/^\d{4}-\d{2}-\d{2}$/).nullish(),
  notes: z.string().max(500).nullish(),
  language: z.enum(PLAN_LANGUAGES).default("pl"),
});

export type TravelRequest = z.input<typeof TravelRequestSchema>;

/** Preferencje z tabeli traveler_profiles. */
export interface TravelerProfile {
  interests: string[];
  birth_year: number | null;
  style: "backpacker" | "comfort" | "luxury";
  tempo: number;
  daily_budget: number;
}

const styleLabel = {
  backpacker: "budżetowy (hostele, transport publiczny, tanie jedzenie)",
  comfort: "komfortowy (dobre restauracje, czasem taksówka)",
  luxury: "luksusowy (najlepsze miejsca, wygoda ponad cenę)",
} as const;

const tempoLabel = [
  "",
  "bardzo spokojne (2-3 punkty dziennie)",
  "spokojne",
  "zrównoważone",
  "intensywne",
  "maraton (jak najwięcej punktów)",
];

export const SYSTEM_PROMPT = `Jesteś planerem podróży w polskiej aplikacji Podróżniczy.
Układasz plan dzień po dniu dla konkretnej osoby. Piszesz w języku podanym w prośbie (domyślnie po polsku).

Zasady:
- Kolejność punktów w dniu ma sens geograficzny: bez skakania po mieście tam i z powrotem.
- Godziny są realistyczne: uwzględnij dojazd, posiłki i godziny otwarcia.
- Dopasuj liczbę punktów do tempa, a koszty do budżetu dziennego.
- W każdym dniu umieść co najmniej jedno mało znane miejsce (hiddenGem: true), które lubią mieszkańcy.
- Podawaj koszty w PLN na osobę. Gdy nie znasz dokładnej ceny, podaj rozsądny szacunek.
- Godziny otwarcia podawaj tylko, gdy je znasz; w przeciwnym razie zostaw pusty tekst.
- Gdy użytkownik prosi o poprawki, zmień tylko to, o co prosi, a resztę planu zostaw.`;

export function describeTraveler(p: TravelerProfile | null, now = new Date()): string {
  if (!p) return "Brak zapisanych preferencji: zaplanuj zrównoważony, komfortowy wyjazd.";
  const lines = [
    `Styl podróżowania: ${styleLabel[p.style] ?? styleLabel.comfort}.`,
    `Tempo: ${tempoLabel[p.tempo] ?? tempoLabel[3]}.`,
    `Budżet dzienny na osobę (bez noclegu): ok. ${p.daily_budget} PLN.`,
  ];
  if (p.interests.length) lines.push(`Zainteresowania: ${p.interests.join(", ")}.`);
  if (p.birth_year) lines.push(`Wiek: ok. ${now.getFullYear() - p.birth_year} lat.`);
  return lines.join("\n");
}

export function firstRequestText(req: TravelRequest, profile: TravelerProfile | null): string {
  const when = req.startDate ? `, od ${req.startDate}` : "";
  const parts = [
    `Zaplanuj wyjazd: ${req.destination}, ${req.days} ${req.days === 1 ? "dzień" : "dni"}${when}.`,
    "",
    "O podróżniku:",
    describeTraveler(profile),
  ];
  if (req.notes) parts.push("", `Dodatkowe uwagi: ${req.notes}`);
  parts.push("", languageLine(req.language));
  return parts.join("\n");
}

const LANGUAGE_NAMES: Record<PlanLanguage, string> = {
  pl: "polski",
  en: "angielski",
  de: "niemiecki",
  es: "hiszpański",
  fr: "francuski",
  it: "włoski",
  uk: "ukraiński",
};

/** Zamienia dowolny kod na obsługiwany język planu (domyślnie polski). */
export function planLanguage(code: unknown): PlanLanguage {
  return (PLAN_LANGUAGES as readonly unknown[]).includes(code) ? (code as PlanLanguage) : "pl";
}

/** Język wszystkich tekstów w planie (nazwy własne zostają oryginalne). */
export function languageLine(language: PlanLanguage | undefined): string {
  const lang = planLanguage(language);
  if (lang === "pl") return "Język planu: polski.";
  const name = LANGUAGE_NAMES[lang];
  return `Język planu: ${name}. Wszystkie teksty w planie (tytuł, opisy, rady) napisz w języku: ${name}.`;
}

export function feedbackText(feedback: string): string {
  return `Popraw plan. Uwagi: ${feedback}\nZwróć cały plan po zmianach.`;
}
