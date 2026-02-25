import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum TempUnit { celsius, fahrenheit }

enum WindUnit { kmh, ms, mph }

enum PressureUnit { hPa, inHg, mmHg }

class SettingsProvider extends ChangeNotifier {
  static const String _keyNotifications = 'notifications_enabled';
  static const String _keyTempUnit = 'temp_unit';
  static const String _keyWindUnit = 'wind_unit';
  static const String _keyPressureUnit = 'pressure_unit';
  static const String _keyThemeMode = 'theme_mode';

  bool _notificationsEnabled = true;
  TempUnit _tempUnit = TempUnit.celsius;
  WindUnit _windUnit = WindUnit.kmh;
  PressureUnit _pressureUnit = PressureUnit.hPa;
  ThemeMode _themeMode = ThemeMode.system;
  Timer? _systemThemeTimer;

  bool get notificationsEnabled => _notificationsEnabled;
  TempUnit get tempUnit => _tempUnit;
  WindUnit get windUnit => _windUnit;
  PressureUnit get pressureUnit => _pressureUnit;
  ThemeMode get themeMode => _themeMode;
  ThemeMode get effectiveThemeMode {
    if (_themeMode != ThemeMode.system) return _themeMode;
    final hour = DateTime.now().hour;
    final isDay = hour >= 6 && hour < 18;
    return isDay ? ThemeMode.light : ThemeMode.dark;
  }

  SettingsProvider() {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    _notificationsEnabled = prefs.getBool(_keyNotifications) ?? true;
    _tempUnit = TempUnit.values[prefs.getInt(_keyTempUnit) ?? 0];
    _windUnit = WindUnit.values[prefs.getInt(_keyWindUnit) ?? 0];
    _pressureUnit = PressureUnit.values[prefs.getInt(_keyPressureUnit) ?? 0];
    _themeMode = ThemeMode.values[prefs.getInt(_keyThemeMode) ?? 0];
    _startSystemThemeTimer();
    notifyListeners();
  }

  Future<void> setNotificationsEnabled(bool value) async {
    _notificationsEnabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyNotifications, value);
    notifyListeners();
  }

  Future<void> setTempUnit(TempUnit unit) async {
    _tempUnit = unit;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyTempUnit, unit.index);
    notifyListeners();
  }

  Future<void> setWindUnit(WindUnit unit) async {
    _windUnit = unit;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyWindUnit, unit.index);
    notifyListeners();
  }

  Future<void> setPressureUnit(PressureUnit unit) async {
    _pressureUnit = unit;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyPressureUnit, unit.index);
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyThemeMode, mode.index);
    _startSystemThemeTimer();
    notifyListeners();
  }

  void _startSystemThemeTimer() {
    _systemThemeTimer?.cancel();
    if (_themeMode != ThemeMode.system) return;
    _systemThemeTimer = Timer.periodic(
      const Duration(minutes: 5),
      (_) => notifyListeners(),
    );
  }

  @override
  void dispose() {
    _systemThemeTimer?.cancel();
    super.dispose();
  }
}
