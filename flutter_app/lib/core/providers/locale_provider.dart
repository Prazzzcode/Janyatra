import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const supportedLocales = [Locale('ne'), Locale('en')];

/// App language, persisted across restarts. `MaterialApp` watches this, so a
/// change here re-renders every screen in the new locale.
class LocaleNotifier extends StateNotifier<Locale> {
  static const _prefsKey = 'app_language';

  LocaleNotifier() : super(const Locale('ne')) {
    _restore();
  }

  Future<void> _restore() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString(_prefsKey);
    if (code != null) state = Locale(code);
  }

  Future<void> set(Locale locale) async {
    if (locale == state) return;
    state = locale;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKey, locale.languageCode);
  }

  Future<void> toggle() =>
      set(state.languageCode == 'ne' ? const Locale('en') : const Locale('ne'));
}

final localeProvider =
    StateNotifierProvider<LocaleNotifier, Locale>((ref) => LocaleNotifier());
