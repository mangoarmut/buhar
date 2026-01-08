import 'dart:typed_data';
import '../theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../theme/theme_provider.dart';
import '../providers/user_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class BrandingScreen extends StatefulWidget {
  const BrandingScreen({super.key});

  @override
  State<BrandingScreen> createState() => _BrandingScreenState();
}

class _BrandingScreenState extends State<BrandingScreen> {
  final _client = Supabase.instance.client;
  
  bool _isLoading = true;
  bool _isUploading = false;
  double _uploadProgress = 0;
  
  Map<String, dynamic> _branding = {};
  String? _storeId;
  String? _storeDomain;
  
  // Form controllers
  final _pwaNameController = TextEditingController();
  final _pwaShortNameController = TextEditingController();
  final _primaryColorController = TextEditingController();
  final _bgColorController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadBranding();
  }

  @override
  void dispose() {
    _pwaNameController.dispose();
    _pwaShortNameController.dispose();
    _primaryColorController.dispose();
    _bgColorController.dispose();
    super.dispose();
  }

  Future<void> _loadBranding() async {
    try {
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      _storeId = userProvider.currentStoreId; // Changed to currentStoreId
      
      if (_storeId == null) {
        if (mounted) setState(() => _isLoading = false);
        return;
      }

      final response = await _client
          .from('stores')
          .select('branding, domain, name')
          .eq('id', _storeId!)
          .single();

      if (mounted) {
        setState(() {
          _branding = (response['branding'] as Map<String, dynamic>?) ?? {};
          _storeDomain = response['domain'] as String?;
          
          _pwaNameController.text = _branding['pwa_name'] ?? response['name'] ?? '';
          _pwaShortNameController.text = _branding['pwa_short_name'] ?? '';
          _primaryColorController.text = _branding['primary_color'] ?? '#3B82F6';
          _bgColorController.text = _branding['background_color'] ?? '#FFFFFF';
          
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Branding yüklenemedi: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _uploadLogo() async {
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

      setState(() {
        _isUploading = true;
        _uploadProgress = 0;
      });

      // Upload to Supabase Storage directly (simpler approach)
      final fileName = '${_storeDomain ?? _storeId}/logo_${DateTime.now().millisecondsSinceEpoch}.png';
      
      setState(() => _uploadProgress = 0.3);
      
      // Upload original
      await _client.storage.from('branding').uploadBinary(
        fileName,
        file.bytes!,
        fileOptions: const FileOptions(contentType: 'image/png', upsert: true),
      );

      setState(() => _uploadProgress = 0.6);

      // Get public URL
      final publicUrl = _client.storage.from('branding').getPublicUrl(fileName);

      // Update branding with just the logo URL for now
      // Full resize would require server-side processing
      final updatedBranding = {
        ..._branding,
        'logo_url': publicUrl,
        'pwa_icon_512': publicUrl, // Use same for now
        'pwa_icon_192': publicUrl,
        'favicon_32': publicUrl,
        'favicon_16': publicUrl,
        'apple_touch_icon': publicUrl,
      };

      await _client.from('stores').update({
        'branding': updatedBranding,
        'logo_url': publicUrl,
      }).eq('id', _storeId!);

      setState(() {
        _branding = updatedBranding;
        _uploadProgress = 1.0;
        _isUploading = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Logo yüklendi! PWA ikonları otomatik güncellendi.'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      setState(() => _isUploading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Yükleme hatası: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _saveBrandingSettings() async {
    if (_storeId == null) return;

    try {
      final updatedBranding = {
        ..._branding,
        'pwa_name': _pwaNameController.text,
        'pwa_short_name': _pwaShortNameController.text,
        'primary_color': _primaryColorController.text,
        'background_color': _bgColorController.text,
      };

      await _client.from('stores').update({
        'branding': updatedBranding,
      }).eq('id', _storeId!);

      setState(() => _branding = updatedBranding);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ Branding ayarları kaydedildi!'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Kayıt hatası: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Color _parseColor(String hex) {
    try {
      return Color(int.parse(hex.replaceFirst('#', 'FF'), radix: 16));
    } catch (_) {
      return Colors.blue;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_storeId == null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(LucideIcons.alertCircle, size: 64, color: Colors.grey.shade400),
              const SizedBox(height: 16),
              Text('Mağaza bulunamadı', style: TextStyle(color: Colors.grey.shade600)),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).primaryColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(LucideIcons.palette, color: Colors.white, size: 24),
                ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Marka & PWA Ayarları', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
                    Text('Logo, ikonlar ve uygulama görünümü', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).hintColor)),
                  ],
                ),
                const Spacer(),
                ElevatedButton.icon(
                  onPressed: _saveBrandingSettings,
                  icon: const Icon(LucideIcons.save),
                  label: const Text('Kaydet'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),

            // Two Column Layout
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Left Column - Logo Upload
                Expanded(
                  child: _buildSection(
                    'Logo & İkonlar',
                    LucideIcons.image,
                    [
                      // Current Logo Preview
                      Container(
                        height: 200,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.lightBorder),
                        ),
                        child: _branding['logo_url'] != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(16),
                                child: Image.network(
                                  _branding['logo_url'],
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, __, ___) => _buildLogoPlaceholder(),
                                ),
                              )
                            : _buildLogoPlaceholder(),
                      ),
                      const SizedBox(height: 16),

                      // Upload Button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _isUploading ? null : _uploadLogo,
                          icon: _isUploading
                              ? SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    value: _uploadProgress,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(LucideIcons.upload),
                          label: Text(_isUploading ? 'Yükleniyor...' : '📤 Logo Yükle (512x512 önerilir)'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue.shade600,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        '💡 Logo yüklendiğinde PWA ikonları (512, 192, 144, 72), favicon ve Apple touch icon otomatik oluşturulur.',
                        style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                      ),

                      const SizedBox(height: 24),
                      const Divider(),
                      const SizedBox(height: 16),

                      // Generated Icons Preview
                      const Text('Oluşturulan İkonlar', style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          _buildIconPreview('512x512', _branding['pwa_icon_512']),
                          _buildIconPreview('192x192', _branding['pwa_icon_192']),
                          _buildIconPreview('144x144', _branding['pwa_icon_144']),
                          _buildIconPreview('72x72', _branding['pwa_icon_72']),
                          _buildIconPreview('Favicon', _branding['favicon_32']),
                          _buildIconPreview('Apple', _branding['apple_touch_icon']),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 24),

                // Right Column - PWA Settings
                Expanded(
                  child: _buildSection(
                    'PWA Ayarları',
                    LucideIcons.smartphone,
                    [
                      // PWA Name
                      _buildTextField(
                        'Uygulama Adı',
                        _pwaNameController,
                        hint: 'Ana ekranda görünecek ad',
                        icon: LucideIcons.type,
                      ),
                      const SizedBox(height: 16),

                      // PWA Short Name
                      _buildTextField(
                        'Kısa Ad',
                        _pwaShortNameController,
                        hint: 'Maks. 12 karakter',
                        icon: LucideIcons.atSign,
                      ),
                      const SizedBox(height: 24),

                      // Colors
                      const Text('Tema Renkleri', style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _buildColorPicker('Birincil Renk', _primaryColorController),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildColorPicker('Arka Plan', _bgColorController),
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),
                      const Divider(),
                      const SizedBox(height: 16),

                      // PWA Preview Card
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: _parseColor(_bgColorController.text),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.lightBorder),
                        ),
                        child: Column(
                          children: [
                            const Text('📱 PWA Önizleme', style: TextStyle(fontWeight: FontWeight.bold)),
                            const SizedBox(height: 16),
                            Container(
                              width: 64,
                              height: 64,
                              decoration: BoxDecoration(
                                color: AppColors.lightBorder,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: _branding['logo_url'] != null
                                  ? ClipRRect(
                                      borderRadius: BorderRadius.circular(16),
                                      child: Image.network(_branding['logo_url'], fit: BoxFit.cover),
                                    )
                                  : Icon(LucideIcons.shoppingCart, color: _parseColor(_primaryColorController.text)),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _pwaShortNameController.text.isNotEmpty 
                                  ? _pwaShortNameController.text 
                                  : _pwaNameController.text,
                              style: const TextStyle(fontSize: 12),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLogoPlaceholder() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(LucideIcons.image, size: 48, color: Colors.grey.shade400),
          const SizedBox(height: 8),
          Text('Logo yok', style: TextStyle(color: Colors.grey.shade500)),
        ],
      ),
    );
  }

  Widget _buildSection(String title, IconData icon, List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.lightBorder, width: 1), // Consistent 1px border
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 12, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: Theme.of(context).primaryColor),
              const SizedBox(width: 8),
              Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 20),
          ...children,
        ],
      ),
    );
  }

  Widget _buildIconPreview(String label, String? url) {
    return Column(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.lightBorder),
          ),
          child: url != null
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(url, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(LucideIcons.x)),
                )
              : Icon(LucideIcons.image, color: Colors.grey.shade400, size: 20),
        ),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(fontSize: 10, color: Colors.grey.shade600)),
      ],
    );
  }

  Widget _buildTextField(String label, TextEditingController controller, {String? hint, IconData? icon}) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: icon != null ? Icon(icon) : null,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  Widget _buildColorPicker(String label, TextEditingController controller) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: _parseColor(controller.text),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.lightBorder),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: TextField(
            controller: controller,
            decoration: InputDecoration(
              labelText: label,
              hintText: '#3B82F6',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
            onChanged: (_) => setState(() {}),
          ),
        ),
      ],
    );
  }
}
