import '../serverpod_client.dart';
import '../models/notification.dart';

class NotificationRepository {
  
  Future<List<NotificationItem>> getNotifications() async {
    try {
      final result = await AppServerpod.client.notification.getNotifications(limit: 50, page: 1);
      return result.map((e) => _mapToLocal(e)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<List<NotificationItem>> getUnread() async {
     // For now, fetch all and filter client side or add specific endpoint method.
     // To keep it simple and creating LESS migration debt, let's just fetch recent 50 and filter.
     // Or rely on getNotifications returning all.
     try {
       final result = await AppServerpod.client.notification.getNotifications(limit: 50, page: 1);
       return result.where((e) => !e.isRead).map((e) => _mapToLocal(e)).toList();
     } catch (e) {
       return [];
     }
  }

  Future<int> getUnreadCount() async {
    try {
      return await AppServerpod.client.notification.getUnreadCount();
    } catch (e) {
      return 0;
    }
  }

  Future<void> markAsRead(String id) async {
    try {
      final intId = int.tryParse(id);
      if (intId != null) {
        await AppServerpod.client.notification.markAsRead(intId);
      }
    } catch (e) {
      // ignore
    }
  }

  Future<void> markAllAsRead() async {
    try {
      await AppServerpod.client.notification.markAllAsRead();
    } catch (e) {
      // ignore
    }
  }

  Future<void> deleteNotification(String id) async {
    try {
       final intId = int.tryParse(id);
       if (intId != null) {
         await AppServerpod.client.notification.deleteNotification(intId);
       }
    } catch (e) {
      // ignore
    }
  }

  NotificationItem _mapToLocal(dynamic serverItem) {
    // serverItem is AppNotification
    return NotificationItem(
      id: serverItem.id?.toString() ?? '',
      title: serverItem.title,
      message: serverItem.message,
      type: serverItem.type,
      isRead: serverItem.isRead,
      createdAt: serverItem.createdAt ?? DateTime.now(),
    );
  }
}
