import 'package:flutter_test/flutter_test.dart';
import 'package:podrozniczy/data/auth_service.dart';

void main() {
  test('link logowania wraca pod adres strony razem ze ścieżką', () {
    expect(
      webLoginRedirect(Uri.parse('https://wiktorialuczynska.github.io/podrozniczy-web/')),
      'https://wiktorialuczynska.github.io/podrozniczy-web/',
    );
    expect(
      webLoginRedirect(Uri.parse('https://wiktorialuczynska.github.io/podrozniczy-web/index.html?x=1#/a')),
      'https://wiktorialuczynska.github.io/podrozniczy-web/',
    );
    expect(webLoginRedirect(Uri.parse('https://cerulean.netlify.app')), 'https://cerulean.netlify.app/');
    expect(webLoginRedirect(Uri.parse('http://localhost:8080/#/plan')), 'http://localhost:8080/');
  });
}
