import { assert, assertEquals, assertStringIncludes } from "jsr:@std/assert@1";
import { escapeHtml, inviteHtml, inviteSubject, inviteText } from "./invite_mail.ts";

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
