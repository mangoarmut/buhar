import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../providers/badge_provider.dart';
import '../theme/theme_provider.dart';
import '../providers/user_provider.dart';


class FuseSidebar extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onItemSelected;
  final VoidCallback onLogout;

  const FuseSidebar({
    super.key,
    required this.selectedIndex,
    required this.onItemSelected,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final name = userProvider.fullName ?? userProvider.email?.split('@').first ?? 'Admin';
    final email = userProvider.email ?? 'Loading...';
    final avatarUrl = userProvider.avatarUrl; // Google avatar URL
    // final roleLabel = userProvider.isSuperAdmin ? 'Super Admin' : (userProvider.isStoreAdmin ? 'Mağaza Yöneticisi' : 'Personel');

    // V2: Always Light/Slate for now
    const sidebarColor = Colors.white; 
    const textColor = AppColors.slate900;
    const subTextColor = AppColors.slate500;

    return Container(
      width: 280,
      decoration: const BoxDecoration(
        color: sidebarColor,
        border: Border(right: BorderSide(color: AppColors.slate200)),
      ),
      child: Column(
        children: [
          // Süper Mağaza Branding Header
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Colors.blue.shade600, Colors.blue.shade800],
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      'https://admin-59b98.web.app/icons/super_store_logo.png',
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const Icon(LucideIcons.shoppingCart, color: Colors.blue),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Süper Mağaza',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Admin Paneli',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          // Profile Section V2 (Cleaner)
          Container(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                // Avatar - Google Photo or Initials
                Container(
                  width: 48, 
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.slate100,
                    borderRadius: BorderRadius.circular(24), // Circular
                    border: Border.all(color: AppColors.slate200, width: 2),
                  ),
                  child: avatarUrl != null && avatarUrl.isNotEmpty
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(24),
                          child: Image.network(
                            avatarUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => _buildInitials(name),
                          ),
                        )
                      : _buildInitials(name),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: const TextStyle(
                          color: textColor,
                          fontSize: 16, // Larger
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        email,
                        style: const TextStyle(
                          color: subTextColor,
                          fontSize: 13, // Larger
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 1, color: AppColors.slate200),

          // Menu Groups
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   // GLOBAL ADMIN Group (Super Admin Only)
                  if (userProvider.isSuperAdmin)
                    _buildMenuGroup(context, 'PLATFORM', [
                      _MenuItem(17, 'Mağazalar', LucideIcons.store),
                    ]),

                  if (userProvider.isSuperAdmin)
                     const SizedBox(height: 24),

                  // DASHBOARDS Group
                  _buildMenuGroup(context, 'YÖNETİM', [
                    _MenuItem(0, 'Genel Bakış', LucideIcons.layoutDashboard),
                    if (userProvider.isSuperAdmin) 
                      _MenuItem(1, 'Analitik', LucideIcons.barChart3),
                  ]),

                  const SizedBox(height: 24),

                  // E-COMMERCE Group
                  _buildMenuGroup(context, 'E-TİCARET', [
                    _MenuItem(2, 'Siparişler', LucideIcons.shoppingCart),
                    _MenuItem(3, 'Ürünler', LucideIcons.package),
                    _MenuItem(10, 'Markalar', LucideIcons.tag),
                    _MenuItem(11, 'Kategoriler', LucideIcons.layers),
                    _MenuItem(4, 'Müşteriler', LucideIcons.users),
                    _MenuItem(5, 'Stok Yönetimi', LucideIcons.warehouse),
                     _MenuItem(21, 'Özellikler', LucideIcons.list),
                    if (userProvider.isSuperAdmin || userProvider.isStoreAdmin) 
                      _MenuItem(18, 'Stok Talepleri', LucideIcons.clipboardList),
                    _MenuItem(15, 'Değerlendirmeler', LucideIcons.star),
                    _MenuItem(13, 'Kuponlar', LucideIcons.ticket),
                    _MenuItem(16, 'Kampanyalar', LucideIcons.gift),
                  ]),

                  const SizedBox(height: 24),

                  // CONTENT Group
                  _buildMenuGroup(context, 'İÇERİK', [
                    _MenuItem(19, 'Sayfalar', LucideIcons.fileText),
                    _MenuItem(20, 'Blog Yazıları', LucideIcons.newspaper),
                  ]),

                  const SizedBox(height: 24),

                  // SETTINGS Group
                  _buildMenuGroup(context, 'AYARLAR', [
                    _MenuItem(6, 'Mağaza Ayarları', LucideIcons.settings),
                    _MenuItem(22, 'Marka & PWA', LucideIcons.palette),
                    if (userProvider.isSuperAdmin) _MenuItem(12, 'Ödeme Yöntemleri', LucideIcons.creditCard),
                    if (userProvider.isSuperAdmin) _MenuItem(14, 'Kargo Firmaları', LucideIcons.truck),
                    if (userProvider.isSuperAdmin) _MenuItem(7, 'Kullanıcılar', LucideIcons.userCog),
                    _MenuItem(8, 'Bildirimler', LucideIcons.bell),
                  ]),
                  
                  const SizedBox(height: 24),

                  // SUPPORT Group
                  _buildMenuGroup(context, 'DESTEK', [
                    _MenuItem(9, 'Mesajlar', LucideIcons.mail),
                  ]),
                ],
              ),
            ),
          ),

          const Divider(height: 1, color: AppColors.slate200),

          // Logout Section
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: TextButton.icon(
                onPressed: onLogout,
                icon: const Icon(LucideIcons.logOut, size: 18, color: AppColors.slate500),
                label: const Text('Çıkış Yap', style: TextStyle(color: AppColors.slate500)),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  alignment: Alignment.centerLeft,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuGroup(BuildContext context, String title, List<_MenuItem> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          child: Text(
            title,
            style: const TextStyle(
              color: AppColors.slate400,
              fontSize: 10,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.0,
            ),
          ),
        ),
        ...items.map((item) => _buildMenuItem(context, item)),
      ],
    );
  }

  Widget _buildMenuItem(BuildContext context, _MenuItem item) {
    final isSelected = selectedIndex == item.index;
    
    // Get badge count based on index
    int badgeCount = 0;
    try {
      final badges = Provider.of<BadgeProvider>(context);
      if (item.index == 2) badgeCount = badges.pendingOrders;
      if (item.index == 15) badgeCount = badges.pendingReviews;
      if (item.index == 9) badgeCount = badges.unreadMessages;
    } catch (_) {}

    final textColor = isSelected ? AppColors.slate900 : AppColors.slate500;
    final bgColor = isSelected ? AppColors.slate100 : Colors.transparent;
    final iconColor = isSelected ? AppColors.slate900 : AppColors.slate400;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: Material(
        color: bgColor,
        borderRadius: BorderRadius.circular(6), 
        child: InkWell(
          borderRadius: BorderRadius.circular(6),
          onTap: () => onItemSelected(item.index),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8), // More compact
            child: Row(
              children: [
                Icon(item.icon, size: 18, color: iconColor),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    item.label,
                    style: TextStyle(
                      color: textColor,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                      fontSize: 15, // Larger for better readability
                    ),
                  ),
                ),
                if (badgeCount > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '$badgeCount',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MenuItem {
  final int index;
  final String label;
  final IconData icon;

  _MenuItem(this.index, this.label, this.icon);
}

Widget _buildInitials(String name) {
  return Center(
    child: Text(
      name.isNotEmpty ? name[0].toUpperCase() : 'A',
      style: const TextStyle(
        color: AppColors.slate700,
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
    ),
  );
}
