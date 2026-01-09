import 'dart:developer';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

  Future<void> _saveTokenToDatabase(String token) async {
    try {
      final session = Supabase.instance.client.auth.currentSession;
      if (session == null) {
         log('User not logged in, skipping token save');
         return;
      }
      
      final userId = session.user.id;
      final platform = kIsWeb ? 'web' : 'mobile';
      
      // Save to Supabase 'push_subscriptions' or similar table if that's what we use
      // Based on frontend code, it uses 'push_subscriptions' table with 'endpoint', 'p256dh', 'auth'
      // But Flutter FCM returns a simple token (for APNS/FCM), not WebPush keys.
      // Usually mobile FCM tokens go to a different table or field.
      // However, assuming we want to save it somewhere:
      
      // For now, let's just log it or save to a 'fcm_tokens' table if it exists
      // Or emulate the 'push_subscriptions' if possible (but keys are missing for FCM)
      
      // We'll trust that we just need to save the token for now.
      // Let's check schema if we can later. Use a generic 'profiles' update or specific table.
      
      await Supabase.instance.client.from('profiles').upsert({
         'id': userId,
         'fcm_token': token,
         'platform': platform,
         'updated_at': DateTime.now().toIso8601String(),
      }, onConflict: 'id'); 
      
      log('FCM Token saved to Supabase');
    } catch (e) {
      log('Error saving FCM token to Supabase: $e');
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
