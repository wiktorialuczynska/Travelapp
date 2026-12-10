import 'package:url_launcher/url_launcher.dart';

/// Adres aplikacji w przeglądarce (link w zaproszeniach). Po zakupie domeny zmienić.
const appUrl = 'https://wiktorialuczynska.github.io/podrozniczy-web/';

/// Polityka prywatności (strona statyczna z katalogu web/, wdrażana razem z wersją web).
/// Po zakupie domeny zmienić na adres w domenie.
const privacyPolicyUrl = 'https://wiktorialuczynska.github.io/podrozniczy-web/privacy.html';

/// Otwiera politykę prywatności: po polsku albo (dla pozostałych języków) po angielsku.
Future<void> openPrivacyPolicy(String language) =>
    launchUrl(Uri.parse(language == 'pl' ? privacyPolicyUrl : '$privacyPolicyUrl#en'));
