import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _kLocaleKey = 'app_locale';

const supportedLocales = [
  Locale('en'),
  Locale('vi'),
];

const localeLabels = {
  'en': '🇬🇧  English',
  'vi': '🇻🇳  Tiếng Việt',
};

class LocaleNotifier extends Notifier<Locale> {
  @override
  Locale build() => const Locale('vi');

  Future<void> setLocale(Locale locale) async {
    state = locale;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kLocaleKey, locale.languageCode);
  }

  void applyLocale(Locale locale) {
    state = locale;
  }
}

final localeProvider = NotifierProvider<LocaleNotifier, Locale>(
  LocaleNotifier.new,
);

/// FutureProvider that loads the persisted locale once and updates localeProvider.
/// Watch this in the root widget to trigger the load.
final localeInitProvider = FutureProvider<void>((ref) async {
  final prefs = await SharedPreferences.getInstance();
  final code = prefs.getString(_kLocaleKey);
  if (code != null) {
    ref.read(localeProvider.notifier).applyLocale(Locale(code));
  }
});
