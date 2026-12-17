import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yma_change/app.dart';
import 'package:yma_change/data/rates.dart';
import 'package:yma_change/ui/converter_screen.dart';

RatesRepository repoWith(http.Client client) => RatesRepository(client: client);

final online = MockClient(
  (_) async => http.Response(
    jsonEncode(<String, dynamic>{
      'result': 'success',
      'time_last_update_unix': 1765843201,
      'rates': <String, dynamic>{'USD': 1, 'HTG': 130, 'EUR': 0.8},
    }),
    200,
  ),
);

final offline = MockClient((_) async => throw http.ClientException('hors ligne'));

String textOf(WidgetTester tester, Key key) => tester.widget<Text>(find.byKey(key)).data!;

Future<void> typeKeys(WidgetTester tester, String keys) async {
  for (final key in keys.split('')) {
    await tester.tap(find.widgetWithText(TextButton, key));
    await tester.pump();
  }
}

void main() {
  testWidgets('premier lancement : l’écran d’accueil mène au convertisseur', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await tester.pumpWidget(ChangeApp(repository: repoWith(online), showAds: false));
    await tester.pumpAndSettle();

    expect(find.text('Bienvenue'), findsOneWidget);
    await tester.tap(find.text('Passer'));
    await tester.pumpAndSettle();

    expect(find.byKey(ConverterScreen.resultKey), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('onboarding_done'), isTrue);
  });

  testWidgets('convertit avec les taux téléchargés et affiche leur date', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{'onboarding_done': true});
    await tester.pumpWidget(ChangeApp(repository: repoWith(online), showAds: false));
    await tester.pumpAndSettle();

    await typeKeys(tester, '1250');
    expect(textOf(tester, ConverterScreen.inputKey), '1 250');
    expect(textOf(tester, ConverterScreen.resultKey), '162 500.00');
    expect(find.textContaining('Taux du '), findsOneWidget);
    expect(find.text('Rates By Exchange Rate API'), findsOneWidget);

    await tester.tap(find.byTooltip('Inverser les devises'));
    await tester.pump();
    expect(textOf(tester, ConverterScreen.resultKey), '9.62');
  });

  testWidgets('copier ne copie que le montant converti', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{'onboarding_done': true});
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        copied = (call.arguments as Map<Object?, Object?>)['text'] as String?;
      }
      return null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
    await tester.pumpWidget(ChangeApp(repository: repoWith(online), showAds: false));
    await tester.pumpAndSettle();

    await typeKeys(tester, '1250');
    await tester.ensureVisible(find.text('Copier le résultat'));
    await tester.tap(find.text('Copier le résultat'));
    await tester.pump(const Duration(milliseconds: 300));

    // Un seul nombre, sans le montant saisi, sans espaces ni devise.
    expect(copied, '162500.00');
    expect(find.text('Copié : 162500.00 HTG'), findsOneWidget);
  });

  testWidgets('hors ligne au premier lancement : taux indicatifs signalés', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{'onboarding_done': true});
    await tester.pumpWidget(ChangeApp(repository: repoWith(offline), showAds: false));
    await tester.pumpAndSettle();

    expect(find.textContaining('Taux indicatifs'), findsOneWidget);
    await typeKeys(tester, '2');
    expect(textOf(tester, ConverterScreen.resultKey), '265.00');
  });

  testWidgets('mise à jour manuelle sans réseau : message clair', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{'onboarding_done': true});
    await tester.pumpWidget(ChangeApp(repository: repoWith(offline), showAds: false));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Mettre à jour les taux'));
    await tester.pump();
    await tester.pump();
    expect(find.textContaining('Mise à jour impossible'), findsOneWidget);
  });

  testWidgets('le mode sombre est gratuit et retenu', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{'onboarding_done': true});
    await tester.pumpWidget(ChangeApp(repository: repoWith(online), showAds: false));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Mode sombre'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Mode clair'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('dark_mode'), isTrue);
  });
}
