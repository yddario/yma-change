import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yma_change/data/rates.dart';
import 'package:yma_change/models/currency.dart';

Map<String, dynamic> apiResponse({String result = 'success', Map<String, dynamic>? rates}) => <String, dynamic>{
  'result': result,
  'provider': 'https://www.exchangerate-api.com',
  'time_last_update_unix': 1765843201,
  'base_code': 'USD',
  'rates': rates ?? <String, dynamic>{'USD': 1, 'HTG': 130.9, 'EUR': 0.85, 'JPY': 155.2},
};

void main() {
  final fetchedAt = DateTime(2026, 12, 17, 8);

  group('RatesSnapshot.fromApi', () {
    test('garde les devises de l’app et la date du fournisseur', () {
      final s = RatesSnapshot.fromApi(apiResponse(), fetchedAt: fetchedAt);
      expect(s.origin, RatesOrigin.live);
      expect(s.rates['HTG'], 130.9);
      expect(s.rates['EUR'], 0.85);
      expect(s.rates.containsKey('JPY'), isFalse);
      expect(s.providerUpdatedAt, DateTime.fromMillisecondsSinceEpoch(1765843201 * 1000));
      expect(s.fetchedAt, fetchedAt);
    });

    test('complète une devise absente avec le taux de secours', () {
      final s = RatesSnapshot.fromApi(apiResponse(), fetchedAt: fetchedAt);
      expect(s.rates['CAD'], fallbackRates['CAD']);
      expect(s.rates.keys.toSet(), fallbackRates.keys.toSet());
    });

    test('ignore les valeurs invalides', () {
      final s = RatesSnapshot.fromApi(
        apiResponse(rates: <String, dynamic>{'USD': 1, 'HTG': 'abc', 'EUR': -2}),
        fetchedAt: fetchedAt,
      );
      expect(s.rates['HTG'], fallbackRates['HTG']);
      expect(s.rates['EUR'], fallbackRates['EUR']);
    });

    test('refuse une réponse en erreur', () {
      expect(() => RatesSnapshot.fromApi(apiResponse(result: 'error'), fetchedAt: fetchedAt), throwsFormatException);
    });

    test('refuse une réponse sans aucune devise utile', () {
      expect(
        () => RatesSnapshot.fromApi(apiResponse(rates: <String, dynamic>{'JPY': 150}), fetchedAt: fetchedAt),
        throwsFormatException,
      );
    });

    test('se relit à l’identique après enregistrement', () {
      final s = RatesSnapshot.fromApi(apiResponse(), fetchedAt: fetchedAt);
      final back = RatesSnapshot.fromJson(jsonDecode(jsonEncode(s.toJson())) as Map<String, dynamic>)!;
      expect(back.origin, RatesOrigin.cache);
      expect(back.rates, s.rates);
      expect(back.providerUpdatedAt, s.providerUpdatedAt);
      expect(back.fetchedAt, s.fetchedAt);
    });
  });

  group('RatesRepository', () {
    setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

    test('sans cache : taux de secours', () async {
      final cached = await RatesRepository(client: MockClient((_) async => http.Response('', 500))).loadCached();
      expect(cached.origin, RatesOrigin.fallback);
      expect(cached.rates, fallbackRates);
    });

    test('un téléchargement réussi est gardé pour le hors-ligne', () async {
      final repo = RatesRepository(
        client: MockClient((_) async => http.Response(jsonEncode(apiResponse()), 200)),
        clock: () => fetchedAt,
      );
      final live = await repo.fetchLive();
      expect(live.rates['HTG'], 130.9);

      final offline = RatesRepository(client: MockClient((_) async => throw http.ClientException('hors ligne')));
      final cached = await offline.loadCached();
      expect(cached.origin, RatesOrigin.cache);
      expect(cached.rates['HTG'], 130.9);
      expect(cached.fetchedAt, fetchedAt);
    });

    test('erreur HTTP : exception, cache intact', () async {
      final repo = RatesRepository(client: MockClient((_) async => http.Response('quota', 429)));
      await expectLater(repo.fetchLive(), throwsA(isA<http.ClientException>()));
      expect((await repo.loadCached()).origin, RatesOrigin.fallback);
    });

    test('pas de réseau : exception', () async {
      final repo = RatesRepository(client: MockClient((_) async => throw http.ClientException('hors ligne')));
      await expectLater(repo.fetchLive(), throwsA(isA<http.ClientException>()));
    });

    test('cache abîmé : taux de secours', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{'rates_snapshot': '{pas du json'});
      expect((await RatesRepository().loadCached()).origin, RatesOrigin.fallback);
    });
  });
}
