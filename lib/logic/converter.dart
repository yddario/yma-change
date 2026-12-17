// Logique pure, sans Flutter : conversion, saisie au clavier, mise en forme. Testée dans test/.

/// Convertit [amount] de [from] vers [to]. Les taux sont exprimés en unités pour 1 USD.
/// Renvoie null si l'un des deux taux manque ou n'est pas utilisable.
double? convert(double amount, String from, String to, Map<String, double> rates) {
  final rateFrom = rates[from];
  final rateTo = rates[to];
  if (rateFrom == null || rateTo == null || rateFrom <= 0 || rateTo <= 0) return null;
  if (from == to) return amount;
  return amount / rateFrom * rateTo;
}

/// Saisie du montant avec le clavier de l'application.
abstract final class AmountInput {
  static const String clear = 'C';
  static const String backspace = '⌫';
  static const String decimalPoint = '.';

  /// Nombre maximal de chiffres (hors point) et de décimales.
  static const int maxDigits = 12;
  static const int maxDecimals = 2;

  /// Renvoie la nouvelle saisie après l'appui sur [key].
  static String press(String current, String key) {
    switch (key) {
      case clear:
        return '0';
      case backspace:
        return current.length > 1 ? current.substring(0, current.length - 1) : '0';
      case decimalPoint:
        return current.contains(decimalPoint) ? current : '$current$decimalPoint';
    }
    if (key.length != 1 || '0123456789'.contains(key) == false) return current;

    final dot = current.indexOf(decimalPoint);
    if (dot >= 0 && current.length - dot - 1 >= maxDecimals) return current;
    if (current.replaceAll(decimalPoint, '').length >= maxDigits) return current;
    if (current == '0') return key;
    return '$current$key';
  }

  static double value(String input) => double.tryParse(input) ?? 0;
}

/// Sépare les milliers par une espace : 1234567.8 → « 1 234 567.80 ».
String formatAmount(double value, {int decimals = 2}) {
  final fixed = value.abs().toStringAsFixed(decimals);
  final parts = fixed.split('.');
  final grouped = _groupThousands(parts[0]);
  final sign = value < 0 && double.parse(fixed) != 0 ? '-' : '';
  return parts.length > 1 ? '$sign$grouped.${parts[1]}' : '$sign$grouped';
}

/// Met en forme la saisie telle quelle (sans arrondir) : « 1234.5 » → « 1 234.5 ».
String formatInput(String input) {
  final dot = input.indexOf('.');
  final integerPart = dot >= 0 ? input.substring(0, dot) : input;
  final rest = dot >= 0 ? input.substring(dot) : '';
  return '${_groupThousands(integerPart)}$rest';
}

String _groupThousands(String digits) {
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(' ');
    buffer.write(digits[i]);
  }
  return buffer.toString();
}

/// Date et heure au format jj/mm/aaaa à hh:mm (heure locale du téléphone).
String formatDateTime(DateTime dt) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(dt.day)}/${two(dt.month)}/${dt.year} à ${two(dt.hour)}:${two(dt.minute)}';
}
