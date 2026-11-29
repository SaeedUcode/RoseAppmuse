import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

/// App-wide locale configuration.
///
/// CHANGE THIS ONCE during Todo 2 to match the language the user selected in
/// the onboarding brief. Every formatter, every greeting lookup and the app's
/// `supportedLocales` read from here.
///
/// Supported locales have corresponding entries in `AppStrings` below (the
/// small built-in dictionary for time-of-day greetings, weekday labels used
/// in relative formatting, and ordinal cardinals). Unlisted locales still
/// work — they fall back to English for the dictionary while `intl` handles
/// dates/numbers/currencies correctly via its ICU data.
///
/// Examples:
///   - English (UK): `Locale('en', 'GB')`  + currency `'GBP'`
///   - English (US): `Locale('en', 'US')`  + currency `'USD'`
///   - Swedish:      `Locale('sv', 'SE')`  + currency `'SEK'`
///   - Spanish:      `Locale('es', 'ES')`  + currency `'EUR'`
///   - German:       `Locale('de', 'DE')`  + currency `'EUR'`
///   - French:       `Locale('fr', 'FR')`  + currency `'EUR'`
///   - Portuguese:   `Locale('pt', 'BR')`  + currency `'BRL'`
///   - Dutch:        `Locale('nl', 'NL')`  + currency `'EUR'`
///   - Italian:      `Locale('it', 'IT')`  + currency `'EUR'`
///   - Norwegian:    `Locale('nb', 'NO')`  + currency `'NOK'`
///   - Danish:       `Locale('da', 'DK')`  + currency `'DKK'`
///   - Finnish:      `Locale('fi', 'FI')`  + currency `'EUR'`
///   - Polish:       `Locale('pl', 'PL')`  + currency `'PLN'`
const Locale appLocale = Locale('en', 'US');

/// Every language this app ships, primary first.
///
/// Single-language apps leave this as `[appLocale]`. When the user selected
/// more than one language during onboarding, the platform writes the full
/// list here and the app follows the DEVICE language: `MaterialApp` picks the
/// best match from this list and falls back to the first entry.
const List<Locale> appSupportedLocales = <Locale>[appLocale];

/// The language actually being rendered right now.
///
/// Identical to `appLocale` for a single-language app. For a multi-language
/// app it is the shipped locale that matches the device, which is what
/// formatters, error copy and the greeting dictionary must follow — otherwise
/// an English-phone user of a Swedish+English app reads English UI with
/// Swedish dates.
Locale get activeLocale {
  if (appSupportedLocales.length < 2) return appLocale;
  final device = ui.PlatformDispatcher.instance.locale;
  for (final locale in appSupportedLocales) {
    if (locale.languageCode == device.languageCode) return locale;
  }
  return appLocale;
}

/// ISO 4217 currency code used by `formatCurrency`. Pick one that matches
/// the country/region the app is primarily for. Deliberately NOT per-language:
/// the price of a thing does not change with the reader's phone settings.
const String appCurrencyCode = 'USD';

/// User-facing app name. Read by `MaterialApp.title` and by the splash
/// screen — change it here once and both update. Should be the brand name,
/// in the app's chosen locale if that matters (e.g. "Träna" vs "Train").
const String appTitle = 'My App';

/// Lightweight bundled strings that the AI should not inline. Everything
/// else (button text, empty-state copy, toast messages) is written directly
/// by the AI in `appLocale`'s language — don't funnel it through here.
///
/// When a user-visible string is strictly time-of-day-dependent (the
/// greeting header) or date-math-dependent (relative labels), it lives in
/// this dictionary because picking a random English fallback would look
/// broken to a non-English user.
abstract class AppStrings {
  static const Map<String, Map<String, String>> _dict = {
    'en': {
      'greeting.morning': 'Good morning',
      'greeting.afternoon': 'Good afternoon',
      'greeting.evening': 'Good evening',
      'greeting.night': 'Good night',
    },
    'sv': {
      'greeting.morning': 'God morgon',
      'greeting.afternoon': 'God eftermiddag',
      'greeting.evening': 'God kväll',
      'greeting.night': 'God natt',
    },
    'es': {
      'greeting.morning': 'Buenos días',
      'greeting.afternoon': 'Buenas tardes',
      'greeting.evening': 'Buenas noches',
      'greeting.night': 'Buenas noches',
    },
    'de': {
      'greeting.morning': 'Guten Morgen',
      'greeting.afternoon': 'Guten Tag',
      'greeting.evening': 'Guten Abend',
      'greeting.night': 'Gute Nacht',
    },
    'fr': {
      'greeting.morning': 'Bonjour',
      'greeting.afternoon': 'Bon après-midi',
      'greeting.evening': 'Bonsoir',
      'greeting.night': 'Bonne nuit',
    },
    'pt': {
      'greeting.morning': 'Bom dia',
      'greeting.afternoon': 'Boa tarde',
      'greeting.evening': 'Boa noite',
      'greeting.night': 'Boa noite',
    },
    'nl': {
      'greeting.morning': 'Goedemorgen',
      'greeting.afternoon': 'Goedemiddag',
      'greeting.evening': 'Goedenavond',
      'greeting.night': 'Goedenacht',
    },
    'it': {
      'greeting.morning': 'Buongiorno',
      'greeting.afternoon': 'Buon pomeriggio',
      'greeting.evening': 'Buonasera',
      'greeting.night': 'Buonanotte',
    },
    'nb': {
      'greeting.morning': 'God morgen',
      'greeting.afternoon': 'God ettermiddag',
      'greeting.evening': 'God kveld',
      'greeting.night': 'God natt',
    },
    'da': {
      'greeting.morning': 'Godmorgen',
      'greeting.afternoon': 'God eftermiddag',
      'greeting.evening': 'Godaften',
      'greeting.night': 'Godnat',
    },
    'fi': {
      'greeting.morning': 'Hyvää huomenta',
      'greeting.afternoon': 'Hyvää iltapäivää',
      'greeting.evening': 'Hyvää iltaa',
      'greeting.night': 'Hyvää yötä',
    },
    'pl': {
      'greeting.morning': 'Dzień dobry',
      'greeting.afternoon': 'Dzień dobry',
      'greeting.evening': 'Dobry wieczór',
      'greeting.night': 'Dobranoc',
    },
  };

  /// Lookup with graceful English fallback. `key` must exist in the `'en'`
  /// column so the fallback always returns something sensible.
  static String t(String key) {
    final lang = _dict[activeLocale.languageCode] ?? _dict['en']!;
    return lang[key] ?? _dict['en']![key] ?? key;
  }
}
