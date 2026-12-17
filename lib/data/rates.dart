// Taux de change : lecture de la réponse de l'API, cache local, téléchargement.

import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../config/app_config.dart';
import '../models/currency.dart';

/// D'où viennent les taux affichés.
enum RatesOrigin {
  /// Taux intégrés à l'app, indicatifs : rien n'a encore été téléchargé.
  fallback,

  /// Taux téléchargés précédemment et gardés sur le téléphone.
  cache,

  /// Taux téléchargés à l'instant.
  live,
}

/// Un jeu de taux (unités pour 1 USD) avec la date de publication du fournisseur.
class RatesSnapshot {
  const RatesSnapshot({required this.rates, required this.origin, this.providerUpdatedAt, this.fetchedAt});

  final Map<String, double> rates;
  final RatesOrigin origin;

  /// Date de mise à jour annoncée par le fournisseur (time_last_update_unix).
  final DateTime? providerUpdatedAt;

  /// Moment où le téléphone a téléchargé ces taux.
  final DateTime? fetchedAt;

  static const RatesSnapshot fallback = RatesSnapshot(rates: fallbackRates, origin: RatesOrigin.fallback);

  RatesSnapshot withOrigin(RatesOrigin origin) =>
      RatesSnapshot(rates: rates, origin: origin, providerUpdatedAt: providerUpdatedAt, fetchedAt: fetchedAt);

  /// Lit la réponse de https://open.er-api.com/v6/latest/USD.
  /// Ne garde que les devises de l'app ; complète avec les taux de secours si l'une manque.
  /// Lève [FormatException] si la réponse n'est pas un succès exploitable.
  factory RatesSnapshot.fromApi(Map<String, dynamic> json, {required DateTime fetchedAt}) {
    if (json['result'] != 'success') {
      throw FormatException('Réponse du fournisseur en erreur : ${json['error-type'] ?? json['result']}');
    }
    final apiRates = json['rates'];
    if (apiRates is! Map<String, dynamic>) throw const FormatException('Champ « rates » absent');

    final rates = Map<String, double>.of(fallbackRates);
    var found = 0;
    for (final code in fallbackRates.keys) {
      final value = apiRates[code];
      if (value is num && value > 0) {
        rates[code] = value.toDouble();
        found++;
      }
    }
    if (found == 0) throw const FormatException('Aucune devise de l’app dans la réponse');

    final unix = json['time_last_update_unix'];
    return RatesSnapshot(
      rates: rates,
      origin: RatesOrigin.live,
      providerUpdatedAt: unix is int ? DateTime.fromMillisecondsSinceEpoch(unix * 1000) : null,
      fetchedAt: fetchedAt,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'rates': rates,
    'provider_updated_at': providerUpdatedAt?.millisecondsSinceEpoch,
    'fetched_at': fetchedAt?.millisecondsSinceEpoch,
  };

  /// Relit un jeu de taux enregistré ; renvoie null s'il est illisible.
  static RatesSnapshot? fromJson(Map<String, dynamic> json) {
    final raw = json['rates'];
    if (raw is! Map<String, dynamic>) return null;
    final rates = Map<String, double>.of(fallbackRates);
    for (final entry in raw.entries) {
      final value = entry.value;
      if (rates.containsKey(entry.key) && value is num && value > 0) rates[entry.key] = value.toDouble();
    }
    DateTime? date(Object? ms) => ms is int ? DateTime.fromMillisecondsSinceEpoch(ms) : null;
    return RatesSnapshot(
      rates: rates,
      origin: RatesOrigin.cache,
      providerUpdatedAt: date(json['provider_updated_at']),
      fetchedAt: date(json['fetched_at']),
    );
  }
}

/// Télécharge les taux et les garde sur le téléphone pour l'usage hors ligne.
class RatesRepository {
  RatesRepository({http.Client? client, DateTime Function()? clock})
    : _client = client ?? http.Client(),
      _clock = clock ?? DateTime.now;

  static const String _cacheKey = 'rates_snapshot';

  final http.Client _client;
  final DateTime Function() _clock;

  /// Derniers taux enregistrés, ou les taux de secours s'il n'y en a pas.
  Future<RatesSnapshot> loadCached() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_cacheKey);
    if (saved == null) return RatesSnapshot.fallback;
    try {
      final decoded = jsonDecode(saved);
      if (decoded is Map<String, dynamic>) return RatesSnapshot.fromJson(decoded) ?? RatesSnapshot.fallback;
    } on FormatException {
      // Cache abîmé : on repart des taux de secours.
    }
    return RatesSnapshot.fallback;
  }

  /// Télécharge les taux du jour et les enregistre. Lève une exception si c'est impossible
  /// (pas de réseau, délai dépassé, réponse invalide) : à l'écran d'informer l'utilisateur.
  Future<RatesSnapshot> fetchLive() async {
    final response = await _client.get(AppConfig.ratesEndpoint).timeout(AppConfig.requestTimeout);
    if (response.statusCode != 200) {
      throw http.ClientException('Le fournisseur a répondu ${response.statusCode}', AppConfig.ratesEndpoint);
    }
    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) throw const FormatException('Réponse inattendue');
    final snapshot = RatesSnapshot.fromApi(decoded, fetchedAt: _clock());

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_cacheKey, jsonEncode(snapshot.toJson()));
    return snapshot;
  }
}
