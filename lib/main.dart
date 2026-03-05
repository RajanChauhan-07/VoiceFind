import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'theme/app_theme.dart';
import 'screens/splash_screen.dart';
import 'services/auth_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock to portrait, set system UI
  VoiceFindTheme.setSystemUI();

  // Initialize Firebase
  await Firebase.initializeApp();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthService()),
      ],
      child: const VoiceFindApp(),
    ),
  );
}

class VoiceFindApp extends StatelessWidget {
  const VoiceFindApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VoiceFind',
      debugShowCheckedModeBanner: false,
      theme: VoiceFindTheme.dark,
      home: const SplashScreen(),
    );
  }
}