// Devises proposées dans l'application.

class Currency {
  const Currency(this.code, this.name, this.symbol);

  /// Code ISO 4217 (USD, HTG…).
  final String code;

  /// Nom affiché en français.
  final String name;

  /// Drapeau du pays, ou globe pour une monnaie partagée par plusieurs pays.
  final String symbol;
}

/// Ordre d'affichage : la gourde et les monnaies de la diaspora haïtienne d'abord.
const List<Currency> supportedCurrencies = <Currency>[
  Currency('USD', 'Dollar américain', '🇺🇸'),
  Currency('HTG', 'Gourde haïtienne', '🇭🇹'),
  Currency('EUR', 'Euro', '🇪🇺'),
  Currency('CAD', 'Dollar canadien', '🇨🇦'),
  Currency('DOP', 'Peso dominicain', '🇩🇴'),
  Currency('BRL', 'Real brésilien', '🇧🇷'),
  Currency('MXN', 'Peso mexicain', '🇲🇽'),
  Currency('GBP', 'Livre sterling', '🇬🇧'),
  Currency('XAF', 'Franc CFA (Afrique centrale)', '🌍'),
  Currency('XOF', 'Franc CFA (Afrique de l’Ouest)', '🌍'),
];

Currency currencyByCode(String code) =>
    supportedCurrencies.firstWhere((c) => c.code == code, orElse: () => supportedCurrencies.first);

/// Taux de secours (unités pour 1 USD), utilisés seulement tant qu'aucun taux n'a été téléchargé.
/// Ils sont indicatifs et l'application le signale à l'écran.
const Map<String, double> fallbackRates = <String, double>{
  'USD': 1.0,
  'HTG': 132.50,
  'EUR': 0.92,
  'CAD': 1.36,
  'DOP': 58.50,
  'BRL': 5.15,
  'MXN': 16.70,
  'GBP': 0.79,
  'XAF': 603.50,
  'XOF': 603.50,
};
