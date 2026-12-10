import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:podrozniczy/l10n/app_localizations.dart';

/// MaterialApp z tłumaczeniami, jak w aplikacji (domyślnie po polsku).
MaterialApp testApp({required Widget home, Locale locale = const Locale('pl')}) => MaterialApp(
  locale: locale,
  supportedLocales: L.supportedLocales,
  localizationsDelegates: const [
    L.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  home: home,
);
