import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/notification_provider.dart';
import 'package:go_router/go_router.dart';
import 'package:timeago/timeago.dart' as timeago; // Needs timeago package or custom formatter

class NotificationCenterScreen extends StatelessWidget {
  const NotificationCenterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // timeago.setLocaleMessages('tr', timeago.TrMessages());
    
    return Container(
      color: Colors.white, // Or theme background
      child: Column(
        children: [
          // Custom Header for Content Area
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Bildirim Merkezi', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                Row(
                  children: [
                    Consumer<NotificationProvider>(
                      builder: (context, provider, child) {
                         return IconButton(
                           icon: Icon(provider.isSoundEnabled ? Icons.volume_up : Icons.volume_off),
                           tooltip: provider.isSoundEnabled ? 'Sesi Kapat' : 'Sesi Aç',
                           onPressed: () => provider.toggleSound(!provider.isSoundEnabled),
                         );
                      },
                    ),
                    Consumer<NotificationProvider>(
                      builder: (context, provider, child) {
                         return TextButton.icon(
                           onPressed: provider.unreadCount > 0 
                              ? () => provider.markAllAsRead() 
                              : null,
                           icon: const Icon(Icons.done_all),
                           label: const Text('Tümünü Okundu İşaretle'),
                         );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: Consumer<NotificationProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading && provider.notifications.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.notifications.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.notifications_off_outlined, size: 64, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(
                    'Henüz bildiriminiz yok.',
                    style: TextStyle(color: Colors.grey[600], fontSize: 16),
                  ),
                ],
              ),
            );
          }

          return ListView.separated(
            itemCount: provider.notifications.length,
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final notification = provider.notifications[index];
              final isRead = notification['is_read'] as bool;
              final type = notification['type'] as String? ?? 'info';
              final createdAt = DateTime.parse(notification['created_at']);
              
              return ListTile(
                tileColor: isRead ? null : Colors.blue.withOpacity(0.05),
                leading: _buildIcon(type),
                title: Text(
                  notification['title'] ?? 'Bildirim',
                  style: TextStyle(
                    fontWeight: isRead ? FontWeight.normal : FontWeight.bold,
                  ),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                     const SizedBox(height: 4),
                     Text(notification['body'] ?? ''),
                     const SizedBox(height: 4),
                     Text(
                       createdAt.toString().substring(0, 16), // Simple formatting
                       style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                     ),
                  ],
                ),
                onTap: () {
                   // Mark as read
                   if (!isRead) {
                      provider.markAsRead(notification['id']);
                   }
                   
                   // Handle Deep Link
                   final data = notification['data'];
                   if (data != null && data is Map) {
                      if (data['type'] == 'order' || data['type'] == 'admin_order') {
                          final orderId = data['order_id'];
                          if (orderId != null) {
                             // Navigate
                             // Assuming route is /orders/:id or similar
                             // context.push('/orders/$orderId'); // Adjust based on your router
                             context.push('/orders/detail/$orderId'); // Hypothetical path
                          }
                      }
                      if (data['type'] == 'support') {
                          context.push('/support');
                      }
                   }
                },
              );
            },
          );
        },
      ), // End of Consumer
    ), // End of Expanded
  ], // End of children
), // End of Column
    ); // End of Container
  }

  Widget _buildIcon(String type) {
    if (type == 'order' || type == 'admin_order') {
       return const CircleAvatar(
         backgroundColor: Colors.green,
         child: Icon(Icons.shopping_bag, color: Colors.white),
       );
    } else if (type == 'stock') {
       return const CircleAvatar(
         backgroundColor: Colors.orange,
         child: Icon(Icons.inventory_2, color: Colors.white),
       );
    } else if (type == 'message' || type == 'support') {
       return const CircleAvatar(
         backgroundColor: Colors.blue,
         child: Icon(Icons.message, color: Colors.white),
       );
    }
    return const CircleAvatar(
      backgroundColor: Colors.grey,
      child: Icon(Icons.notifications, color: Colors.white),
    );
  }
}
