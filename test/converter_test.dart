import 'package:flutter_test/flutter_test.dart';
import 'package:yma_change/logic/converter.dart';

void main() {
  const rates = <String, double>{'USD': 1, 'HTG': 132.5, 'EUR': 0.92, 'CAD': 1.36};

  group('convert', () {
    test('USD vers HTG', () => expect(convert(100, 'USD', 'HTG', rates), closeTo(13250, 1e-9)));
    test('HTG vers USD', () => expect(convert(1325, 'HTG', 'USD', rates), closeTo(10, 1e-9)));
    test('croisé EUR vers CAD en passant par le dollar', () {
      expect(convert(92, 'EUR', 'CAD', rates), closeTo(136, 1e-9));
    });
    test('même devise : montant inchangé', () => expect(convert(42.5, 'HTG', 'HTG', rates), 42.5));
    test('zéro donne zéro', () => expect(convert(0, 'USD', 'EUR', rates), 0));
    test('devise inconnue : null', () => expect(convert(1, 'USD', 'JPY', rates), isNull));
    test('taux nul ou négatif : null', () {
      expect(convert(1, 'USD', 'HTG', const {'USD': 1, 'HTG': 0}), isNull);
      expect(convert(1, 'USD', 'HTG', const {'USD': -1, 'HTG': 130}), isNull);
    });
    test('aller-retour sans perte notable', () {
      final there = convert(1234.56, 'USD', 'HTG', rates)!;
      expect(convert(there, 'HTG', 'USD', rates), closeTo(1234.56, 1e-9));
    });
  });

  group('AmountInput.press', () {
    String type(String keys, {String start = '0'}) =>
        keys.split('').fold(start, (value, key) => AmountInput.press(value, key));

    test('remplace le zéro initial', () => expect(type('7'), '7'));
    test('saisit un nombre', () => expect(type('1250'), '1250'));
    test('zéro suivi du point', () => expect(type('.5'), '0.5'));
    test('un seul point', () => expect(type('1..2.'), '1.2'));
    test('deux décimales au plus', () => expect(type('3.14159'), '3.14'));
    test('douze chiffres au plus', () => expect(type('12345678901234'), '123456789012'));
    test('le point ne compte pas comme un chiffre', () => expect(type('12345678901.2'), '12345678901.2'));
    test('effacer le dernier caractère', () => expect(AmountInput.press('125', AmountInput.backspace), '12'));
    test('effacer le dernier chiffre revient à zéro', () => expect(AmountInput.press('5', AmountInput.backspace), '0'));
    test('tout effacer', () => expect(AmountInput.press('98.7', AmountInput.clear), '0'));
    test('touche inconnue ignorée', () => expect(AmountInput.press('12', 'x'), '12'));
    test('valeur numérique', () {
      expect(AmountInput.value('12.5'), 12.5);
      expect(AmountInput.value('0.'), 0);
    });
  });

  group('mise en forme', () {
    test('milliers séparés par une espace', () => expect(formatAmount(1234567.891), '1 234 567.89'));
    test('petits montants', () {
      expect(formatAmount(0), '0.00');
      expect(formatAmount(999.999), '1 000.00');
      expect(formatAmount(12), '12.00');
    });
    test('négatif', () => expect(formatAmount(-1500), '-1 500.00'));
    test('saisie non arrondie', () {
      expect(formatInput('1234.5'), '1 234.5');
      expect(formatInput('1000000'), '1 000 000');
      expect(formatInput('0.'), '0.');
    });
    test('date', () => expect(formatDateTime(DateTime(2026, 12, 7, 9, 5)), '07/12/2026 à 09:05'));
  });
}
