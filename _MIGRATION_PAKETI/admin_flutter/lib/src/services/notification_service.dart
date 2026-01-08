import 'dart:developer';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:supabase_flutter/supabase_flutter.dart'; // Add Supabase import
// Top-level function for background handling (Mobile only mainly, Web uses SW)
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // If you're using other Firebase services in the background, such as Firestore,
  // make sure you call `initializeApp` before using other Firebase services.
  // await Firebase.initializeApp();
  log('Handling a background message: ${message.messageId}');
}

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();

  factory NotificationService() => _instance;

  NotificationService._internal();

  // We cannot initialize this immediately because Firebase.initializeApp() hasn't run yet when the singleton is created.
  late final FirebaseMessaging _firebaseMessaging;
  final FlutterLocalNotificationsPlugin _localNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  bool _isInitialized = false;

  Future<void> initialize({FirebaseOptions? webOptions}) async {
    if (_isInitialized) return;

    try {
      // 1. Initialize Firebase
      // If webOptions is provided, use it. Otherwise, assume default or already initialized.
      if (Firebase.apps.isEmpty) {
         await Firebase.initializeApp(
           options: kIsWeb ? webOptions : null,
         );
      }
      


      // Now it's safe to get the instance
      _firebaseMessaging = FirebaseMessaging.instance;
      // 2. Request Permissions
      NotificationSettings settings = await _firebaseMessaging.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: false,
        provisional: false,
        sound: true,
      );

      if (settings.authorizationStatus == AuthorizationStatus.authorized) {
        log('User granted permission');
      } else if (settings.authorizationStatus == AuthorizationStatus.provisional) {
        log('User granted provisional permission');
      } else {
        log('User declined or has not accepted permission');
        return; // Don't proceed if permission denied
      }

      // 3. Setup Local Notifications (for foreground)
      const AndroidInitializationSettings initializationSettingsAndroid =
          AndroidInitializationSettings('@mipmap/ic_launcher');

      // Note: Linux/Windows/Web might need different setup, keeping it simple for now
      final InitializationSettings initializationSettings = InitializationSettings(
        android: initializationSettingsAndroid,
      );

      await _localNotificationsPlugin.initialize(
        initializationSettings,
        onDidReceiveNotificationResponse: (details) {
          // Handle notification tap
          log('Notification tapped: ${details.payload}');
        },
      );
      
      // 4. Background Handler
      FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

      // 5. Foreground Handler
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        log('Got a message whilst in the foreground!');
        log('Message data: ${message.data}');

        if (message.notification != null) {
          log('Message also contained a notification: ${message.notification}');
          
          // Show local notification
          // On Web, standard FCM usually handles this if window is in background, 
          // but in foreground we might need to show a toast or custom UI.
          // For now, let's just log. Implementing full UI overlay is a next step.
          if (!kIsWeb) {
             _showLocalNotification(message);
          } else {
            // Web Foreground: You might want to use a Snackbar or Sonner (if moved to Flutter)
            // or just rely on console for now.
             log('Web Foreground Notification: ${message.notification?.title}');
          }
        }
      });

      // 6. Get Token
      final fcmToken = await _firebaseMessaging.getToken(
         // vapidKey is required for Web.
         // Get this from Firebase Console -> Project Settings -> Cloud Messaging -> Web Configuration
         vapidKey: "0_uQuTJN2wEvjRiOR1Ds21IswP4Y0IbXglWK5zIOb5I" 
      );
      
      log('FCM Token: $fcmToken');
      
      log('FCM Token: $fcmToken');
      
      if (fcmToken != null) {
        await _saveTokenToDatabase(fcmToken);
      }

      _isInitialized = true;
    } catch (e) {
      log('Error initializing NotificationService: $e');
    }
  }

  Future<void> _saveTokenToDatabase(String token) async {
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) {
         log('User not logged in, skipping token save');
         return;
      }

      await Supabase.instance.client.from('push_subscriptions').upsert({
        'user_id': user.id,
        'fcm_token': token,
        'platform': kIsWeb ? 'web' : 'mobile', // Simple distinction
        'updated_at': DateTime.now().toIso8601String(),
         // subscription: {} // No web push object for FCM, using fcm_token column
      });
      log('FCM Token saved to Supabase for user: ${user.id}');
    } catch (e) {
      log('Error saving FCM token to database: $e');
    }
  }

  Future<void> _showLocalNotification(RemoteMessage message) async {
    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      'high_importance_channel', // id
      'High Importance Notifications', // title
      importance: Importance.max,
      priority: Priority.high,
    );
    
    const NotificationDetails platformChannelSpecifics =
        NotificationDetails(android: androidPlatformChannelSpecifics);

    await _localNotificationsPlugin.show(
      0, // id
      message.notification?.title,
      message.notification?.body,
      platformChannelSpecifics,
      payload: message.data.toString(),
    );
  }
}
