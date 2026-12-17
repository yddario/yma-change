import 'package:flutter/material.dart';

import 'config/app_config.dart';
import 'data/rates.dart';
import 'data/settings.dart';
import 'ui/converter_screen.dart';
import 'ui/onboarding_screen.dart';

/// Racine de l'application : thème, écran d'accueil au premier lancement, puis convertisseur.
class ChangeApp extends StatefulWidget {
  const ChangeApp({super.key, this.repository, this.showAds = true});

  /// Source des taux ; remplaçable dans les tests.
  final RatesRepository? repository;

  /// Désactivé dans les tests (pas de SDK publicitaire).
  final bool showAds;

  @override
  State<ChangeApp> createState() => _ChangeAppState();
}

class _ChangeAppState extends State<ChangeApp> {
  AppSettings? _settings;
  late final RatesRepository _repository = widget.repository ?? RatesRepository();

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final settings = await AppSettings.load();
    if (!mounted) return;
    setState(() => _settings = settings);
  }

  Future<void> _setDarkMode(bool value) async {
    final current = _settings;
    if (current == null) return;
    setState(() => _settings = AppSettings(darkMode: value, onboardingDone: current.onboardingDone));
    await AppSettings.saveDarkMode(value);
  }

  Future<void> _finishOnboarding() async {
    final current = _settings;
    if (current == null) return;
    setState(() => _settings = AppSettings(darkMode: current.darkMode, onboardingDone: true));
    await AppSettings.saveOnboardingDone();
  }

  static ThemeData _theme(Brightness brightness) => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1E3A8A), brightness: brightness),
  );

  @override
  Widget build(BuildContext context) {
    final settings = _settings;
    return MaterialApp(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      themeMode: (settings?.darkMode ?? false) ? ThemeMode.dark : ThemeMode.light,
      home: settings == null
          ? const Scaffold(body: Center(child: CircularProgressIndicator()))
          : settings.onboardingDone
          ? ConverterScreen(
              repository: _repository,
              showAds: widget.showAds,
              darkMode: settings.darkMode,
              onDarkModeChanged: _setDarkMode,
            )
          : OnboardingScreen(onFinish: _finishOnboarding),
    );
  }
}
