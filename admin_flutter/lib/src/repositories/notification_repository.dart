import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/notification.dart';

class NotificationRepository {
  final SupabaseClient _client = Supabase.instance.client;

  Future<List<NotificationItem>> getNotifications() async {
    final response = await _client
        .from('admin_notifications')
        .select()
        .order('created_at', ascending: false);
    
    return (response as List).map((e) => NotificationItem.fromJson(e)).toList();
  }

  Future<List<NotificationItem>> getUnread() async {
    final response = await _client
        .from('admin_notifications')
        .select()
        .eq('is_read', false)
        .order('created_at', ascending: false);
    
    return (response as List).map((e) => NotificationItem.fromJson(e)).toList();
  }

  Future<int> getUnreadCount() async {
    final response = await _client
        .from('admin_notifications')
        .select('id')
        .eq('is_read', false);
    return (response as List).length;
  }

  Future<void> markAsRead(String id) async {
    await _client.from('admin_notifications').update({'is_read': true}).eq('id', id);
  }

  Future<void> markAllAsRead() async {
    await _client
        .from('admin_notifications')
        .update({'is_read': true})
        .eq('is_read', false);
  }

  Future<void> deleteNotification(String id) async {
    await _client.from('admin_notifications').delete().eq('id', id);
  }
}
