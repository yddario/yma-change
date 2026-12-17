import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Les annonces se préparent en arrière-plan : elles ne doivent ni retarder ni bloquer le démarrage.
  unawaited(
    MobileAds.instance.initialize().then<void>(
      (_) {},
      onError: (Object e) => debugPrint('Initialisation AdMob impossible : $e'),
    ),
  );
  runApp(const ChangeApp());
}
