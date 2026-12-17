import 'package:flutter/material.dart';

/// Présentation en trois pages, affichée au premier lancement seulement.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.onFinish});

  final VoidCallback onFinish;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _Page {
  const _Page(this.icon, this.title, this.text);
  final IconData icon;
  final String title;
  final String text;
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const List<_Page> _pages = <_Page>[
    _Page(
      Icons.currency_exchange_rounded,
      'Bienvenue',
      'Convertissez la gourde, le dollar et 8 autres devises avec un clavier rapide.',
    ),
    _Page(
      Icons.wifi_off_rounded,
      'Même sans internet',
      'Les derniers taux téléchargés restent sur votre téléphone. L’app indique toujours leur date.',
    ),
    _Page(
      Icons.copy_rounded,
      'Copiez le résultat',
      'Le montant converti se copie en un geste, prêt à coller où vous voulez.',
    ),
  ];

  final PageController _controller = PageController();
  int _current = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _isLast => _current == _pages.length - 1;

  void _next() {
    if (_isLast) {
      widget.onFinish();
    } else {
      _controller.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.ease);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.topRight,
              child: TextButton(onPressed: widget.onFinish, child: const Text('Passer')),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                onPageChanged: (i) => setState(() => _current = i),
                itemCount: _pages.length,
                itemBuilder: (context, i) => LayoutBuilder(
                  // Défilement possible quand le texte est agrandi ou l'écran petit.
                  builder: (context, constraints) => SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: (constraints.maxHeight - 32).clamp(0.0, double.infinity)),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(_pages[i].icon, size: 88, color: scheme.primary),
                          const SizedBox(height: 32),
                          Text(
                            _pages[i].title,
                            style: textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: scheme.primary,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            _pages[i].text,
                            style: textTheme.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List<Widget>.generate(
                _pages.length,
                (i) => AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  height: 8,
                  width: _current == i ? 24 : 8,
                  decoration: BoxDecoration(
                    color: _current == i ? scheme.primary : scheme.outlineVariant,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(32, 20, 32, 20),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(onPressed: _next, child: Text(_isLast ? 'Commencer' : 'Suivant')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
