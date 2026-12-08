import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'screens/rami_home_screen.dart';
import 'service/rami_online_service.dart';
import 'utils/rami_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  try {
    await Firebase.initializeApp();
    RamiOnlineService.firebaseReady = true;
  } catch (e) {
    // Firebase non configuré : le mode IA fonctionne, le mode en ligne est désactivé.
    debugPrint('Firebase non initialisé: $e');
  }
  runApp(const ProviderScope(child: RamiApp()));
}

class RamiApp extends StatelessWidget {
  const RamiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rami',
      debugShowCheckedModeBanner: false,
      theme: ramiTheme(),
      home: const RamiHomeScreen(),
    );
  }
}
