import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleProvider with ChangeNotifier {
  Locale _locale = const Locale('en');
  bool _usePersianCalendar = false;

  Locale get locale => _locale;
  bool get usePersianCalendar => _usePersianCalendar;
  bool get isRTL => _locale.languageCode == 'fa';

  LocaleProvider() {
    _loadLocale();
  }

  Future<void> _loadLocale() async {
    final prefs = await SharedPreferences.getInstance();
    final languageCode = prefs.getString('language_code') ?? 'en';
    _locale = Locale(languageCode);
    _usePersianCalendar = languageCode == 'fa';
    notifyListeners();
  }

  Future<void> setLocale(Locale locale) async {
    if (_locale == locale) return;

    _locale = locale;
    _usePersianCalendar = locale.languageCode == 'fa';

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language_code', locale.languageCode);

    notifyListeners();
  }

  Future<void> toggleLanguage() async {
    final newLocale = _locale.languageCode == 'en'
        ? const Locale('fa')
        : const Locale('en');
    await setLocale(newLocale);
  }
}
