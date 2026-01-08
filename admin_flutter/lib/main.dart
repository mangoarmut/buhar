import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:provider/provider.dart';
import 'src/auth_gate.dart';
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
import 'src/serverpod_client.dart'; // Serverpod Singleton
import 'package:buhar_server_client/buhar_server_client.dart';
import 'package:serverpod_auth_shared_flutter/serverpod_auth_shared_flutter.dart';

import 'dart:ui';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load environment variables from build-time constants (--dart-define)
  const supabaseUrl = String.fromEnvironment('SUPABASE_URL', defaultValue: 'https://api.buhar.co');
  const supabaseKey = String.fromEnvironment('SUPABASE_ANON_KEY', defaultValue: 'eyJ0eXAiOiJKV1QiLCJhbGciOiJIUzI1NiJ9.eyJpc3MiOiJzdXBhYmFzZSIsImlhdCI6MTc2NzY2MjQ2MCwiZXhwIjo0OTIzMzM2MDYwLCJyb2xlIjoiYW5vbiJ9.oRV5KrO-8-UwckB1ciPj0CHlIImX05RDUwafleR-CRk');
  // Default to localhost for dev if not provided (or error out)
  // Default to localhost for dev if not provided (or error out)
  const apiBaseUrl = String.fromEnvironment('API_BASE_URL', defaultValue: 'http://localhost:8080');

  debugPrint('Initializing Supabase...');
  try {
    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: supabaseKey,
    );
    debugPrint('Supabase Initialized Successfully');
  } catch (e) {
    debugPrint('Supabase Init Failed (Expected if offline/migrated): $e');
  }
  
  // Initialize Notification Service (FCM)
  // We don't await this to block app startup, but we start it early.
  try {
     if (!Platform.isLinux) { 
        NotificationService().initialize(
          webOptions: DefaultFirebaseOptions.currentPlatform,
        );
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

  if (supabaseUrl.isEmpty || supabaseKey.isEmpty) {
    debugPrint('⚠️ Missing SUPABASE_URL. Please run with ./run_local.sh');
    throw Exception('Missing SUPABASE_URL. Run with ./run_local.sh');
  }

  debugPrint('Initializing Supabase with URL: ${supabaseUrl.length > 10 ? supabaseUrl.substring(0, 10) : supabaseUrl}...');
  
  try {
    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: supabaseKey,
    );
    debugPrint('Supabase Initialized Successfully');
  } catch (e, stack) {
    debugPrint('❌ Supabase Init Failed: $e');
    debugPrint(stack.toString());
    // Show a simple error screen if init fails
    runApp(MaterialApp(
      home: Scaffold(
        body: Center(
          child: Text('Supabase Init Failed:\n$e', textAlign: TextAlign.center, style: const TextStyle(color: Colors.red)),
        ),
      ),
    ));
    return;
  }

  debugPrint('Initializing Serverpod with URL: $apiBaseUrl');
  await AppServerpod.initialize(apiBaseUrl);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => BadgeProvider()..loadCounts()),
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()), 
        Provider<String>(create: (_) => apiBaseUrl),
        Provider<Client>.value(value: AppServerpod.client), // Serverpod Client
        Provider<SessionManager>.value(value: AppServerpod.sessionManager), // Serverpod Session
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
      /* Dark Theme disabled for Corporate V2 Design
      darkTheme: AppTheme.darkTheme.copyWith(
        textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme),
      ),
      */
      home: const AuthGate(),


      routes: {
        '/login': (context) => const LoginScreen(),
        '/dashboard': (context) => const DashboardScreen(),
      },
    );
  }
}
