import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/habit.dart';

class StorageService {
  static const String _habitsKey = 'habits_data';
  static const String _themeKey = 'is_dark_theme';
  static const String _onboardingKey = 'has_seen_onboarding';
  static const String _dummyKey = 'has_injected_dummy';
  static const String _journalKey = 'journal_data';
  static const String _pinKey = 'app_pin_code';

  Future<void> savePin(String pin) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_pinKey, pin);
  }

  Future<String?> getPin() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_pinKey);
  }

  Future<void> removePin() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_pinKey);
  }

  Future<void> saveHabits(List<Habit> habits) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> encodedList = habits.map((h) => h.toJson()).toList();
    await prefs.setStringList(_habitsKey, encodedList);
  }

  Future<List<Habit>> loadHabits() async {
    final prefs = await SharedPreferences.getInstance();
    List<String>? encodedList = prefs.getStringList(_habitsKey);
    if (encodedList == null) return [];
    return encodedList.map((str) => Habit.fromJson(str)).toList();
  }

  Future<void> saveTheme(bool isDark) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_themeKey, isDark);
  }

  Future<bool> loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_themeKey) ?? false;
  }

  Future<void> completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_onboardingKey, true);
  }

  Future<bool> hasCompletedOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_onboardingKey) ?? false;
  }

  Future<bool> hasInjectedDummyData() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_dummyKey) ?? false;
  }

  Future<void> setInjectedDummyData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_dummyKey, true);
  }

  // Journal Storage
  Future<void> saveJournal(Map<String, String> entries) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_journalKey, json.encode(entries));
  }

  Future<Map<String, String>> loadJournal() async {
    final prefs = await SharedPreferences.getInstance();
    final str = prefs.getString(_journalKey);
    if (str == null) return {};
    return Map<String, String>.from(json.decode(str));
  }
}
