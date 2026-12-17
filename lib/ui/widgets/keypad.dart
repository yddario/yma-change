import 'package:flutter/material.dart';

import '../../logic/converter.dart';

/// Clavier numérique de l'application. Un appui long sur ⌫ remet le montant à zéro.
class Keypad extends StatelessWidget {
  const Keypad({super.key, required this.onKey});

  final ValueChanged<String> onKey;

  static const List<List<String>> _rows = <List<String>>[
    <String>['7', '8', '9'],
    <String>['4', '5', '6'],
    <String>['1', '2', '3'],
    <String>[AmountInput.decimalPoint, '0', AmountInput.backspace],
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final row in _rows)
            Row(
              children: [for (final key in row) _KeyButton(label: key, onKey: onKey)],
            ),
        ],
      ),
    );
  }
}

class _KeyButton extends StatelessWidget {
  const _KeyButton({required this.label, required this.onKey});

  final String label;
  final ValueChanged<String> onKey;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isBackspace = label == AmountInput.backspace;
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: SizedBox(
          height: 48,
          child: TextButton(
            onPressed: () => onKey(label),
            onLongPress: isBackspace ? () => onKey(AmountInput.clear) : null,
            style: TextButton.styleFrom(
              backgroundColor: isBackspace ? scheme.errorContainer : scheme.surfaceContainerHighest,
              foregroundColor: isBackspace ? scheme.onErrorContainer : scheme.onSurface,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: Semantics(
              label: isBackspace ? 'Effacer le dernier chiffre' : null,
              child: Text(label, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
            ),
          ),
        ),
      ),
    );
  }
}
