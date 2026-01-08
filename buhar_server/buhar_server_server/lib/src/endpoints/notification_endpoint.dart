import 'package:serverpod/serverpod.dart';
import '../generated/protocol.dart';
import 'package:serverpod_auth_server/serverpod_auth_server.dart';

class NotificationEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  /// Register a device token for push notifications
  Future<void> registerDevice(Session session, String token, String platform) async {
    final validation = session.authenticated;

    final userId = validation?.userId;
    if (userId == null) return;

    // Check if token exists
    final existing = await DeviceToken.db.findFirstRow(
      session,
      where: (t) => t.token.equals(token),
    );

    if (existing != null) {
      // Update user/platform if changed
      if (existing.userId != userId || existing.platform != platform) {
        existing.userId = userId;
        existing.platform = platform;
        existing.updatedAt = DateTime.now();
        await DeviceToken.db.updateRow(session, existing);
      }
    } else {
      // Create new
      await DeviceToken.db.insertRow(
        session,
        DeviceToken(
          userId: userId,
          token: token,
          platform: platform,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
      );
    }
  }

  /// Get In-App Notifications
  Future<List<AppNotification>> getNotifications(Session session, {int page = 1, int limit = 20}) async {
    final validation = session.authenticated;
    final userId = validation?.userId;
    if (userId == null) return [];

    return await AppNotification.db.find(
      session,
      where: (t) => t.userId.equals(userId),
      orderBy: (t) => t.createdAt,
      orderDescending: true,
      limit: limit,
      offset: (page - 1) * limit,
    );
  }

  /// Get Unread Count
  Future<int> getUnreadCount(Session session) async {
    final validation = session.authenticated;
    final userId = validation?.userId;
    if (userId == null) return 0;

    return await AppNotification.db.count(
      session,
      where: (t) => t.userId.equals(userId) & t.isRead.equals(false),
    );
  }

  /// Mark as Read
  Future<void> markAsRead(Session session, int id) async {
    final notification = await AppNotification.db.findById(session, id);
    if (notification != null) {
       // Ideally check ownership: notification.userId == session.auth.authenticatedUserId
       final validation = session.authenticated;
       final userId = validation?.userId;
       if (notification.userId == userId) {
         notification.isRead = true;
         await AppNotification.db.updateRow(session, notification);
       }
    }
  }

  /// Mark All as Read
  Future<void> markAllAsRead(Session session) async {
    final validation = session.authenticated;
    final userId = validation?.userId;
    if (userId == null) return;

    // Update many is not directly supported in simple ORM for 'UPDATE set isRead=true WHERE ...' 
    // without fetching or using specific execute method.
    // Efficient way: Custom query or Loop.
    // For now, let's fetch unread and update. (Not efficient for thousands, but fine for user inbox)
    
    final unread = await AppNotification.db.find(
      session,
      where: (t) => t.userId.equals(userId) & t.isRead.equals(false),
    );

    for (var n in unread) {
      n.isRead = true;
      await AppNotification.db.updateRow(session, n);
    }
  }
  
  /// Delete Notification
  Future<void> deleteNotification(Session session, int id) async {
     final notification = await AppNotification.db.findById(session, id);
     if (notification != null) {
       final validation = session.authenticated;
       final userId = validation?.userId;
       if (notification.userId == userId) {
         await AppNotification.db.deleteRow(session, notification);
       }
     }
  }
}
