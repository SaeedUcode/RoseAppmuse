import 'package:intl/intl.dart';
import 'package:timeago/timeago.dart' as timeago;

import '../theme/app_locale.dart';

/// Locale-aware formatters. All respect `appLocale` / `appCurrencyCode` from
/// `lib/theme/app_locale.dart`. Never use `DateTime.toString()`, raw
/// `.toStringAsFixed`, or string concatenation for currency in UI — go
/// through these instead.
///
/// Internal note: `intl` carries its own ICU data so the formatters work
/// for any ISO locale, even ones not in `AppStrings`'s hand-built greeting
/// table. For unknown locales `intl` falls back to the language's default
/// regional formatting (en-US if totally unknown), which is still better
/// than raw `toString()`.
String _localeTag() => activeLocale.toString();

/// Short-form date ("Apr 23, 2026" / "23 apr 2026" / "23.04.2026"), auto
/// formatted per locale.
String formatDate(DateTime d) {
  return DateFormat.yMMMd(_localeTag()).format(d);
}

/// Date + 24h time ("Apr 23, 2026, 14:32" etc.).
String formatDateTime(DateTime d) {
  return DateFormat.yMMMd(_localeTag()).add_Hm().format(d);
}

/// Short time only ("14:32" / "2:32 PM" depending on locale conventions).
String formatTime(DateTime d) {
  return DateFormat.jm(_localeTag()).format(d);
}

/// Relative time ("2 minutes ago", "för 2 minuter sedan", "hace 2 minutos").
/// Powered by `timeago` — call `registerTimeagoLocales()` once at startup.
String formatRelative(DateTime d) {
  return timeago.format(d, locale: activeLocale.languageCode);
}

/// Currency with locale-correct grouping, decimal sep, and symbol
/// placement. Uses `appCurrencyCode` by default; pass `currencyCode:` to
/// override per call (e.g. showing a foreign price alongside local one).
String formatCurrency(num amount, {String? currencyCode, int? decimals}) {
  return NumberFormat.currency(
    locale: _localeTag(),
    name: currencyCode ?? appCurrencyCode,
    decimalDigits: decimals,
  ).format(amount);
}

/// Plain number with locale-correct grouping ("1,234" en / "1 234" sv).
String formatNumber(num n, {int decimals = 0}) {
  return NumberFormat.decimalPatternDigits(
    locale: _localeTag(),
    decimalDigits: decimals,
  ).format(n);
}

/// Percent with locale-correct sign position ("12%" / "12 %" depending on
/// locale conventions).
String formatPercent(num fraction, {int decimals = 0}) {
  return NumberFormat.percentPattern(_localeTag()).format(fraction);
}

/// File size in human units ("1.4 MB"). Not locale-specific — units are
/// the same worldwide. Decimal sep is localised via [formatNumber].
String formatFileSize(int bytes) {
  const units = ['B', 'KB', 'MB', 'GB', 'TB'];
  var value = bytes.toDouble();
  var i = 0;
  while (value >= 1024 && i < units.length - 1) {
    value /= 1024;
    i++;
  }
  return '${formatNumber(value, decimals: value < 10 ? 1 : 0)} ${units[i]}';
}

/// Time-of-day greeting key ('morning'/'afternoon'/'evening'/'night') so
/// widgets can look up the localised greeting via `AppStrings.t`.
String greetingKey([DateTime? now]) {
  final h = (now ?? DateTime.now()).hour;
  if (h >= 5 && h < 12) return 'greeting.morning';
  if (h >= 12 && h < 17) return 'greeting.afternoon';
  if (h >= 17 && h < 22) return 'greeting.evening';
  return 'greeting.night';
}

/// Full greeting in app locale — e.g. "Good morning" / "God morgon".
String timeAwareGreeting([DateTime? now]) {
  return AppStrings.t(greetingKey(now));
}

/// Call once in `main()` BEFORE `runApp`. Without this, `timeago` falls back
/// to English for non-English locales.
void registerTimeagoLocales() {
  timeago.setLocaleMessages('sv', timeago.SvMessages());
  timeago.setLocaleMessages('es', timeago.EsMessages());
  timeago.setLocaleMessages('de', timeago.DeMessages());
  timeago.setLocaleMessages('fr', timeago.FrMessages());
  // Register under both 'pt' and 'pt_BR' so both `Locale('pt','BR')` and
  // any caller passing the full tag resolve to Brazilian Portuguese.
  timeago.setLocaleMessages('pt', timeago.PtBrMessages());
  timeago.setLocaleMessages('pt_BR', timeago.PtBrMessages());
  timeago.setLocaleMessages('nl', timeago.NlMessages());
  timeago.setLocaleMessages('it', timeago.ItMessages());
  // Norwegian: timeago uses 'nb_NO', Flutter commonly uses 'nb'. Register both.
  timeago.setLocaleMessages('nb', timeago.NbNoMessages());
  timeago.setLocaleMessages('nb_NO', timeago.NbNoMessages());
  timeago.setLocaleMessages('da', timeago.DaMessages());
  timeago.setLocaleMessages('fi', timeago.FiMessages());
  timeago.setLocaleMessages('pl', timeago.PlMessages());
  // 'en' is the library default — no registration needed.
}
