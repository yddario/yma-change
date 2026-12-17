import 'package:flutter/material.dart';

import '../../models/currency.dart';

/// Carte d'une devise : sélecteur à gauche, montant à droite.
class CurrencyCard extends StatelessWidget {
  const CurrencyCard({
    super.key,
    required this.currencyCode,
    required this.amountText,
    required this.onCurrencyChanged,
    this.highlighted = false,
    this.amountKey,
  });

  final String currencyCode;
  final String amountText;
  final ValueChanged<String> onCurrencyChanged;

  /// Carte du résultat, mise en valeur.
  final bool highlighted;

  /// Clé du texte du montant, pour les tests.
  final Key? amountKey;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final currency = currencyByCode(currencyCode);
    return Card(
      elevation: 0,
      color: highlighted ? scheme.primaryContainer : scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: highlighted ? scheme.primary.withValues(alpha: 0.4) : scheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 16, 8),
        child: Row(
          children: [
            InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () => _pickCurrency(context),
              child: Semantics(
                button: true,
                label: 'Changer de devise, ${currency.name}',
                excludeSemantics: true,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(currency.symbol, style: const TextStyle(fontSize: 22)),
                      const SizedBox(width: 8),
                      Text(currency.code, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const Icon(Icons.arrow_drop_down),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Text(
                      amountText,
                      key: amountKey,
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: highlighted ? scheme.onPrimaryContainer : scheme.onSurface,
                      ),
                    ),
                  ),
                  Text(
                    currency.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Ouvre la liste des devises en bas de l'écran. Une liste plein écran évite les noms coupés
  /// sur les petits téléphones, ce qu'un menu déroulant ne garantit pas.
  Future<void> _pickCurrency(BuildContext context) async {
    final scheme = Theme.of(context).colorScheme;
    final picked = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.7),
          child: ListView(
            shrinkWrap: true,
            children: [
              for (final c in supportedCurrencies)
                ListTile(
                  leading: Text(c.symbol, style: const TextStyle(fontSize: 24)),
                  title: Text(c.code, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(c.name),
                  trailing: c.code == currencyCode ? Icon(Icons.check_rounded, color: scheme.primary) : null,
                  selected: c.code == currencyCode,
                  onTap: () => Navigator.of(sheetContext).pop(c.code),
                ),
            ],
          ),
        ),
      ),
    );
    if (picked != null && picked != currencyCode) onCurrencyChanged(picked);
  }
}
