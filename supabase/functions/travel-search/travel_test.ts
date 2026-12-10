import { assertEquals } from "jsr:@std/assert@1";
import {
  configFromEnv,
  flightsUrl,
  linkRequest,
  parseFlights,
  parseLink,
  parsePlaces,
  parseQuery,
  placesUrl,
} from "./travel.ts";

const config = { token: "t", marker: "123", trs: "456" };

Deno.test("zapytanie o loty: kody IATA, daty, waluta", () => {
  assertEquals(
    parseQuery({ action: "flights", origin: "waw", destination: "LIS", departDate: "2027-03-15", currency: "EUR" }),
    {
      action: "flights",
      origin: "WAW",
      destination: "LIS",
      departDate: "2027-03-15",
      returnDate: undefined,
      currency: "eur",
      direct: false,
    },
  );
  // Ten sam port, zła data, powrót przed wylotem, nieznana akcja.
  assertEquals(parseQuery({ action: "flights", origin: "WAW", destination: "WAW", departDate: "2027-03-15" }), null);
  assertEquals(parseQuery({ action: "flights", origin: "WAW", destination: "LIS", departDate: "15.03.2027" }), null);
  assertEquals(
    parseQuery({
      action: "flights",
      origin: "WAW",
      destination: "LIS",
      departDate: "2027-03-15",
      returnDate: "2027-03-10",
    }),
    null,
  );
  assertEquals(parseQuery({ action: "hack" }), null);
  // Nieznana waluta → PLN.
  const q = parseQuery({ action: "flights", origin: "WAW", destination: "LIS", departDate: "2027-03-15", currency: "BTC" });
  assertEquals(q?.action === "flights" && q.currency, "pln");
});

Deno.test("link partnerski tylko dla Aviasales i Omio, tylko https", () => {
  assertEquals(parseQuery({ action: "link", url: "https://www.aviasales.com/search/WAW1503LIS1" })?.action, "link");
  assertEquals(parseQuery({ action: "link", url: "https://www.omio.pl/" })?.action, "link");
  assertEquals(parseQuery({ action: "link", url: "http://www.aviasales.com/search/WAW1503LIS1" }), null);
  assertEquals(parseQuery({ action: "link", url: "https://evil.example/aviasales.com" }), null);
  assertEquals(parseQuery({ action: "link", url: "https://aviasales.com.evil.example/" }), null);
});

Deno.test("adres zapytania o ceny i odpowiedź", () => {
  const q = parseQuery({
    action: "flights",
    origin: "WAW",
    destination: "LIS",
    departDate: "2027-03-15",
    returnDate: "2027-03-22",
    direct: true,
  });
  if (q?.action !== "flights") throw new Error("parse");
  const url = new URL(flightsUrl(q, { ...config, market: "pl" }));
  assertEquals(url.pathname, "/aviasales/v3/prices_for_dates");
  assertEquals(url.searchParams.get("return_at"), "2027-03-22");
  assertEquals(url.searchParams.get("one_way"), "false");
  assertEquals(url.searchParams.get("direct"), "true");
  assertEquals(url.searchParams.get("market"), "pl");
  assertEquals(url.searchParams.get("token"), null);

  const offers = parseFlights(
    {
      success: true,
      data: [
        {
          origin: "WAW",
          destination: "LIS",
          origin_airport: "WAW",
          destination_airport: "LIS",
          price: 912,
          airline: "TP",
          flight_number: 1245,
          departure_at: "2027-03-15T06:10:00+01:00",
          return_at: "2027-03-22T18:00:00+00:00",
          transfers: 0,
          return_transfers: 0,
          duration_to: 260,
          duration_back: 255,
          link: "/search/WAW1503LIS22031?t=TP",
        },
        { price: 640, airline: "FR", departure_at: "2027-03-15T09:00:00+01:00", transfers: 1, link: "/search/x" },
        { price: "zły", departure_at: "2027-03-15", link: "/search/y" },
        { price: 100, departure_at: "2027-03-15", link: "https://evil.example" },
      ],
    },
    "pln",
  );
  assertEquals(offers.map((o) => o.price), [640, 912]);
  assertEquals(offers[1].url, "https://www.aviasales.com/search/WAW1503LIS22031?t=TP");
  assertEquals(offers[1].flightNumber, "1245");
  assertEquals(offers[1].currency, "PLN");
  assertEquals(parseFlights({ success: false, data: null }, "pln"), []);
});

Deno.test("miejsca z autocomplete", () => {
  const q = parseQuery({ action: "places", term: " Lizb ", language: "pl" });
  if (q?.action !== "places") throw new Error("parse");
  const url = new URL(placesUrl(q));
  assertEquals(url.searchParams.get("term"), "Lizb");
  assertEquals(url.searchParams.getAll("types[]"), ["city", "airport"]);
  assertEquals(parseQuery({ action: "places", term: "L" }), null);
  assertEquals(
    parsePlaces([
      { code: "LIS", name: "Lizbona", country_name: "Portugalia", type: "city", coordinates: { lat: 38.72, lon: -9.14 } },
      { code: "PT", name: "Portugalia", type: "country" },
      { code: "lis", name: "Humberto Delgado", city_name: "Lizbona", country_name: "Portugalia", type: "airport" },
    ]),
    [
      { code: "LIS", name: "Lizbona", city: "Lizbona", country: "Portugalia", type: "city", lat: 38.72, lon: -9.14 },
      { code: "LIS", name: "Humberto Delgado", city: "Lizbona", country: "Portugalia", type: "airport" },
    ],
  );
});

Deno.test("sekrety i link partnerski", () => {
  assertEquals(configFromEnv(() => undefined), null);
  const env: Record<string, string> = { TRAVELPAYOUTS_TOKEN: "t", TRAVELPAYOUTS_MARKER: "123", TRAVELPAYOUTS_TRS: "456" };
  assertEquals(configFromEnv((n) => env[n]), { token: "t", marker: "123", trs: "456", market: undefined });

  const { url, init } = linkRequest({ action: "link", url: "https://www.omio.pl/" }, config);
  assertEquals(url, "https://api.travelpayouts.com/links/v1/create");
  assertEquals(JSON.parse(init.body as string).marker, 123);
  assertEquals(
    parseLink({ result: { links: [{ code: "success", partner_url: "https://aviasales.tp.st/abc" }] } }),
    "https://aviasales.tp.st/abc",
  );
  assertEquals(parseLink({ result: { links: [{ code: "failed", message: "trs is not subscribed" }] } }), null);
  assertEquals(parseLink({}), null);
});
