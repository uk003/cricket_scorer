import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
// import 'firebase_options.dart';
import 'package:cricket_scorer/presentation/pages/match_setup_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Try to initialize firebase, if options exist
  try {
    // await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    await Firebase.initializeApp(); // Fallback for now or manual setup
  } catch (e) {
    debugPrint("Firebase init failed (expected if config missing): $e");
  }

  runApp(const ProviderScope(child: CricketScorerApp()));
}

class CricketScorerApp extends StatelessWidget {
  const CricketScorerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cricket Scorer',
      theme: ThemeData(primarySwatch: Colors.teal, useMaterial3: true),
      home: const MatchSetupScreen(),
    );
  }
}
