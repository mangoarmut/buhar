import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../providers/badge_provider.dart';
import '../theme/theme_provider.dart';

class FuseHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback onMessageTap;
  final VoidCallback onNotificationTap;
  final VoidCallback onSettingsTap;
  final VoidCallback onThemeTap;
  final bool isDarkMode;
  final String userInitials;

  const FuseHeader({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onMessageTap,
    required this.onNotificationTap,
    required this.onSettingsTap,
    required this.onThemeTap,
    required this.isDarkMode,
    required this.userInitials,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 72,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor, // Seamless with bg or surface?
        // Let's make it surface to stand out slightly or transparent if background is solid.
        // User example 'Image 1' has a white (or dark) bar separate from body.
        border: Border(bottom: BorderSide(color: Theme.of(context).dividerColor)),
      ),
      child: Row(
        children: [
          // Breadcrumb / Title
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              if (subtitle.isNotEmpty)
                Text(
                  subtitle,
                  style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                ),
            ],
          ),

          const Spacer(),

          // Search Bar (Visual only for now, or global user search)
          Container(
            width: 300,
            height: 40,
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Theme.of(context).dividerColor),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                Icon(LucideIcons.search, size: 16, color: Colors.grey.shade500),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Ara...', 
                    style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Theme.of(context).canvasColor,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: Theme.of(context).dividerColor),
                  ),
                  child: Text('⌘K', style: TextStyle(fontSize: 10, color: Colors.grey)),
                ),
              ],
            ),
          ),

          const Spacer(),

          // Actions
          Consumer<BadgeProvider>(
            builder: (context, badges, child) => IconButton(
              onPressed: onMessageTap,
              icon: Badge(
                isLabelVisible: badges.unreadMessages > 0,
                label: Text('${badges.unreadMessages}'),
                child: const Icon(LucideIcons.mail),
              ),
              tooltip: 'Mesajlar',
            ),
          ),
          Consumer<BadgeProvider>(
            builder: (context, badges, child) => IconButton(
              onPressed: onNotificationTap,
              icon: Badge(
                isLabelVisible: badges.pendingOrders > 0,
                label: Text('${badges.pendingOrders}'),
                child: const Icon(LucideIcons.bell),
              ),
              tooltip: 'Sipariş Bildirimleri',
            ),
          ),
          IconButton(
            onPressed: onThemeTap,
            icon: Icon(isDarkMode ? LucideIcons.sun : LucideIcons.moon),
            tooltip: 'Tema',
          ),
          const SizedBox(width: 8),
          
          // Divider
          Container(height: 24, width: 1, color: Theme.of(context).dividerColor),
          const SizedBox(width: 16),
          
          // Profile
          CircleAvatar(
            backgroundColor: AppColors.primary,
            radius: 18,
            child: Text(
              userInitials,
              style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
