import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:musiconnect/features/auth/auth_gate.dart';
import 'package:musiconnect/firebase_options.dart';
import 'package:provider/provider.dart'; // Added
import 'package:musiconnect/providers/theme_provider.dart'; // Added
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:musiconnect/generated/app_localizations.dart';




void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await FirebaseAppCheck.instance.activate(
    webProvider: ReCaptchaV3Provider('recaptcha-v3-site-key'),
    androidProvider: AndroidProvider.debug,
  );
  runApp(
    ChangeNotifierProvider( // Added
      create: (context) => ThemeProvider(), // Added
      child: const MyApp(), // Added
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return MaterialApp(
          title: 'MusiConnect',
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFFF39C12), // Laranja dourado do verão
              primary: const Color(0xFFF39C12),     // Laranja energético
              secondary: const Color(0xFF3498DB),   // Azul do céu de verão
              surface: const Color(0xFFFFFFFF),
              onPrimary: Colors.white,
              onSecondary: Colors.white,
              onSurface: const Color(0xFF2C3E50),   // Azul escuro (contraste)
              brightness: Brightness.light,
            ),
          ),
          darkTheme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFFE67E22),     // Laranja mais suave
              primary: const Color(0xFFE67E22),       // Laranja do pôr do sol
              secondary: const Color(0xFF2980B9),     // Azul noturno
              surface: const Color(0xFF1A1A1A),       // Quase preto
              onPrimary: Colors.white,
              onSecondary: Colors.white,
              onSurface: Colors.white,
              brightness: Brightness.dark,
            ),
          ),
          themeMode: themeProvider.themeMode,
          debugShowCheckedModeBanner: false,
          localizationsDelegates: [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
],
          supportedLocales: [
    const Locale('en', 'US'),
    const Locale('es', ''),
    const Locale('pt', 'BR'),
],
          home: const AuthGate(),
        );
      },
    );
  }
}