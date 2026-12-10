import 'package:url_launcher/url_launcher.dart';

/// Adres aplikacji w przeglądarce (link w zaproszeniach). Po zakupie domeny zmienić.
const appUrl = 'https://wiktorialuczynska.github.io/podrozniczy-web/';

/// Polityka prywatności (strona statyczna z katalogu web/, wdrażana razem z wersją web).
/// Po zakupie domeny zmienić na adres w domenie.
const privacyPolicyUrl = 'https://wiktorialuczynska.github.io/podrozniczy-web/privacy.html';

/// Języki, w których jest polityka prywatności (sekcje w web/privacy.html).
const privacyPolicyLanguages = {'pl', 'en', 'de', 'es', 'fr', 'it', 'uk'};

/// Adres polityki w danym języku; nieznany język dostaje wersję angielską.
String privacyPolicyUrlFor(String language) {
  final lang = privacyPolicyLanguages.contains(language) ? language : 'en';
  return '$privacyPolicyUrl#$lang';
}

/// Otwiera politykę prywatności w języku aplikacji.
Future<void> openPrivacyPolicy(String language) => launchUrl(Uri.parse(privacyPolicyUrlFor(language)));

/// Kafelki mapy miasta (ekran „Gdzie jesteśmy”). Serwery OpenStreetMap wystarczą do testów,
/// ale ich zasady nie pozwalają na duży ruch z aplikacji komercyjnej: przed betą zmienić na dostawcę
/// z darmowym limitem (np. MapTiler albo Stadia Maps) i podać tu jego adres z kluczem.
const mapTilesUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';

/// Podpis wymagany przez licencję danych mapy.
const mapAttribution = '© OpenStreetMap';
const mapAttributionUrl = 'https://www.openstreetmap.org/copyright';
