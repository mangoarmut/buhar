import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../theme/theme_provider.dart';
import '../repositories/repositories.dart';
import '../models/models.dart';
import '../models/store.dart'; // Ensure Store model is exported or imported directly

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _settingsRepo = StoreSettingsRepository();
  bool _isLoading = true;
  Store? _store;

  // Controllers
  final _nameController = TextEditingController();
  final _domainController = TextEditingController(); // Read only usually
  final _logoController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _addressController = TextEditingController();
  
  // SEO
  final _seoTitleController = TextEditingController();
  final _seoDescController = TextEditingController();

  // Socials
  final _facebookController = TextEditingController();
  final _instagramController = TextEditingController();
  final _twitterController = TextEditingController();
  final _youtubeController = TextEditingController();

  // Integrations
  final _onesignalAppIdController = TextEditingController();
  final _onesignalApiKeyController = TextEditingController();
  final _resendApiKeyController = TextEditingController();
  final _r2PublicUrlController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _domainController.dispose();
    _logoController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _seoTitleController.dispose();
    _seoDescController.dispose();
    _facebookController.dispose();
    _instagramController.dispose();
    _twitterController.dispose();
    _youtubeController.dispose();
    _onesignalAppIdController.dispose();
    _onesignalApiKeyController.dispose();
    _resendApiKeyController.dispose();
    _r2PublicUrlController.dispose();
    super.dispose();
  }

  Future<void> _loadSettings() async {
    try {
      final store = await _settingsRepo.getStoreSettings(); // Fetches assigned or default
      if (mounted) {
        setState(() {
          _store = store;
          _isLoading = false;
        });

        if (store != null) {
          _nameController.text = store.name;
          _domainController.text = store.domain ?? '';
          _logoController.text = store.logoUrl ?? '';
          
          _phoneController.text = store.contactInfo['phone'] ?? '';
          _emailController.text = store.contactInfo['email'] ?? '';
          _addressController.text = store.contactInfo['address'] ?? '';

          _seoTitleController.text = store.seoSettings['meta_title'] ?? '';
          _seoDescController.text = store.seoSettings['meta_description'] ?? '';

          _facebookController.text = store.socialMedia['facebook'] ?? '';
          _instagramController.text = store.socialMedia['instagram'] ?? '';
          _twitterController.text = store.socialMedia['twitter'] ?? '';
          _youtubeController.text = store.socialMedia['youtube'] ?? '';

          // Integrations
          _onesignalAppIdController.text = store.integrations['onesignal_app_id'] ?? '';
          _onesignalApiKeyController.text = store.integrations['onesignal_api_key'] ?? '';
          _resendApiKeyController.text = store.integrations['resend_api_key'] ?? '';
          _r2PublicUrlController.text = store.integrations['r2_public_url'] ?? '';
        }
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

  Future<void> _saveAll() async {
    if (_store == null) return;

    final updates = {
      'name': _nameController.text,
      'logo_url': _logoController.text.isEmpty ? null : _logoController.text,
      'contact_info': {
        'phone': _phoneController.text,
        'email': _emailController.text,
        'address': _addressController.text,
      },
      'seo_settings': {
        'meta_title': _seoTitleController.text,
        'meta_description': _seoDescController.text,
      },
      'social_media': {
        'facebook': _facebookController.text,
        'instagram': _instagramController.text,
        'twitter': _twitterController.text,
        'youtube': _youtubeController.text,
      },
      'integrations': {
        'onesignal_app_id': _onesignalAppIdController.text,
        'onesignal_api_key': _onesignalApiKeyController.text,
        'resend_api_key': _resendApiKeyController.text,
        'r2_public_url': _r2PublicUrlController.text,
      },
      // Note: limits and maintenance mode handled by specific switches/inputs instantly
    };

    try {
      await _settingsRepo.updateStoreSettings(_store!.id, updates);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tüm ayarlar kaydedildi ✅'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Hata: $e')),
        );
      }
    }
  }

  Future<void> _updateSingleField(String key, dynamic value) async {
     if (_store == null) return;
     // Optimistically update memory? (Complex for nested maps, prefer reload or just fire & forget)
     try {
       await _settingsRepo.updateStoreSettings(_store!.id, {key: value});
       // Optional: Reload to sync
     } catch (e) {
       // Handle error
     }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_store == null) {
      return const Center(child: Text('Mağaza bulunamadı veya yetkiniz yok.'));
    }

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _saveAll,
        icon: const Icon(LucideIcons.save),
        label: const Text('Kaydet'),
        backgroundColor: AppColors.primary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
             Row(
               mainAxisAlignment: MainAxisAlignment.spaceBetween,
               children: [
                 Column(
                   crossAxisAlignment: CrossAxisAlignment.start,
                   children: [
                      Text('MAĞAZA AYARLARI',
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.green.shade400)),
                      Text(_store!.name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                   ],
                 ),
                 // Theme Toggle (Quick Action)
                 IconButton(
                   icon: Icon(Provider.of<ThemeProvider>(context).isDarkMode ? LucideIcons.sun : LucideIcons.moon),
                   onPressed: () => Provider.of<ThemeProvider>(context, listen: false).toggleTheme(),
                 ),
               ],
             ),
            
            const SizedBox(height: 32),
            
            // 1. Basic Info
            _buildSection(context, 'Temel Bilgiler', LucideIcons.store, [
               _buildInput('Mağaza Adı (Site Başlığı)', _nameController),
               _buildInput('Domain (Salt Okunur)', _domainController, readOnly: true),
               _buildInput('Logo URL', _logoController, hint: 'https://...'),
            ]),
            const SizedBox(height: 24),

            // 2. Contact
            _buildSection(context, 'İletişim', LucideIcons.contact, [
               _buildInput('Telefon', _phoneController, icon: LucideIcons.phone),
               _buildInput('E-posta (İletişim)', _emailController, icon: LucideIcons.mail),
               _buildInput('Adres', _addressController, icon: LucideIcons.mapPin, maxLines: 2),
            ]),
            const SizedBox(height: 24),

            // 3. Social Media
            _buildSection(context, 'Sosyal Medya', LucideIcons.share2, [
               _buildInput('Instagram URL', _instagramController, icon: LucideIcons.instagram),
               _buildInput('Facebook URL', _facebookController, icon: LucideIcons.facebook),
               _buildInput('Twitter / X URL', _twitterController, icon: LucideIcons.twitter),
               _buildInput('YouTube URL', _youtubeController, icon: LucideIcons.youtube),
            ]),
            const SizedBox(height: 24),

            // 4. SEO
            _buildSection(context, 'SEO Ayarları', LucideIcons.search, [
               _buildInput('Meta Başlık (Title)', _seoTitleController),
               _buildInput('Meta Açıklama (Description)', _seoDescController, maxLines: 2),
            ]),
            const SizedBox(height: 24),

            // 5. Switches / Operations
            _buildSection(context, 'Operasyonel', LucideIcons.settings, [
              SwitchListTile(
                title: const Text('Bakım Modu'),
                subtitle: const Text('Mağazayı geçici olarak kapatır'),
                value: _store!.maintenanceMode,
                onChanged: (val) {
                   setState(() {
                     _updateSingleField('maintenance_mode', val);
                     _store = Store(
                       id: _store!.id, name: _store!.name, domain: _store!.domain, 
                       maintenanceMode: val,
                       socialMedia: _store!.socialMedia, contactInfo: _store!.contactInfo, seoSettings: _store!.seoSettings, workingHours: _store!.workingHours,
                       minOrderAmount: _store!.minOrderAmount, maxItemsPerOrder: _store!.maxItemsPerOrder, logoUrl: _store!.logoUrl, integrations: _store!.integrations,
                     );
                   });
                },
              ),
              const Divider(),
              _buildNumberInput('Minimum Sipariş Tutarı', _store!.minOrderAmount.toString(), (val) {
                 final v = double.tryParse(val) ?? 0.0;
                 _updateSingleField('min_order_amount', v);
              }),
            ]),
            const SizedBox(height: 24),

            // 6. Integrations
            _buildSection(context, 'Entegrasyonlar & API', LucideIcons.webhook, [
               const Text('Bu anahtarlar yalnızca mağaza yöneticisi tarafından görülmelidir.', style: TextStyle(fontSize: 12, color: Colors.orange)),
               const SizedBox(height: 16),
               
               // OneSignal
               const Text('OneSignal (Bildirim)', style: TextStyle(fontWeight: FontWeight.bold)),
               const SizedBox(height: 8),
               _buildInput('OneSignal App ID', _onesignalAppIdController, hint: 'Dosya ayarlarından alınır'),
               _buildInput('OneSignal REST API Key', _onesignalApiKeyController, obscureText: true, hint: 'Gizli Anahtar'),
               
               const Divider(height: 32),

               // Resend
               const Text('Resend (E-posta)', style: TextStyle(fontWeight: FontWeight.bold)),
               const SizedBox(height: 8),
               _buildInput('Resend API Key', _resendApiKeyController, obscureText: true, hint: 're_123...'),

               const Divider(height: 32),

               // Cloudflare
               const Text('Cloudflare R2 (Depolama)', style: TextStyle(fontWeight: FontWeight.bold)),
               const SizedBox(height: 8),
               _buildInput('R2 Public Bucket URL', _r2PublicUrlController, hint: 'https://pub-xxxx.r2.dev'),
            ]),
            
            const SizedBox(height: 80), // Space for fab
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
              Icon(icon, size: 20, color: AppColors.primary),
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

  Widget _buildInput(String label, TextEditingController controller, {IconData? icon, bool readOnly = false, String? hint, int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: controller,
        readOnly: readOnly,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixIcon: icon != null ? Icon(icon, size: 18) : null,
          border: const OutlineInputBorder(),
          filled: readOnly,
          fillColor: readOnly ? Colors.grey.withOpacity(0.1) : null,
        ),
      ),
    );
  }

  Widget _buildNumberInput(String label, String value, Function(String) onSubmitted) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      child: Row(
        children: [
          Expanded(child: Text(label, style: const TextStyle(fontWeight: FontWeight.w500))),
          SizedBox(
            width: 120,
            child: TextField(
              controller: TextEditingController(text: value),
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(isDense: true, border: OutlineInputBorder()),
              onSubmitted: onSubmitted,
            ),
          ),
        ],
      ),
    );
  }
}

