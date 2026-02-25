import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:skycast/core/localization/app_translation.dart';

class LanguageProvider extends ChangeNotifier {
  String _currentLanguage = 'English';

  LanguageProvider() {
    _loadLanguage();
  }

  String get currentLanguage => _currentLanguage;

  Future<void> _loadLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    _currentLanguage = prefs.getString('app_language') ?? 'English';
    notifyListeners();
  }

  Future<void> setLanguage(String language) async {
    if (_currentLanguage == language) return;
    _currentLanguage = language;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('app_language', language);
    notifyListeners();
  }

  String translate(String key) {
    if (AppTranslation.translations[_currentLanguage] != null &&
        AppTranslation.translations[_currentLanguage]![key] != null) {
      return AppTranslation.translations[_currentLanguage]![key]!;
    }
    // Fallback to English if translation is missing
    return AppTranslation.translations['English']?[key] ?? key;
  }
}
