import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../repositories/notification_repository.dart';
import '../models/notification.dart';

class AdminLayout extends StatefulWidget {
  final Widget body;
  final int selectedIndex;
  final Function(int) onDestinationSelected;
  final String title;
  final List<Widget>? actions;

  const AdminLayout({
    super.key,
    required this.body,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.title = 'HLWLIKIT',
    this.actions,
  });

  @override
  State<AdminLayout> createState() => _AdminLayoutState();
}

class _AdminLayoutState extends State<AdminLayout> {
  final _notificationRepo = NotificationRepository();

  void _showNotifications() {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          width: 400,
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Bildirimler', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Kapat'),
                  ),
                ],
              ),
              const Divider(),
              FutureBuilder<List<NotificationItem>>(
                future: _notificationRepo.getUnread(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator()));
                  }
                  if (snapshot.hasError) {
                    return const Padding(padding: EdgeInsets.all(16), child: Text('Bildirimler yüklenemedi.'));
                  }
                  final notifications = snapshot.data ?? [];
                  if (notifications.isEmpty) {
                    return const Padding(padding: EdgeInsets.all(32), child: Center(child: Text('Yeni bildirim yok.')));
                  }
                  return Flexible(
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: notifications.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final n = notifications[index];
                        return ListTile(
                          leading: Icon(_getIconForType(n.type), color: _getColorForType(n.type)),
                          title: Text(n.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                          subtitle: Text(n.message, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12)),
                          trailing: const Icon(LucideIcons.chevronRight, size: 16),
                          onTap: () async {
                            await _notificationRepo.markAsRead(n.id);
                            if (mounted) {
                              Navigator.pop(context); // Close dialog
                              
                              int? targetIndex;
                              if (n.type == 'order') targetIndex = 4;
                              else if (n.type == 'message') targetIndex = 6;
                              else if (n.type == 'stock') targetIndex = 2; // Products
                              
                              if (targetIndex != null) {
                                widget.onDestinationSelected(targetIndex);
                              }
                              
                              setState(() {}); // Refresh Stream/Future in background
                            }
                          },
                        );
                      },
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getIconForType(String type) {
    switch (type) {
      case 'order': return LucideIcons.shoppingBag;
      case 'message': return LucideIcons.messageSquare;
      case 'stock': return LucideIcons.alertTriangle;
      default: return LucideIcons.bell;
    }
  }

  Color _getColorForType(String type) {
    switch (type) {
      case 'order': return Colors.blue;
      case 'message': return Colors.green;
      case 'stock': return Colors.orange;
      default: return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 1000;
    
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title, style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        actions: widget.actions ?? [
          StreamBuilder(
            stream: Supabase.instance.client
                .from('admin_notifications')
                .stream(primaryKey: ['id'])
                .eq('is_read', false),
            builder: (context, snapshot) {
              final count = snapshot.hasData ? snapshot.data!.length : 0;
              return Stack(
                children: [
                   IconButton(icon: const Icon(LucideIcons.bell), onPressed: _showNotifications),
                   if (count > 0)
                     Positioned(
                       right: 8,
                       top: 8,
                       child: Container(
                         padding: const EdgeInsets.all(4),
                         decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                         constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                         child: Text('$count', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
                       ),
                     ),
                ],
              );
            }
          ),
          const SizedBox(width: 8),
          const CircleAvatar(
            radius: 16,
            backgroundColor: Colors.blue,
            child: Icon(LucideIcons.user, size: 16, color: Colors.white),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: Row(
        children: [
          NavigationRail(
            extended: isDesktop,
            minWidth: 56,
            minExtendedWidth: 240,
            backgroundColor: null,
            leading: isDesktop ? Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Theme.of(context).primaryColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(LucideIcons.store, color: Colors.white, size: 20),
                  ),
                  const SizedBox(width: 12),
                  const Text('YÖNETİM', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                ],
              ),
            ) : Padding(
                padding: const EdgeInsets.symmetric(vertical: 24), 
                child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Theme.of(context).primaryColor,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(LucideIcons.store, color: Colors.white, size: 20)
                )
            ),
            trailing: Expanded(
              child: Align(
                alignment: Alignment.bottomLeft,
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: isDesktop 
                    ? TextButton.icon(
                        icon: const Icon(LucideIcons.logOut, color: Colors.red, size: 20),
                        label: const Text('Çıkış', style: TextStyle(color: Colors.red)),
                        onPressed: () => _handleLogout(context),
                      )
                    : IconButton(
                        icon: const Icon(LucideIcons.logOut, color: Colors.red),
                        onPressed: () => _handleLogout(context),
                        tooltip: 'Çıkış',
                      ),
                ),
              ),
            ),
            destinations: const [
              NavigationRailDestination(icon: Icon(LucideIcons.layoutDashboard), label: Text('Özet')),
              NavigationRailDestination(icon: Icon(LucideIcons.barChart2), label: Text('Analitik')),
              NavigationRailDestination(icon: Icon(LucideIcons.package), label: Text('Ürünler')),
              NavigationRailDestination(icon: Icon(LucideIcons.tags), label: Text('Özellikler')),
              NavigationRailDestination(icon: Icon(LucideIcons.shoppingCart), label: Text('Siparişler')),
              NavigationRailDestination(icon: Icon(LucideIcons.users), label: Text('Müşteriler')),
              NavigationRailDestination(icon: Icon(LucideIcons.messageSquare), label: Text('Mesajlar')),
              NavigationRailDestination(icon: Icon(LucideIcons.settings), label: Text('Ayarlar')),
            ],
            selectedIndex: widget.selectedIndex,
            onDestinationSelected: widget.onDestinationSelected,
            elevation: 1,
          ),
          const VerticalDivider(thickness: 1, width: 1),
          Expanded(child: widget.body),
        ],
      ),
    );
  }

  Future<void> _handleLogout(BuildContext context) async {
    await Supabase.instance.client.auth.signOut();
    if (context.mounted) {
      Navigator.of(context).pushReplacementNamed('/login');
    }
  }
}
