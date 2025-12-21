import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../theme/theme_provider.dart';
import '../repositories/repositories.dart';
import '../models/models.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _settingsRepo = StoreSettingsRepository();
  bool _isLoading = true;
  StoreSettings? _settings;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    try {
      final settings = await _settingsRepo.getSettings();
      if (mounted) {
        setState(() {
          _settings = settings;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ayarlar yüklenirken hata: $e')),
        );
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _updateSetting(StoreSettings newSettings) async {
    // Optimistic update
    setState(() => _settings = newSettings);
    
    try {
      await _settingsRepo.updateSettings(newSettings.toJson());
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ayarlar güncellendi'), duration: Duration(seconds: 1)),
        );
      }
    } catch (e) {
        // Revert on error (could reload but simple for now)
        _loadSettings();
        if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
             SnackBar(content: Text('Güncelleme başarısız: $e')),
            );
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    // Default to safe defaults if null
    final settings = _settings ?? StoreSettings(id: 1, minOrderAmount: 0, maxItemsPerOrder: 100, maintenanceMode: false, reviewsRequirePurchase: true);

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

            // Store Restrictions Section
            _buildSection(
              context,
              'Mağaza Kısıtlamaları',
              LucideIcons.shieldAlert,
              [
                _buildSettingTile(
                  context,
                  'Değerlendirme Kısıtlaması',
                  'Sadece ürünü satın alan kullanıcılar yorum yapabilir',
                  LucideIcons.messageSquare,
                  trailing: Switch(
                    value: settings.reviewsRequirePurchase,
                    onChanged: (val) => _updateSetting(StoreSettings(
                        id: settings.id,
                        minOrderAmount: settings.minOrderAmount,
                        maxItemsPerOrder: settings.maxItemsPerOrder,
                        maintenanceMode: settings.maintenanceMode,
                        reviewsRequirePurchase: val,
                    )),
                    activeColor: AppColors.primary,
                  ),
                ),
                _buildSettingTile(
                  context,
                  'Bakım Modu',
                  'Mağazayı geçici olarak kapatın',
                  LucideIcons.construction,
                  trailing: Switch(
                    value: settings.maintenanceMode,
                    onChanged: (val) => _updateSetting(StoreSettings(
                        id: settings.id,
                        minOrderAmount: settings.minOrderAmount,
                        maxItemsPerOrder: settings.maxItemsPerOrder,
                        maintenanceMode: val,
                        reviewsRequirePurchase: settings.reviewsRequirePurchase,
                    )),
                    activeColor: Colors.red,
                  ),
                ),
              ],
            ), 
            
            const SizedBox(height: 24),
            
            // Limits Section
             _buildSection(
              context,
              'Sipariş Limitleri',
              LucideIcons.scale,
              [
                _buildSettingInput(
                  context,
                  'Minimum Sipariş Tutarı',
                  settings.minOrderAmount.toString(),
                  (val) {
                     final amount = double.tryParse(val) ?? 0.0;
                     _updateSetting(StoreSettings(
                        id: settings.id,
                        minOrderAmount: amount,
                        maxItemsPerOrder: settings.maxItemsPerOrder,
                        maintenanceMode: settings.maintenanceMode,
                        reviewsRequirePurchase: settings.reviewsRequirePurchase,
                    ));
                  }
                ),
                _buildSettingInput(
                   context,
                  'Maksimum Ürün Adedi',
                  settings.maxItemsPerOrder.toString(),
                  (val) {
                     final count = int.tryParse(val) ?? 100;
                     _updateSetting(StoreSettings(
                        id: settings.id,
                        minOrderAmount: settings.minOrderAmount,
                        maxItemsPerOrder: count,
                        maintenanceMode: settings.maintenanceMode,
                        reviewsRequirePurchase: settings.reviewsRequirePurchase,
                    ));
                  }
                ),
              ], 
             ),

            const SizedBox(height: 24),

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
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        border: Border.all(color: Colors.grey.withOpacity(0.2)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 20, color: Colors.blue),
              ),
              const SizedBox(width: 12),
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ],
          ),
          const SizedBox(height: 24),
          ...children,
        ],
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

  Widget _buildSettingInput(BuildContext context, String title, String value, Function(String) onSubmitted) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
          ),
          SizedBox(
            width: 100,
            child: TextField(
              controller: TextEditingController(text: value),
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                isDense: true,
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                border: OutlineInputBorder(),
              ),
              onSubmitted: onSubmitted,
            ),
          ),
        ],
      ),
    );
  }
}
