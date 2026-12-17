// Préférences de l'utilisateur gardées sur le téléphone.

import 'package:shared_preferences/shared_preferences.dart';

class AppSettings {
  const AppSettings({required this.darkMode, required this.onboardingDone});

  final bool darkMode;
  final bool onboardingDone;

  static const String _darkModeKey = 'dark_mode';
  static const String _onboardingDoneKey = 'onboarding_done';

  static Future<AppSettings> load() async {
    final prefs = await SharedPreferences.getInstance();
    return AppSettings(
      darkMode: prefs.getBool(_darkModeKey) ?? false,
      onboardingDone: prefs.getBool(_onboardingDoneKey) ?? false,
    );
  }

  static Future<void> saveDarkMode(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_darkModeKey, value);
  }

  static Future<void> saveOnboardingDone() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_onboardingDoneKey, true);
  }
}
