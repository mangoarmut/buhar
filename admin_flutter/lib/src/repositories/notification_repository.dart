import '../models/notification.dart';

class NotificationRepository {
  // Mock data since backend table is missing
  Future<List<NotificationItem>> getNotifications() async {
    await Future.delayed(const Duration(seconds: 1)); // Simulate network
    
    return [
      NotificationItem(
        id: '1',
        title: 'Yeni Sipariş',
        message: 'Ahmet Yılmaz #1023 nolu siparişi verdi.',
        type: 'success',
        isRead: false,
        createdAt: DateTime.now().subtract(const Duration(minutes: 5)),
      ),
      NotificationItem(
        id: '2',
        title: 'Stok Uyarısı',
        message: 'Nike Air Max stokları azalıyor (Son 3 adet).',
        type: 'warning',
        isRead: false,
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      ),
      NotificationItem(
        id: '3',
        title: 'Sistem Güncellemesi',
        message: 'Bakım çalışması tamamlandı.',
        type: 'info',
        isRead: true,
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
    ];
  }

  Future<void> markAsRead(String id) async {
    // Mock implementation
    await Future.delayed(const Duration(milliseconds: 500));
  }
}
