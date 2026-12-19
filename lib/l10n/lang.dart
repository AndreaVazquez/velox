/// Content language.
///
/// Interface strings live in the ARB files (`app_es.arb`, `app_en.arb`) and are
/// read through `AppLocalizations`. Lesson content and the worked solutions
/// generated at runtime are written in both languages side by side, so they
/// are resolved here with [tr] and [T].
library;

import 'dart:ui' show Locale;

enum Lang { es, en }

/// The first supported language in the device's preference list. Catalan,
/// Galician and Basque speakers get Spanish; any other language, English.
Lang langForLocales(List<Locale> locales) {
  for (final l in locales) {
    switch (l.languageCode) {
      case 'es' || 'ca' || 'gl' || 'eu':
        return Lang.es;
      case 'en':
        return Lang.en;
    }
  }
  return Lang.en;
}

/// Set by the app whenever the resolved locale changes.
Lang currentLang = Lang.es;

bool get isEnglish => currentLang == Lang.en;

/// Picks the Spanish or the English version for the current language.
String tr(String es, String en) => currentLang == Lang.en ? en : es;

/// Bilingual text resolved when read, so a change of language applies at once.
class T {
  const T(this.es, [String? en]) : en = en ?? es;

  final String es;
  final String en;

  String get v => currentLang == Lang.en ? en : es;

  @override
  String toString() => v;
}
