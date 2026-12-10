import { assert, assertEquals, assertStringIncludes } from "jsr:@std/assert@1";
import { escapeHtml, inviteHtml, inviteSubject, inviteText, MAIL_LANGUAGES, mailLanguage } from "./invite_mail.ts";

const base = {
  inviter: "Ola",
  trip: "Lizbona",
  nickname: "Wika",
  email: "wika@example.com",
  appUrl: "https://example.com/app/",
  language: "pl" as const,
};

Deno.test("temat i treść po polsku i angielsku", () => {
  assertEquals(inviteSubject(base), "Ola zaprasza Cię na „Lizbona” w Podróżniczym");
  assertEquals(inviteSubject({ ...base, language: "en" }), "Ola invites you to “Lizbona” on Podróżniczy");
  assertStringIncludes(inviteText(base), "Twój nick na tym wyjeździe: Wika");
  assertStringIncludes(inviteText(base), "https://example.com/app/");
});

Deno.test("HTML jest bezpieczny, a temat jednolinijkowy", () => {
  const evil = { ...base, inviter: "<script>x</script>", trip: "A\r\nBcc: spam@example.com" };
  assert(!inviteHtml(evil).includes("<script>"));
  assertStringIncludes(inviteHtml(evil), "&lt;script&gt;");
  assert(!inviteSubject(evil).includes("\n"));
  assertEquals(escapeHtml(`"a"&'b'`), "&quot;a&quot;&amp;&#39;b&#39;");
});

Deno.test("wszystkie 7 języków mają temat, nick i przycisk", () => {
  for (const language of MAIL_LANGUAGES) {
    const m = { ...base, language };
    assertStringIncludes(inviteSubject(m), "Ola");
    assertStringIncludes(inviteSubject(m), "Lizbona");
    assertStringIncludes(inviteText(m), "Wika");
    assertStringIncludes(inviteText(m), "https://example.com/app/");
    assertStringIncludes(inviteHtml(m), "<b>wika@example.com</b>");
    assert(!inviteText(m).includes("{"), `pusty znacznik w ${language}`);
  }
  assertStringIncludes(inviteSubject({ ...base, language: "de" }), "lädt dich");
  assertStringIncludes(inviteHtml({ ...base, language: "uk" }), "Відкрити Podróżniczy");
});

Deno.test("nieznany język → polski; nazwa z {trip} nie jest podmieniana drugi raz", () => {
  assertEquals(mailLanguage("xx"), "pl");
  assertEquals(mailLanguage(undefined), "pl");
  assertEquals(mailLanguage("it"), "it");
  assertStringIncludes(inviteSubject({ ...base, inviter: "{trip}" }), "{trip} zaprasza");
});
