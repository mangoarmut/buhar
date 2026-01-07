import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import '../providers/badge_provider.dart';
import '../repositories/notification_repository.dart';
import '../models/notification.dart';
import '../theme/theme_provider.dart';
import 'fuse_sidebar.dart';
import 'header_v2.dart';
import 'theme_toggle.dart';
import '../providers/notification_provider.dart'; // Import Provider
import '../screens/notification_center_screen.dart'; // Import Screen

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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      if (userProvider.currentStoreId != null) {
         Provider.of<BadgeProvider>(context, listen: false).loadCounts(storeId: userProvider.currentStoreId);
      } else {
         // Should we load global if no store? Yes, for Super Admin.
         Provider.of<BadgeProvider>(context, listen: false).loadCounts();
      }
    });
  }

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



  List<Widget> _buildActions(bool isDesktop) {
    final userProvider = Provider.of<UserProvider>(context);
    
    return widget.actions ?? [
      // Store Switcher (for multi-store users)
      if (userProvider.hasMultipleStores) ...[
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            border: Border.all(color: AppColors.slate200),
            borderRadius: BorderRadius.circular(8),
          ),
          child: DropdownButton<String>(
            value: userProvider.currentStoreId,
            underline: const SizedBox(),
            isDense: true,
            dropdownColor: Theme.of(context).cardColor, // Clean white background
            icon: const Icon(LucideIcons.chevronDown, size: 14, color: AppColors.slate500),
            borderRadius: BorderRadius.circular(12),
            items: userProvider.accessibleStores.map((store) {
              return DropdownMenuItem(
                value: store.storeId,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(LucideIcons.store, size: 16, color: AppColors.primary),
                    const SizedBox(width: 8),
                    Text(
                      store.storeName,
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              );
            }).toList(),
            onChanged: (storeId) {
              if (storeId != null) {
                userProvider.switchStore(storeId);
                // Reload badges for new store
                Provider.of<BadgeProvider>(context, listen: false).loadCounts(storeId: storeId);
                // UserProvider.notifyListeners() will trigger rebuild automatically
              }
            },
          ),
        ),
        const SizedBox(width: 16),
      ],
      
      // Notification Bell with Provider
      Consumer<NotificationProvider>(
        builder: (context, provider, child) {
          return Stack(
            children: [
               IconButton(
                 icon: const Icon(LucideIcons.bell), 
                 onPressed: () {
                    // Navigate to Notification Center
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const NotificationCenterScreen()),
                    );
                 },
               ),
               if (provider.unreadCount > 0)
                 Positioned(
                   right: 8,
                   top: 8,
                   child: Container(
                     padding: const EdgeInsets.all(4),
                     decoration: const BoxDecoration(
                       color: Colors.red, 
                       shape: BoxShape.circle,
                       boxShadow: [BoxShadow(color: Colors.redAccent, blurRadius: 4)], // Glow
                     ),
                     constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                     child: Text(
                       '${provider.unreadCount}', 
                       style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold), 
                       textAlign: TextAlign.center
                     ),
                   ),
                 ),
            ],
          );
        }
      ),
      const SizedBox(width: 8),
      // Theme Toggle
      const ThemeToggle(),
      const SizedBox(width: 12),
      // Enhanced Profile Menu with user info
      PopupMenuButton<String>(
        onSelected: (value) {
          if (value == 'logout') _handleLogout(context);
          if (value == 'settings') widget.onDestinationSelected(15); // Settings
        },
        offset: const Offset(0, 50),
        color: Theme.of(context).cardColor,
        surfaceTintColor: Colors.transparent,
        elevation: 4,
        shadowColor: Colors.black26,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        itemBuilder: (BuildContext context) {
          final user = Provider.of<UserProvider>(context, listen: false);
          final name = user.fullName ?? user.email?.split('@').first ?? 'Admin';
          final email = user.email ?? '';
          final avatarUrl = user.avatarUrl;
          
          return <PopupMenuEntry<String>>[
            // User info header
            PopupMenuItem<String>(
              enabled: false,
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.slate100,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: avatarUrl != null && avatarUrl.isNotEmpty
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: Image.network(avatarUrl, fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Center(
                                    child: Text(name.isNotEmpty ? name[0].toUpperCase() : 'A',
                                        style: const TextStyle(fontWeight: FontWeight.bold)))),
                          )
                        : Center(
                            child: Text(name.isNotEmpty ? name[0].toUpperCase() : 'A',
                                style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.slate700))),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                      Text(email, style: TextStyle(color: AppColors.slate500, fontSize: 12)),
                    ],
                  ),
                ],
              ),
            ),
            const PopupMenuDivider(),
            const PopupMenuItem<String>(
              value: 'profile',
              child: Row(
                children: [
                  Icon(LucideIcons.user, size: 18, color: AppColors.slate500),
                  SizedBox(width: 12),
                  Text('Profilim'),
                ],
              ),
            ),
            const PopupMenuItem<String>(
              value: 'settings',
              child: Row(
                children: [
                  Icon(LucideIcons.settings, size: 18, color: AppColors.slate500),
                  SizedBox(width: 12),
                  Text('Ayarlar'),
                ],
              ),
            ),
            const PopupMenuDivider(),
            const PopupMenuItem<String>(
              value: 'logout',
              child: Row(
                children: [
                  Icon(LucideIcons.logOut, size: 18, color: AppColors.rose),
                  SizedBox(width: 12),
                  Text('Çıkış Yap', style: TextStyle(color: AppColors.rose)),
                ],
              ),
            ),
          ];
        },
        child: Builder(
          builder: (context) {
            final user = Provider.of<UserProvider>(context);
            final avatarUrl = user.avatarUrl;
            final name = user.fullName ?? user.email?.split('@').first ?? 'A';
            
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.lightBorder),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: avatarUrl != null && avatarUrl.isNotEmpty
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: Image.network(avatarUrl, fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Center(
                                    child: Text(name.isNotEmpty ? name[0].toUpperCase() : 'A',
                                        style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)))),
                          )
                        : Center(
                            child: Text(name.isNotEmpty ? name[0].toUpperCase() : 'A',
                                style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold))),
                  ),
                  const SizedBox(width: 8),
                  Text(name.split(' ').first, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13)),
                  const SizedBox(width: 4),
                  const Icon(LucideIcons.chevronDown, size: 14),
                ],
              ),
            );
          },
        ),
      ),
      const SizedBox(width: 8),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width >= 1000;
    
    return Scaffold(
      appBar: isDesktop 
          ? null // No AppBar on Desktop (HeaderV2 uses Column)
          : AppBar(
              title: Text(
                widget.title,
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18, letterSpacing: 0.5),
              ),
              backgroundColor: Theme.of(context).scaffoldBackgroundColor,
              elevation: 0,
              centerTitle: true,
              iconTheme: IconThemeData(color: Theme.of(context).textTheme.bodyLarge?.color),
              automaticallyImplyLeading: false, // Control leading manually
              leading: Builder(
                builder: (context) => IconButton(
                  icon: const Icon(LucideIcons.menu, size: 20),
                  onPressed: () => Scaffold.of(context).openDrawer(),
                ),
              ),
              actions: _buildActions(isDesktop),
            ),
      drawer: isDesktop ? null : Drawer(
        // Background color handled by Theme.of(context).drawerTheme
        child: Column(
          children: [
            Expanded(
              child: FuseSidebar(
                selectedIndex: widget.selectedIndex,
                onItemSelected: (index) {
                   widget.onDestinationSelected(index);
                   Navigator.pop(context); 
                },
                onLogout: () => _handleLogout(context),
              ),
            ),
          ],
        ),
      ),
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (isDesktop)
            FuseSidebar(
              selectedIndex: widget.selectedIndex,
              onItemSelected: widget.onDestinationSelected,
              onLogout: () => _handleLogout(context),
            ),
          
          if (isDesktop) const VerticalDivider(thickness: 1, width: 1, color: AppColors.slate200),
          
          Expanded(
            child: Material(
              color: AppColors.slate50,
              child: isDesktop 
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      HeaderV2(
                        selectedIndex: widget.selectedIndex,
                        onItemSelected: widget.onDestinationSelected,
                        actions: _buildActions(isDesktop),
                      ),
                      Expanded(
                        child: KeyedSubtree(
                          key: ValueKey(Provider.of<UserProvider>(context).currentStoreId),
                          child: widget.body,
                        ),
                      ),
                    ],
                  )
                : KeyedSubtree(
                    key: ValueKey(Provider.of<UserProvider>(context).currentStoreId),
                    child: widget.body,
                  ),
            ),
          ),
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
