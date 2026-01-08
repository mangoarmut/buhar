import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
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

    // Dynamic Theme Colors
    final theme = Theme.of(context);
    final sidebarColor = theme.scaffoldBackgroundColor; 
    final textColor = theme.textTheme.bodyLarge?.color ?? AppColors.slate900;
    final subTextColor = theme.textTheme.bodyMedium?.color ?? AppColors.slate500;
    final borderColor = theme.dividerColor;

    return Container(
      width: 280,
      decoration: BoxDecoration(
        color: sidebarColor,
        border: Border(right: BorderSide(color: borderColor.withOpacity(0.5), width: 0.5)),
      ),
      child: Column(
        children: [
          // Süper Mağaza Branding Header (64px to match top navbar)
          Container(
            height: 64,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [theme.primaryColor, theme.primaryColorDark],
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
                    child: userProvider.storeLogoUrl != null 
                        ? Image.network(
                            userProvider.storeLogoUrl!,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Icon(LucideIcons.shoppingBag, color: theme.primaryColor),
                          )
                        : Icon(LucideIcons.shoppingBag, color: theme.primaryColor),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded( // Added Expanded to prevent overflow
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        userProvider.currentStoreName ?? 'Mağaza Seçilmedi',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        userProvider.isSuperAdmin ? 'Platform Admin' : 'Yönetim Paneli',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // User profile section removed - moved to header

          // Menu Groups
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // SUPER ADMIN MENU
                  if (userProvider.isSuperAdmin) ...[
                    _buildMenuGroup(context, 'PLATFORM', [
                      _MenuItem(0, 'Platform Dashboard', LucideIcons.globe),
                      _MenuItem(17, 'Mağazalar', LucideIcons.store),
                      _MenuItem(7, 'Tüm Kullanıcılar', LucideIcons.users),
                    ]),
                    const SizedBox(height: 24),
                    _buildMenuGroup(context, 'PLATFORM AYARLARI', [
                      _MenuItem(12, 'Ödeme Yöntemleri', LucideIcons.creditCard),
                      _MenuItem(14, 'Kargo Firmaları', LucideIcons.truck),
                    ]),
                    const Divider(height: 48),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                      child: Text(
                        'MAĞAZA YÖNETİMİ',
                        style: TextStyle(
                          color: AppColors.slate400,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ),
                  ],

                  // STORE ADMIN MENU (or Super Admin viewing a store)
                  _buildMenuGroup(context, userProvider.isSuperAdmin ? 'DASHBOARD' : 'YÖNETİM', [
                    if (!userProvider.isSuperAdmin) _MenuItem(0, 'Genel Bakış', LucideIcons.layoutDashboard),
                    _MenuItem(1, 'Analitik', LucideIcons.barChart3),
                    _MenuItem(23, 'Finans', LucideIcons.wallet),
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
                    if (userProvider.isSuperAdmin || userProvider.isStoreOwner || userProvider.isStoreAdmin) 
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

          Divider(height: 1, color: theme.dividerColor),
          
          // Theme Toggle
          // Bottom section removed - theme toggle moved to header

        ],
      ),
    );
  }

  Widget _buildMenuGroup(BuildContext context, String title, List<_MenuItem> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Text(
            title,
            style: TextStyle(
              fontSize: 10,
              color: AppColors.slate400.withOpacity(0.8),
              fontWeight: FontWeight.w600,
              letterSpacing: 1.5,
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
    if (item.index == 2) badgeCount = badges.pendingOrders; // Orders
    if (item.index == 15) badgeCount = badges.pendingReviews; // Reviews
    if (item.index == 9) badgeCount = badges.unreadMessages; // Messages
  } catch (_) {}

  final theme = Theme.of(context);
  
  // Premium sidebar colors
  final selectedTextColor = theme.primaryColor; 
  final unselectedTextColor = AppColors.slate500;
  final textColor = isSelected ? selectedTextColor : unselectedTextColor;
  final iconColor = isSelected ? theme.primaryColor : AppColors.slate400;

  return Container(
    margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    child: Material(
      color: Colors.transparent, // No background box
      borderRadius: BorderRadius.circular(6),
      child: InkWell(
        borderRadius: BorderRadius.circular(6),
        hoverColor: theme.dividerColor.withOpacity(0.3),
        onTap: () => onItemSelected(item.index),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            // Vertical accent line on left for active item
            border: isSelected
                ? Border(left: BorderSide(color: theme.primaryColor, width: 2.5))
                : null,
          ),
          child: Row(
            children: [
              Icon(item.icon, size: 18, color: iconColor),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  item.label,
                  style: TextStyle(
                    fontSize: 13,
                    color: textColor,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    letterSpacing: -0.1,
                  ),
                ),
              ),
              if (badgeCount > 0)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: theme.primaryColor,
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

Future<void> _uploadProfilePhoto(BuildContext context, UserProvider userProvider) async {
  try {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: false,
      withData: true,
    );

    if (result == null || result.files.isEmpty) return;
    
    final file = result.files.first;
    if (file.bytes == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Dosya okunamadı'), backgroundColor: Colors.red),
      );
      return;
    }

    // Show loading
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Fotoğraf yükleniyor...'), duration: Duration(seconds: 1)),
    );

    final userId = userProvider.userId;
    if (userId == null) return;

    // Upload to Supabase Storage
    final fileName = 'avatars/$userId/profile_${DateTime.now().millisecondsSinceEpoch}.png';
    
    await Supabase.instance.client.storage.from('branding').uploadBinary(
      fileName,
      file.bytes!,
      fileOptions: const FileOptions(contentType: 'image/png', upsert: true),
    );

    // Get public URL
    final publicUrl = Supabase.instance.client.storage.from('branding').getPublicUrl(fileName);

    // Update profile in database
    await Supabase.instance.client.from('profiles').update({
      'avatar_url': publicUrl,
    }).eq('id', userId);

    // Refresh user provider
    await userProvider.loadProfile(userId);

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ Profil fotoğrafı güncellendi!'), backgroundColor: Colors.green),
      );
    }
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Hata: $e'), backgroundColor: Colors.red),
      );
    }
  }
}
