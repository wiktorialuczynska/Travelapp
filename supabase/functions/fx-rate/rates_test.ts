import { assertEquals } from "jsr:@std/assert@1";
import { frankfurterUrl, parseFrankfurter, parseQuery } from "./rates.ts";

Deno.test("zapytanie: waluty wielkimi literami, dzień domyślnie dzisiejszy, bez przyszłości", () => {
  assertEquals(parseQuery({ from: "eur", to: "pln" }, "2026-12-10"), { from: "EUR", to: "PLN", day: "2026-12-10" });
  assertEquals(parseQuery({ from: "EUR", to: "PLN", day: "2027-01-01" }, "2026-12-10")?.day, "2026-12-10");
  assertEquals(parseQuery({ from: "EURO", to: "PLN" }, "2026-12-10"), null);
  assertEquals(parseQuery({ from: "EUR", to: "PLN", day: "10.12.2026" }, "2026-12-10"), null);
  assertEquals(parseQuery(null, "2026-12-10"), null);
});

Deno.test("adres i odpowiedź frankfurter.dev", () => {
  assertEquals(
    frankfurterUrl({ day: "2026-12-05", from: "EUR", to: "PLN" }),
    "https://api.frankfurter.dev/v1/2026-12-05?base=EUR&symbols=PLN",
  );
  assertEquals(parseFrankfurter({ amount: 1, base: "EUR", date: "2026-12-04", rates: { PLN: 4.2311 } }, "PLN"), {
    rate: 4.2311,
    rateDate: "2026-12-04",
  });
  assertEquals(parseFrankfurter({ rates: {} }, "PLN"), null);
});
