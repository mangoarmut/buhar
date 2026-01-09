import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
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
import 'dart:ui';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Supabase
  await Supabase.initialize(
    url: 'https://api.buhar.co',
    anonKey: 'eyJ0eXAiOiJKV1QiLCJhbGciOiJIUzI1NiJ9.eyJpc3MiOiJzdXBhYmFzZSIsImlhdCI6MTc2NzY2MjQ2MCwiZXhwIjo0OTIzMzM2MDYwLCJyb2xlIjoiYW5vbiJ9.oRV5KrO-8-UwckB1ciPj0CHlIImX05RDUwafleR-CRk',
  );
  
  // Initialize Notification Service (FCM)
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

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => BadgeProvider()..loadCounts()),
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()), 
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
