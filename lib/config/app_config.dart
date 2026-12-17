// Réglages de l'application : nom, source des taux, publicité.
// C'est le seul fichier à modifier avant une publication sur le Play Store.

import 'package:flutter/foundation.dart';

abstract final class AppConfig {
  static const String appName = 'YMA Change';
  static const String developer = 'YDDARIO';

  // ---------------- Taux de change ----------------

  /// Accès ouvert d'ExchangeRate-API : sans clé, mis à jour une fois par jour.
  static final Uri ratesEndpoint = Uri.parse('https://open.er-api.com/v6/latest/USD');

  /// Les conditions d'utilisation de l'accès ouvert exigent ce lien, visible là où les taux sont affichés.
  static const String ratesAttributionText = 'Rates By Exchange Rate API';
  static final Uri ratesAttributionUrl = Uri.parse('https://www.exchangerate-api.com');

  static const Duration requestTimeout = Duration(seconds: 10);

  // ---------------- Publicité (AdMob) ----------------
  // Identifiants de TEST officiels de Google : ils affichent des annonces factices, sans revenu.
  // Renseigne ton propre bloc d'annonces juste avant la publication, jamais pendant tes essais :
  // cliquer sur tes vraies annonces peut faire suspendre ton compte AdMob.
  // L'ID d'application se trouve aussi dans android/app/src/main/AndroidManifest.xml.

  /// Bloc d'annonces bannière de production (format ca-app-pub-XXXX/YYYY). Vide = annonces de test.
  static const String bannerUnitIdRelease = '';

  static const String _bannerUnitIdTest = 'ca-app-pub-3940256099942544/6300978111';

  /// Les vraies annonces ne s'affichent qu'en compilation release ET si l'ID est renseigné.
  static String get bannerUnitId =>
      (kReleaseMode && bannerUnitIdRelease.isNotEmpty) ? bannerUnitIdRelease : _bannerUnitIdTest;
}
