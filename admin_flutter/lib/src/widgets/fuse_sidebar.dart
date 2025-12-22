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
    final roleLabel = userProvider.isSuperAdmin ? 'Super Admin' : (userProvider.isStoreAdmin ? 'Mağaza Yöneticisi' : 'Personel');

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final sidebarColor = theme.navigationRailTheme.backgroundColor ?? (isDark ? AppColors.darkSidebar : AppColors.lightSidebar);
    final textColor = isDark ? Colors.white : AppColors.lightText;
    final subTextColor = isDark ? Colors.grey.shade400 : AppColors.lightTextSecondary;

    return Container(
      width: 280,
      color: sidebarColor,
      child: Column(
        children: [
          // Profile Section
          Container(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                // Avatar
                Container(
                  width: 64, 
                  height: 64,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: userProvider.isSuperAdmin ? Colors.purpleAccent : AppColors.primary, 
                    boxShadow: [
                      BoxShadow(
                        color: (userProvider.isSuperAdmin ? Colors.purpleAccent : AppColors.primary).withOpacity(0.2),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: userProvider.storeLogoUrl != null && userProvider.storeLogoUrl!.isNotEmpty
                      ? ClipOval(
                          child: userProvider.storeLogoUrl!.startsWith('assets/')
                              ? Image.asset(
                                  userProvider.storeLogoUrl!,
                                  fit: BoxFit.cover,
                                  width: 64,
                                  height: 64,
                                  errorBuilder: (context, error, stackTrace) => Center(
                                    child: Text(
                                      name.isNotEmpty ? name[0].toUpperCase() : 'A',
                                      style: const TextStyle(
                                          color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                )
                              : Image.network(
                                  userProvider.storeLogoUrl!,
                                  fit: BoxFit.cover,
                                  width: 64,
                                  height: 64,
                                  errorBuilder: (context, error, stackTrace) => Center(
                                    child: Text(
                                      name.isNotEmpty ? name[0].toUpperCase() : 'A',
                                      style: const TextStyle(
                                          color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ),
                        )
                      : Center(
                          child: Text(
                            name.isNotEmpty ? name[0].toUpperCase() : 'A',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                ),
                const SizedBox(height: 16),
                Text(
                  name,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  roleLabel, // Show Role
                  style: TextStyle(
                    color: AppColors.primary.withOpacity(0.8),
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
                Text(
                  email,
                  style: TextStyle(
                    color: subTextColor,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),

          Divider(color: Theme.of(context).dividerColor, height: 1),

          // Menu Groups
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   // GLOBAL ADMIN Group (Super Admin Only)
                  // TODO: Implement Stores Screen (Index 17)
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
                    // _MenuItem(21, 'Özellikler & Varyantlar', LucideIcons.server), // Moved attributes here if needed, or keep under products? Plan said 21 is Attributes.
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
                    _MenuItem(6, 'Mağaza Ayarları', LucideIcons.store),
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

          // Logout Section
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: onLogout,
                icon: const Icon(LucideIcons.logOut, size: 18),
                label: const Text('Çıkış Yap'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red.shade300,
                  side: BorderSide(color: Colors.red.shade300.withOpacity(0.3)),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
            style: TextStyle(
              color: Colors.grey.shade500,
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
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
      if (item.index == 2) badgeCount = badges.pendingOrders; // Orders (now 2)
      if (item.index == 15) badgeCount = badges.pendingReviews; // Reviews (15)
      if (item.index == 9) badgeCount = badges.unreadMessages; // Messages (9)
    } catch (_) {}

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isSelected 
        ? (isDark ? Colors.white : AppColors.primary) // Selected: White in Dark, Primary in Light
        : (isDark ? Colors.grey.shade400 : AppColors.lightTextSecondary); // Unselected

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: Material(
        color: isSelected 
            ? AppColors.primary.withOpacity(isDark ? 0.2 : 0.1) 
            : Colors.transparent,
        borderRadius: BorderRadius.circular(8), 
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () => onItemSelected(item.index),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                Icon(
                  item.icon,
                  size: 18, 
                  color: textColor, // Icon matches text color logic usually
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    item.label,
                    style: TextStyle(
                      color: textColor,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                      fontSize: 14,
                    ),
                  ),
                ),
                if (badgeCount > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.primary : Colors.red,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '$badgeCount',
                      style: TextStyle(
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
