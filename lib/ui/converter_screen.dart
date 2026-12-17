import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/app_config.dart';
import '../data/rates.dart';
import '../logic/converter.dart';
import 'widgets/ad_banner.dart';
import 'widgets/currency_card.dart';
import 'widgets/keypad.dart';

/// Écran principal : deux devises, le résultat, le clavier.
class ConverterScreen extends StatefulWidget {
  const ConverterScreen({
    super.key,
    required this.repository,
    required this.showAds,
    required this.darkMode,
    required this.onDarkModeChanged,
  });

  final RatesRepository repository;
  final bool showAds;
  final bool darkMode;
  final ValueChanged<bool> onDarkModeChanged;

  static const Key resultKey = Key('result-amount');
  static const Key inputKey = Key('input-amount');

  @override
  State<ConverterScreen> createState() => _ConverterScreenState();
}

class _ConverterScreenState extends State<ConverterScreen> {
  String _input = '0';
  String _from = 'USD';
  String _to = 'HTG';
  RatesSnapshot _snapshot = RatesSnapshot.fallback;
  bool _loading = false;

  /// Vrai si le dernier téléchargement a échoué (les taux affichés sont alors ceux du cache).
  bool _lastRefreshFailed = false;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    final cached = await widget.repository.loadCached();
    if (!mounted) return;
    setState(() => _snapshot = cached);
    await _refresh(userAsked: false);
  }

  Future<void> _refresh({required bool userAsked}) async {
    if (_loading) return;
    setState(() => _loading = true);
    try {
      final live = await widget.repository.fetchLive();
      if (!mounted) return;
      setState(() {
        _snapshot = live;
        _lastRefreshFailed = false;
      });
      if (userAsked) _showMessage('Taux mis à jour.');
    } catch (e) {
      debugPrint('Mise à jour des taux impossible : $e');
      if (!mounted) return;
      setState(() {
        _lastRefreshFailed = true;
        if (_snapshot.origin == RatesOrigin.live) _snapshot = _snapshot.withOrigin(RatesOrigin.cache);
      });
      if (userAsked) _showMessage('Mise à jour impossible. Vérifiez votre connexion internet.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  double? get _result => convert(AmountInput.value(_input), _from, _to, _snapshot.rates);

  String get _ratesDateLabel {
    final date = _snapshot.providerUpdatedAt ?? _snapshot.fetchedAt;
    return date == null ? '' : formatDateTime(date.toLocal());
  }

  void _onKey(String key) => setState(() => _input = AmountInput.press(_input, key));

  void _swap() => setState(() {
    final previous = _from;
    _from = _to;
    _to = previous;
  });

  Future<void> _copyResult() async {
    final result = _result;
    if (result == null) return;
    // Seul le montant converti est copié, sans espaces ni devise : collé dans une calculatrice
    // ou un champ de montant, il reste un seul nombre lisible.
    final text = result.toStringAsFixed(2);
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    _showMessage('Copié : $text $_to');
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text), duration: const Duration(seconds: 2)));
  }

  Future<void> _openAttribution() async {
    final opened = await launchUrl(AppConfig.ratesAttributionUrl, mode: LaunchMode.externalApplication);
    if (!opened && mounted) _showMessage('Impossible d’ouvrir le lien.');
  }

  void _showRatesInfo() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('À propos des taux'),
        content: const Text(
          'Les taux viennent d’ExchangeRate-API, qui les publie une fois par jour. '
          'C’est un taux moyen du marché international : ce n’est ni le taux de référence de la BRH, '
          'ni le taux pratiqué par les banques, les maisons de transfert ou dans la rue. '
          'Le montant réellement reçu peut donc être différent.\n\n'
          'Sans connexion, l’app utilise les derniers taux téléchargés et affiche leur date.',
        ),
        actions: [TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Compris'))],
      ),
    );
  }

  void _showAbout() {
    showAboutDialog(
      context: context,
      applicationName: AppConfig.appName,
      applicationLegalese: '© 2026 ${AppConfig.developer} · Licence MIT',
      children: const [SizedBox(height: 12), Text('Convertisseur de devises pensé pour Haïti, utilisable hors ligne.')],
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final result = _result;
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConfig.appName, style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(widget.darkMode ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
          tooltip: widget.darkMode ? 'Mode clair' : 'Mode sombre',
          onPressed: () => widget.onDarkModeChanged(!widget.darkMode),
        ),
        actions: [
          if (_loading)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 14),
              child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
            )
          else
            IconButton(
              icon: const Icon(Icons.refresh),
              tooltip: 'Mettre à jour les taux',
              onPressed: () => _refresh(userAsked: true),
            ),
          IconButton(icon: const Icon(Icons.info_outline), tooltip: 'À propos', onPressed: _showAbout),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            _RatesStatusBar(
              snapshot: _snapshot,
              dateLabel: _ratesDateLabel,
              offline: _lastRefreshFailed,
              onInfo: _showRatesInfo,
              onAttribution: _openAttribution,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Column(
                  children: [
                    CurrencyCard(
                      currencyCode: _from,
                      amountText: formatInput(_input),
                      amountKey: ConverterScreen.inputKey,
                      onCurrencyChanged: (code) => setState(() => _from = code),
                    ),
                    IconButton(
                      icon: Icon(Icons.swap_vert_circle_rounded, size: 38, color: scheme.primary),
                      tooltip: 'Inverser les devises',
                      onPressed: _swap,
                    ),
                    CurrencyCard(
                      currencyCode: _to,
                      amountText: result == null ? '—' : formatAmount(result),
                      amountKey: ConverterScreen.resultKey,
                      highlighted: true,
                      onCurrencyChanged: (code) => setState(() => _to = code),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: result == null ? null : _copyResult,
                      icon: const Icon(Icons.copy),
                      label: const Text('Copier le résultat'),
                    ),
                  ],
                ),
              ),
            ),
            Keypad(onKey: _onKey),
            if (widget.showAds) const AdBanner(),
          ],
        ),
      ),
    );
  }
}

/// Bandeau sous la barre d'outils : date et origine des taux, lien d'attribution du fournisseur.
class _RatesStatusBar extends StatelessWidget {
  const _RatesStatusBar({
    required this.snapshot,
    required this.dateLabel,
    required this.offline,
    required this.onInfo,
    required this.onAttribution,
  });

  final RatesSnapshot snapshot;
  final String dateLabel;
  final bool offline;
  final VoidCallback onInfo;
  final VoidCallback onAttribution;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isFallback = snapshot.origin == RatesOrigin.fallback;
    final String text;
    final IconData icon;
    if (isFallback) {
      text = 'Taux indicatifs intégrés à l’app. Connectez-vous pour les mettre à jour.';
      icon = Icons.warning_amber_rounded;
    } else if (offline) {
      text = 'Hors ligne · taux du $dateLabel';
      icon = Icons.cloud_off_rounded;
    } else {
      text = 'Taux du $dateLabel';
      icon = Icons.cloud_done_rounded;
    }
    final color = isFallback ? scheme.onErrorContainer : scheme.onSecondaryContainer;
    return Material(
      color: isFallback ? scheme.errorContainer : scheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 4, 0),
        child: Column(
          children: [
            Row(
              children: [
                Icon(icon, size: 16, color: color),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    text,
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color),
                  ),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  icon: Icon(Icons.help_outline, size: 18, color: color),
                  tooltip: 'À propos des taux',
                  onPressed: onInfo,
                ),
              ],
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  minimumSize: const Size(0, 28),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed: onAttribution,
                child: Text(
                  AppConfig.ratesAttributionText,
                  style: TextStyle(fontSize: 11, color: color, decoration: TextDecoration.underline),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
