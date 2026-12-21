# YMA Change

Convertisseur de devises pour Android, pensé pour Haïti : la gourde et les monnaies de la diaspora, un clavier rapide, et des taux qui restent disponibles sans internet.

*English summary below.*

## Captures d'écran

| Accueil | Conversion | Choix de la devise | Mode sombre |
|---|---|---|---|
| <img src="docs/captures/1-accueil.png" width="200" alt="Écran d'accueil"> | <img src="docs/captures/2-conversion.png" width="200" alt="Conversion de 250 dollars en gourdes"> | <img src="docs/captures/3-devises.png" width="200" alt="Liste des devises"> | <img src="docs/captures/4-mode-sombre.png" width="200" alt="Conversion d'euros en gourdes en mode sombre"> |

Les taux visibles sur ces captures sont des valeurs d'exemple, pas des taux réels.

## Ce que fait l'application

- Convertit entre 10 devises : dollar américain, gourde, euro, dollar canadien, peso dominicain, real brésilien, peso mexicain, livre sterling, franc CFA d'Afrique centrale et franc CFA d'Afrique de l'Ouest.
- Télécharge les taux du jour et les garde sur le téléphone. Hors ligne, l'app utilise les derniers taux téléchargés et affiche leur date.
- Au tout premier lancement sans connexion, elle utilise des taux indicatifs intégrés et le signale clairement à l'écran.
- Copie le montant converti en un geste, sous forme de nombre simple (par exemple `162500.00`), prêt à coller dans une calculatrice ou un champ de montant.
- Mode sombre, présentation au premier lancement.

## Limites à connaître

- Les taux sont des **taux moyens du marché international**. Ce ne sont ni le taux de référence de la BRH, ni le taux de la rue, ni le taux d'une banque ou d'une maison de transfert. L'écran « À propos des taux » de l'app le dit à l'utilisateur.
- Le fournisseur met ses taux à jour une fois par jour.
- L'application est prévue pour Android seulement.

## Source des taux

Les taux viennent de l'accès ouvert d'[ExchangeRate-API](https://www.exchangerate-api.com) (`open.er-api.com`), sans clé. Ses conditions d'utilisation demandent un lien d'attribution visible là où les taux sont affichés : l'app l'affiche sous la barre d'outils (« Rates By Exchange Rate API »).

## Architecture

```
lib/
  main.dart                 démarrage (publicité initialisée sans bloquer l'affichage)
  app.dart                  thème clair et sombre, choix entre présentation et convertisseur
  config/app_config.dart    nom, adresse de l'API, identifiants publicitaires
  models/currency.dart      liste des devises et taux de secours
  logic/converter.dart      calcul, saisie au clavier et mise en forme des montants (sans Flutter)
  data/rates.dart           téléchargement, validation et cache des taux
  data/settings.dart        préférences (mode sombre, présentation vue)
  ui/                       écrans et composants
test/                       54 tests : calculs, taux, écrans, affichage sur petits écrans
```

La logique de conversion et la gestion des taux ne dépendent pas de l'interface, ce qui permet de les tester sans téléphone.

## Lancer le projet

Il faut Flutter 3.44 ou plus récent et le SDK Android.

```
flutter pub get
flutter analyze
flutter test
flutter run
```

### Construire une version de publication

1. Crée une clé de signature et un fichier `android/key.properties` (ce fichier et la clé sont ignorés par Git) :

   ```
   storePassword=...
   keyPassword=...
   keyAlias=...
   storeFile=chemin/vers/ta-cle.jks
   ```

   Le chemin de `storeFile` part du dossier `android/app`. Sans ce fichier, la version de publication est signée avec la clé de débogage, ce qui suffit pour un essai mais pas pour le Play Store.

2. Remplace les identifiants publicitaires de test par les tiens : `bannerUnitIdRelease` dans `lib/config/app_config.dart` et l'ID d'application AdMob dans `android/app/src/main/AndroidManifest.xml`.

3. Construis le paquet :

   ```
   flutter build appbundle --release
   ```

## Publicité

L'app affiche une bannière AdMob. Par défaut elle utilise les identifiants de test publics de Google, qui n'affichent que des annonces factices. Les vraies annonces ne s'affichent qu'en version de publication, et seulement si un identifiant de production est renseigné.

## Licence

MIT, voir [LICENSE](LICENSE).

---

## English summary

YMA Change is an Android currency converter built for Haiti: Haitian gourde, US dollar and 8 other currencies, a fast keypad, and rates that keep working offline (the last downloaded rates are cached and their date is always shown). Rates are daily mid-market rates from ExchangeRate-API's open access endpoint, with the attribution its terms require. They are not the Bank of the Republic of Haiti (BRH) reference rate or a street rate.

Built with Flutter. Conversion logic and rate handling are plain Dart, separated from the UI and covered by unit tests; widget tests cover the main screens, offline fallback and small-screen layouts.

```
flutter pub get && flutter test && flutter run
```

Licensed under MIT.
