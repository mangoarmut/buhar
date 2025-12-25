import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:supabase_flutter/supabase_flutter.dart';

class NotificationService {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<void> sendPush({
    required String userId,
    required String title,
    required String body,
    String? url,
  }) async {
    try {
      final session = _supabase.auth.currentSession;
      if (session == null) {
        print('No active session, cannot send notification');
        return;
      }

      final functionUrl = 'https://ocqekhxodmxaxuueiqcs.supabase.co/functions/v1/send-push'; 
      print('Sending Push to $userId: $title');

      final res = await http.post(
        Uri.parse(functionUrl),
        headers: {
          'Authorization': 'Bearer ${session.accessToken}',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'user_id': userId,
          'title': title,
          'body': body,
          'url': url ?? '/hesabim/siparisler'
        }),
      );

      print('Function Response: ${res.statusCode} - ${res.body}');
      
      if (res.statusCode != 200) {
        throw Exception('Failed to send push: ${res.body}');
      }
    } catch (e) {
      print('Error sending notification: $e');
      rethrow;
    }
  }
}
