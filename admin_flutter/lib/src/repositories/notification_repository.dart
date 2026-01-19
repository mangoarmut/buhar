import '../models/notification.dart';

class NotificationRepository {
  
  Future<List<NotificationItem>> getNotifications() async {
    // Return empty list or fetch from Supabase if table exists
    return [];
  }

  Future<List<NotificationItem>> getUnread() async {
     return [];
  }

  Future<int> getUnreadCount() async {
      return 0;
  }

  Future<void> markAsRead(String id) async {
    // No-op
  }

  Future<void> markAllAsRead() async {
    // No-op
  }

  Future<void> deleteNotification(String id) async {
    // No-op
  }
}
