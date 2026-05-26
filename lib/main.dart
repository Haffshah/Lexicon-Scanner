import 'package:contact_scanner/firebase_options.dart';
import 'package:contact_scanner/framework/dependency_injection/inject.dart';
import 'package:contact_scanner/ui/splash/splash_screen.dart';
import 'package:contact_scanner/ui/utils/const/globals.dart';
import 'package:contact_scanner/ui/utils/theme/app_theme.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase (Required for the standard modern Vertex AI SDK)
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint('Error in Firebase Initialization: $e');
  }

  // Initialize dependency injection
  await configureDependencies();

  // Set system UI style for immersive dark theme feel
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.black,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lexicon Pro Scanner',
      debugShowCheckedModeBanner: false,
      navigatorKey: globalNavigatorKey,
      scaffoldMessengerKey: globalMessengerKey,
      theme: AppTheme.darkTheme,
      home: const SplashScreen(),
    );
  }
}
