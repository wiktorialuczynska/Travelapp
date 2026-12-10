import { assert, assertEquals, assertStringIncludes } from "jsr:@std/assert@1";
import { zodOutputFormat } from "@anthropic-ai/sdk/helpers/zod";
import {
  describeTraveler,
  feedbackText,
  firstRequestText,
  planLanguage,
  PlanSchema,
  TravelRequestSchema,
} from "./planner.ts";

const profile = {
  interests: ["jedzenie", "historia"],
  birth_year: 1996,
  style: "backpacker" as const,
  tempo: 4,
  daily_budget: 200,
};

Deno.test("prośba o plan zawiera cel, liczbę dni i preferencje", () => {
  const text = firstRequestText({ destination: "Lizbona", days: 3, startDate: "2027-05-01" }, profile);
  assertStringIncludes(text, "Lizbona, 3 dni, od 2027-05-01");
  assertStringIncludes(text, "jedzenie, historia");
  assertStringIncludes(text, "200 PLN");
  assertStringIncludes(text, "budżetowy");
});

Deno.test("jeden dzień w liczbie pojedynczej", () => {
  assertStringIncludes(firstRequestText({ destination: "Kraków", days: 1 }, null), "Kraków, 1 dzień.");
});

Deno.test("wiek liczony z roku urodzenia", () => {
  assertStringIncludes(describeTraveler(profile, new Date("2026-12-05")), "ok. 30 lat");
});

Deno.test("brak profilu daje domyślny opis", () => {
  assertStringIncludes(describeTraveler(null), "Brak zapisanych preferencji");
});

Deno.test("poprawka przekazuje uwagi", () => {
  assertStringIncludes(feedbackText("mniej muzeów"), "mniej muzeów");
});

Deno.test("schemat planu da się wysłać jako structured output", () => {
  const format = zodOutputFormat(PlanSchema);
  assertEquals(format.type, "json_schema");
  assert(JSON.stringify(format.schema).includes("hiddenGem"));
});

Deno.test("schemat przyjmuje przykładowy plan", () => {
  const plan = PlanSchema.parse({
    title: "Lizbona",
    summary: "Trzy dni.",
    days: [{
      day: 1,
      theme: "Belém",
      stops: [{
        time: "09:00",
        name: "Pastéis de Belém",
        description: "Śniadanie.",
        category: "food",
        durationMinutes: 45,
        costPln: 8,
        openingHours: "8:00-23:00",
        transport: "Tramwaj 15E, 25 min",
        hiddenGem: false,
        funFact: "",
      }],
    }],
    totalCostPln: 8,
    tips: ["Kup kartę Viva Viagem."],
  });
  assertEquals(plan.days[0].stops[0].costPln, 8);
});

Deno.test("plan po angielsku: prośba mówi, w jakim języku pisać", () => {
  const en = firstRequestText({ destination: "Lisbon", days: 2, language: "en" }, null);
  assertStringIncludes(en, "angielski");
  const pl = firstRequestText({ destination: "Lizbona", days: 2, language: "pl" }, null);
  assertStringIncludes(pl, "Język planu: polski.");
});

Deno.test("plan po ukraińsku i niemiecku; nieznany kod to polski", () => {
  assertStringIncludes(firstRequestText({ destination: "Kyiv", days: 2, language: "uk" }, null), "ukraiński");
  assertStringIncludes(firstRequestText({ destination: "Wien", days: 2, language: "de" }, null), "niemiecki");
  assertEquals(planLanguage("xx"), "pl");
  assertEquals(TravelRequestSchema.safeParse({ destination: "Roma", days: 3, language: "it" }).success, true);
});
