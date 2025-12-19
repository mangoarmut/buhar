import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../theme/theme_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Text('MAĞAZA AYARLARI',
                style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.green.shade400)),
            const Text('Ayarlar', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            
            const SizedBox(height: 32),

            // Appearance Section
            _buildSection(
              context,
              'Görünüm',
              LucideIcons.palette,
              [
                _buildSettingTile(
                  context,
                  'Tema',
                  'Karanlık veya aydınlık mod seçin',
                  LucideIcons.moon,
                  trailing: Switch(
                    value: themeProvider.isDarkMode,
                    onChanged: (_) => themeProvider.toggleTheme(),
                    activeColor: AppColors.primary,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Store Info Section
            _buildSection(
              context,
              'Mağaza Bilgileri',
              LucideIcons.store,
              [
                _buildSettingTile(context, 'Mağaza Adı', 'HLW Likit', LucideIcons.building2),
                _buildSettingTile(context, 'E-posta', 'info@hlwlikit.com', LucideIcons.mail),
                _buildSettingTile(context, 'Telefon', '+90 555 123 4567', LucideIcons.phone),
              ],
            ),

            const SizedBox(height: 24),

            // Notifications Section
            _buildSection(
              context,
              'Bildirimler',
              LucideIcons.bell,
              [
                _buildSettingTile(
                  context,
                  'Sipariş Bildirimleri',
                  'Yeni siparişlerde bildirim al',
                  LucideIcons.shoppingCart,
                  trailing: Switch(value: true, onChanged: (_) {}),
                ),
                _buildSettingTile(
                  context,
                  'Stok Uyarıları',
                  'Düşük stokta bildirim al',
                  LucideIcons.alertTriangle,
                  trailing: Switch(value: true, onChanged: (_) {}),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // About Section
            _buildSection(
              context,
              'Hakkında',
              LucideIcons.info,
              [
                _buildSettingTile(context, 'Versiyon', '1.0.0', LucideIcons.tag),
                _buildSettingTile(context, 'Flutter SDK', 'Stable', LucideIcons.code),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(BuildContext context, String title, IconData icon, List<Widget> children) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 20, color: Colors.blue),
                const SizedBox(width: 12),
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ],
            ),
            const Divider(height: 24),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildSettingTile(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon, {
    Widget? trailing,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.grey.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: Colors.grey),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
                Text(subtitle, style: TextStyle(color: Colors.grey.shade500, fontSize: 13)),
              ],
            ),
          ),
          if (trailing != null) trailing,
        ],
      ),
    );
  }
}
