import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yma_change/app.dart';
import 'package:yma_change/data/rates.dart';

/// Vérifie qu'aucun écran ne déborde sur un petit téléphone ou avec un texte agrandi.
void main() {
  const sizes = <Size>[Size(320, 568), Size(360, 640), Size(412, 915)];
  const textScales = <double>[1.0, 1.3];

  Future<void> startApp(WidgetTester tester, Size size, double scale, {required bool firstLaunch}) async {
    tester.view.physicalSize = size * 3;
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    SharedPreferences.setMockInitialValues(<String, Object>{'onboarding_done': !firstLaunch});
    final client = MockClient(
      (_) async => http.Response(
        jsonEncode(<String, Object>{
          'result': 'success',
          'time_last_update_unix': 1765843201,
          'rates': <String, num>{'USD': 1, 'HTG': 130},
        }),
        200,
      ),
    );
    await tester.pumpWidget(ChangeApp(repository: RatesRepository(client: client), showAds: false));
    await tester.pumpAndSettle();
  }

  for (final size in sizes) {
    for (final scale in textScales) {
      final label = '${size.width.toInt()}x${size.height.toInt()}, texte x$scale';

      testWidgets('présentation sans débordement ($label)', (tester) async {
        await startApp(tester, size, scale, firstLaunch: true);
        for (var page = 0; page < 3; page++) {
          await tester.tap(find.byType(FilledButton));
          await tester.pumpAndSettle();
        }
        expect(find.text('Copier le résultat'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets('écran principal sans débordement ($label)', (tester) async {
        await startApp(tester, size, scale, firstLaunch: false);

        // Montant le plus long possible : 12 chiffres.
        for (var i = 0; i < 12; i++) {
          await tester.tap(find.widgetWithText(TextButton, '9').first);
          await tester.pump();
        }
        await tester.tap(find.byTooltip('Mode sombre'));
        await tester.pumpAndSettle();

        // Changement de devise par la liste du bas.
        await tester.tap(find.text('USD').first);
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('Peso dominicain').last);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Peso dominicain').last);
        await tester.pumpAndSettle();
        expect(find.text('DOP'), findsOneWidget);

        await tester.tap(find.byTooltip('À propos des taux'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Compris'));
        await tester.pumpAndSettle();

        final platformCalls = <String>[];
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
          platformCalls.add(call.method);
          return null;
        });
        addTearDown(
          () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null),
        );
        await tester.ensureVisible(find.text('Copier le résultat'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Copier le résultat'));
        await tester.pump(const Duration(milliseconds: 300));
        expect(platformCalls, contains('Clipboard.setData'));
        expect(find.textContaining('Copié : '), findsOneWidget);

        expect(tester.takeException(), isNull);
      });
    }
  }
}
