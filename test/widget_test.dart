import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:podrozniczy/app.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  testWidgets('Dolny pasek przełącza cztery zakładki', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: HomeShell()));
    expect(find.text('Lizbona, 2 dni'), findsOneWidget);

    await tester.tap(find.text('Mapa'));
    await tester.pumpAndSettle();
    expect(find.text('Byłam w 23 krajach'), findsOneWidget);

    await tester.tap(find.text('Wydatki'));
    await tester.pumpAndSettle();
    expect(find.text('Ola jest Ci winna'), findsOneWidget);

    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    expect(find.text('Jak lubisz podróżować?'), findsOneWidget);
  });
}
