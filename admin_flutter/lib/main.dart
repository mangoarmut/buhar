import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'src/auth_gate.dart';
import 'src/screens/dashboard_screen.dart';
import 'src/screens/login_screen.dart';
import 'src/theme/theme_provider.dart';
import 'src/providers/badge_provider.dart';
import 'src/providers/user_provider.dart';
import 'src/providers/notification_provider.dart';
import 'dart:io';
import 'src/services/notification_service.dart';
import 'firebase_options.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'src/services/store_service.dart';
import 'dart:ui';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Supabase
  // Load Env
  try {
    await dotenv.load(fileName: ".env");
  } catch (e) {
    debugPrint('Error loading .env file: $e');
  }

  // Initialize Supabase
  final supabaseUrl = dotenv.env['SUPABASE_URL'] ?? 'https://placeholder.supabase.co';
  final supabaseAnonKey = dotenv.env['SUPABASE_ANON_KEY'] ?? '';

  if (supabaseUrl.contains('placeholder') || supabaseAnonKey.isEmpty) {
    debugPrint('⚠️ Warning: Supabase credentials missing in .env');
  }

  await Supabase.initialize(
    url: supabaseUrl,
    anonKey: supabaseAnonKey,
  );
  
  // Initialize Notification Service (FCM)
  try {
     if (!Platform.isLinux) {         await Firebase.initializeApp(
           options: DefaultFirebaseOptions.currentPlatform,
         );
         await NotificationService().initialize();
     } else {
        debugPrint('Skipping Firebase Init of NotificationService on Linux');
     }
  } catch (e) {
    debugPrint('Firebase Init Skipped/Failed: $e');
  }
  
  // Catch Flutter framework errors
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    debugPrint('Flutter Error: ${details.exception}');
  };

  // Catch asynchronous errors
  PlatformDispatcher.instance.onError = (error, stack) {
    debugPrint('Async Error: $error');
    debugPrint(stack.toString());
    return true;
  };

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => BadgeProvider()..loadCounts()),
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()), 
        ChangeNotifierProvider(create: (_) => StoreService()..initialize()), 
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    
    return MaterialApp(
      title: 'Buhar Admin',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.light,
      theme: themeProvider.lightTheme,
      home: const AuthGate(),
      routes: {
        '/login': (context) => const LoginScreen(),
        '/dashboard': (context) => const DashboardScreen(),
      },
    );
  }
}
