import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../theme/theme_provider.dart';
import '../providers/user_provider.dart';
import '../repositories/repositories.dart';
import '../models/models.dart';
import '../models/store.dart';
import '../widgets/markdown_editor.dart';
import '../widgets/common_image_picker.dart'; // NEW
import '../services/image_upload_service.dart'; // NEW
import 'package:supabase_flutter/supabase_flutter.dart'; // Direct DB access for FAQs

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _settingsRepo = StoreSettingsRepository();
  final _imageUploadService = ImageUploadService(apiBaseUrl: 'https://hlwlikit.com'); // Fix: Add required param
  bool _isLoading = true;
  Store? _store;

  // Controllers
  final _nameController = TextEditingController();
  final _domainController = TextEditingController(); // Read only usually
  final _logoController = TextEditingController();
  final _logoLargeController = TextEditingController(); // New field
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

  // Integrations (simplified - platform manages push & storage)
  final _googleAnalyticsIdController = TextEditingController();
  final _googleSearchConsoleController = TextEditingController();


  // Legal Policies
  final _policyPrivacyController = TextEditingController();
  final _policyTermsController = TextEditingController();
  final _policyCancellationController = TextEditingController();

  // Shipping Settings (NEW)
  final _freeShippingThresholdController = TextEditingController(text: '500');
  final _defaultShippingCostController = TextEditingController(text: '49.90');
  final _codFeeController = TextEditingController(text: '10');

  // Payment Settings (NEW) 
  final _bankNameController = TextEditingController();
  final _bankAccountHolderController = TextEditingController();
  final _bankIbanController = TextEditingController();

  // Checkout Settings (NEW)
  bool _allowGuestCheckout = true;
  
  // Courier Service Settings (NEW)
  bool _courierServiceEnabled = false;
  List<Map<String, dynamic>> _courierRegions = [];
  
  // Payment at Door Settings (NEW - Separate options)
  bool _codCashEnabled = true; // Kapıda Nakit Ödeme
  final _codCashFeeController = TextEditingController(text: '10'); // Sabit ücret
  bool _codPosEnabled = false; // Kapıda Kredi Kartı (POS)
  
  // R2 Image Optimization
  bool _r2ImagesUnoptimized = true; // Default: Skip Vercel optimization for R2 images
  final _codPosCommissionController = TextEditingController(text: '3'); // Yüzde komisyon

  // Theme Engine
  bool _useCustomColor = false;
  final _themePrimaryColorController = TextEditingController(text: '#F97316');
  bool _themeMobileGrid = true;
  bool _themeShowCartBtn = true;

  // content
  List<Map<String, dynamic>> _faqs = [];
  List<Map<String, dynamic>> _heroFeatures = [];

  // Hero Content (NEW)
  final _heroTitleController = TextEditingController(text: 'Kaliteli Vape Ürünleri İçin Doğru Adres');
  final _heroSubtitleController = TextEditingController(text: 'En popüler markalar, premium likitler ve güvenilir hizmet.');
  final _heroBadgeController = TextEditingController(text: 'Premium Vaping Deneyimi');
  final _heroImageController = TextEditingController();



  

  String _themeHeaderStyle = 'default';
  bool _themeShowHero = true;
  String _themeCategoryMode = 'grid'; 
  int _themeCategoryLimit = 8; // NEW: How many categories to show
  final _themeCategoryTitleController = TextEditingController(text: 'Popüler Kategoriler');
  String _baseTheme = 'halloween';

  
  // Predefined Brand Colors
  final List<Map<String, String>> _brandColors = [
    {'name': 'HLW Turuncu', 'color': '#F97316'},
    {'name': 'Okyanus Mavisi', 'color': '#0EA5E9'},
    {'name': 'Zümrüt Yeşili', 'color': '#10B981'},
    {'name': 'Kraliyet Moru', 'color': '#8B5CF6'},
    {'name': 'Kızıl Ötesi', 'color': '#EF4444'},
    {'name': 'Sıcak Pembe', 'color': '#EC4899'},
    {'name': 'Kehribar', 'color': '#F59E0B'},
    {'name': 'Slate', 'color': '#64748B'},
    {'name': 'Siyah (Zarif)', 'color': '#18181B'},
  ];

  @override
  void initState() {
    super.initState();
    _themePrimaryColorController.addListener(() {
      if (_useCustomColor && _themePrimaryColorController.text.length >= 6) {
        final color = ThemeProvider.parseColor(_themePrimaryColorController.text);
        Provider.of<ThemeProvider>(context, listen: false).setPrimaryColor(color);
      }
    }); 
    _loadSettings();
    _loadCategories();
  }
  
  IconData _getIcon(String name) {
    switch (name) {
      case 'star': return LucideIcons.star;
      case 'shield': return LucideIcons.shield;
      case 'truck': return LucideIcons.truck;
      case 'zap': return LucideIcons.zap;
      case 'heart': return LucideIcons.heart;
      case 'gift': return LucideIcons.gift;
      default: return LucideIcons.star;
    }
  }

  // ============== HOMEPAGE SECTIONS EDITOR (NEW) =================
  final _categoryRepo = CategoryRepository();
  List<Category> _availableCategories = [];
  List<Map<String, dynamic>> _homepageSections = [];

  Future<void> _loadCategories() async {
     try {
       final cats = await _categoryRepo.getCategories(pageSize: 100);
       if (mounted) setState(() => _availableCategories = cats);
     } catch (e) {
       print('Error loading categories: $e');
     }
  }

  void _addHomepageSection() {
    String type = 'featured';
    final titleController = TextEditingController(text: 'Başlık');
    String? selectedCategoryId;
    
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setStateDialog) => AlertDialog(
          title: const Text('Yeni Bölüm Ekle'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
               DropdownButtonFormField<String>(
                 value: type,
                 decoration: const InputDecoration(labelText: 'Bölüm Tipi'),
                 items: const [
                   DropdownMenuItem(value: 'featured', child: Text('Öne Çıkan Ürünler')),
                   DropdownMenuItem(value: 'newest', child: Text('Yeni Gelenler')),
                   DropdownMenuItem(value: 'bestseller', child: Text('En Çok Satanlar')),
                   DropdownMenuItem(value: 'category', child: Text('Kategori Bazlı')),
                 ],
                 onChanged: (val) => setStateDialog(() => type = val!),
               ),
               const SizedBox(height: 16),
               TextField(
                 controller: titleController,
                 decoration: const InputDecoration(labelText: 'Bölüm Başlığı'),
               ),
               if (type == 'category') ...[
                 const SizedBox(height: 16),
                 DropdownButtonFormField<String>(
                   value: selectedCategoryId,
                   decoration: const InputDecoration(labelText: 'Kategori Seçin'),
                   items: _availableCategories.map((c) => DropdownMenuItem(
                     value: c.slug, // Use slug for frontend linking
                     child: Text(c.name),
                   )).toList(),
                   onChanged: (val) => setStateDialog(() => selectedCategoryId = val),
                 ),
               ]
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('İptal'),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _homepageSections.add({
                    'id': DateTime.now().millisecondsSinceEpoch.toString(), // Unique ID
                    'type': type,
                    'title': titleController.text,
                    'data': type == 'category' ? selectedCategoryId : null,
                  });
                });
                Navigator.pop(ctx);
              },
              child: const Text('Ekle'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHomepageSectionsEditor() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Ana Sayfa Bölümleri', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ElevatedButton.icon(
              onPressed: _addHomepageSection, 
              icon: const Icon(LucideIcons.plus, size: 16),
              label: const Text('Bölüm Ekle'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        const Text('Sıralamayı değiştirmek için sürükleyip bırakın.', style: TextStyle(fontSize: 12, color: Colors.grey)),
        const SizedBox(height: 16),
        ReorderableListView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          onReorder: (oldIndex, newIndex) {
            setState(() {
              if (oldIndex < newIndex) {
                newIndex -= 1;
              }
              final item = _homepageSections.removeAt(oldIndex);
              _homepageSections.insert(newIndex, item);
            });
          },
          children: [
            for (int i = 0; i < _homepageSections.length; i++)
               Card(
                 key: ValueKey(_homepageSections[i]['id'] ?? i), // Ensure key
                 margin: const EdgeInsets.only(bottom: 8),
                 child: ListTile(
                   leading: const Icon(LucideIcons.layout, color: Colors.grey),
                   title: Text(_homepageSections[i]['title'] ?? 'İsimsiz'),
                   subtitle: Text('Tip: ${_homepageSections[i]['type']} ${_homepageSections[i]['data'] != null ? '(${_homepageSections[i]['data']})' : ''}'),
                   trailing: Row(
                     mainAxisSize: MainAxisSize.min,
                     children: [
                       IconButton(
                         icon: const Icon(LucideIcons.pencil, size: 18, color: Colors.blue),
                         onPressed: () => _editHomepageSection(i),
                       ),
                       IconButton(
                         icon: const Icon(LucideIcons.trash2, size: 18, color: Colors.red),
                         onPressed: () {
                            setState(() => _homepageSections.removeAt(i));
                         },
                       ),
                     ],
                   ),
                 ),
               )
          ],
        ),
      ],
    );
  }

  void _editHomepageSection(int index) {
    if (index < 0 || index >= _homepageSections.length) return;
    
    final section = _homepageSections[index];
    String type = section['type'] ?? 'featured';
    final titleController = TextEditingController(text: section['title'] ?? '');
    String? selectedCategoryId = section['data'];
    
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setStateDialog) => AlertDialog(
          title: const Text('Bölümü Düzenle'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
               DropdownButtonFormField<String>(
                 value: type,
                 decoration: const InputDecoration(labelText: 'Bölüm Tipi'),
                 items: const [
                   DropdownMenuItem(value: 'featured', child: Text('Öne Çıkan Ürünler')),
                   DropdownMenuItem(value: 'newest', child: Text('Yeni Gelenler')),
                   DropdownMenuItem(value: 'bestseller', child: Text('En Çok Satanlar')),
                   DropdownMenuItem(value: 'category', child: Text('Kategori Bazlı')),
                 ],
                 onChanged: (val) => setStateDialog(() => type = val!),
               ),
               const SizedBox(height: 16),
               TextField(
                 controller: titleController,
                 decoration: const InputDecoration(labelText: 'Bölüm Başlığı'),
               ),
               if (type == 'category') ...[
                 const SizedBox(height: 16),
                 DropdownButtonFormField<String>(
                   value: selectedCategoryId,
                   decoration: const InputDecoration(labelText: 'Kategori Seçin'),
                   items: _availableCategories.map((c) => DropdownMenuItem(
                     value: c.slug, 
                     child: Text(c.name),
                   )).toList(),
                   onChanged: (val) => setStateDialog(() => selectedCategoryId = val),
                 ),
               ]
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('İptal'),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _homepageSections[index] = {
                    'id': section['id'], // Keep ID
                    'type': type,
                    'title': titleController.text,
                    'data': type == 'category' ? selectedCategoryId : null,
                  };
                });
                Navigator.pop(ctx);
              },
              child: const Text('Kaydet'),
            ),
          ],
        ),
      ),
    );
  }
  
  Color _parseColor(String hex) {
    hex = hex.replaceAll('#', '');
    if (hex.length == 6) {
      hex = 'FF' + hex;
    }
    try {
      return Color(int.parse('0x$hex'));
    } catch (e) {
      return Colors.transparent;
    }
  }

  void _addCourierRegion() {
    final cityController = TextEditingController();
    final feeController = TextEditingController(text: '0');
    final minOrderController = TextEditingController(text: '100');
    
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Kurye Bölgesi Ekle'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: cityController,
              decoration: const InputDecoration(
                labelText: 'Bölge / Şehir',
                border: OutlineInputBorder(),
                helperText: 'Örn: İstanbul, Kadıköy, Anadolu Yakası',
              ),
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: feeController,
              decoration: const InputDecoration(
                labelText: 'Kurye Ücreti (₺)',
                border: OutlineInputBorder(),
                helperText: '0 = Ücretsiz',
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: minOrderController,
              decoration: const InputDecoration(
                labelText: 'Minimum Sipariş (₺)',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('İptal'),
          ),
          ElevatedButton(
            onPressed: () {
              if (cityController.text.isNotEmpty) {
                setState(() {
                  _courierRegions.add({
                    'city': cityController.text,
                    'fee': double.tryParse(feeController.text) ?? 0,
                    'min_order': double.tryParse(minOrderController.text) ?? 100,
                  });
                });
                Navigator.pop(ctx);
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            child: const Text('Ekle'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _domainController.dispose();
    _logoController.dispose();
    _logoLargeController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _seoTitleController.dispose();
    _seoDescController.dispose();
    _facebookController.dispose();
    _instagramController.dispose();
    _twitterController.dispose();
    _youtubeController.dispose();
    _googleAnalyticsIdController.dispose();
    _googleSearchConsoleController.dispose();
    _themePrimaryColorController.dispose();
    _themeCategoryTitleController.dispose();
    super.dispose();
  }

  Future<void> _loadSettings() async {
    try {
      final store = await _settingsRepo.getStoreSettings(
        storeId: Provider.of<UserProvider>(context, listen: false).currentStoreId
      );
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

          // Integrations (simplified - only Google Analytics & SEO)
          _googleAnalyticsIdController.text = store.integrations['google_analytics_id'] ?? '';
          _googleSearchConsoleController.text = store.integrations['google_search_console_code'] ?? '';
          _r2ImagesUnoptimized = store.integrations['r2_images_unoptimized'] ?? true;

          // Legal Policies
          _policyPrivacyController.text = store.policyPrivacy ?? '';
          _policyTermsController.text = store.policyTerms ?? '';
          _policyCancellationController.text = store.policyCancellation ?? '';
          
          // Theme Config Loads
          if (store.themeConfig.isNotEmpty) {
             final colors = store.themeConfig['colors'] ?? {};
             if (colors['primary'] != null && colors['primary'].toString().isNotEmpty) {
               _themePrimaryColorController.text = colors['primary'];
               _useCustomColor = true;
               // Sync Provider
               Future.microtask(() {
                 if (mounted) {
                   final color = ThemeProvider.parseColor(colors['primary']);
                   Provider.of<ThemeProvider>(context, listen: false).setPrimaryColor(color);
                 }
               });
             } else {
               _useCustomColor = false;
             }
             
             final mobile = store.themeConfig['mobile'] ?? {};
             _themeMobileGrid = mobile['grid_columns'] == 2;
             _themeShowCartBtn = mobile['show_cart_button'] ?? true;
             
             final layout = store.themeConfig['layout'] ?? {};
             _themeHeaderStyle = layout['header_style'] ?? 'default';
             _logoLargeController.text = layout['large_logo'] ?? '';
             
             final homepage = store.themeConfig['homepage'] ?? {};
             _themeShowHero = homepage['show_hero'] ?? true;
             
             // Hero Content (NEW)
             final heroContent = homepage['hero'] ?? {};
             _heroTitleController.text = heroContent['title'] ?? 'Kaliteli Vape Ürünleri İçin Doğru Adres';
             _heroSubtitleController.text = heroContent['subtitle'] ?? 'En popüler markalar, premium likitler ve güvenilir hizmet.';
             _heroBadgeController.text = heroContent['badge'] ?? 'Premium Vaping Deneyimi';
             _heroImageController.text = heroContent['image'] ?? '';
             
             final catSection = homepage['category_section'] ?? {};
             _themeCategoryMode = catSection['mode'] ?? 'grid';
             _themeCategoryLimit = catSection['limit'] ?? 8;
             _themeCategoryTitleController.text = catSection['title'] ?? 'Popüler Kategoriler';

             _baseTheme = store.themeConfig['base_theme'] ?? 'halloween';
             
             // Load Sections
             if (homepage['sections'] != null) {
               _homepageSections = List<Map<String, dynamic>>.from(homepage['sections']);
             }


          }


          // Load Shipping Settings (NEW)
          if (store.shippingSettings.isNotEmpty) {
            _freeShippingThresholdController.text = (store.shippingSettings['free_shipping_threshold'] ?? 500).toString();
            _defaultShippingCostController.text = (store.shippingSettings['default_shipping_cost'] ?? 49.90).toString();
            _codFeeController.text = (store.shippingSettings['cod_fee'] ?? 10).toString();
          }

          // Load Payment Settings (NEW)
          if (store.paymentSettings.isNotEmpty) {
            final bankAccounts = store.paymentSettings['bank_accounts'] as List? ?? [];
            if (bankAccounts.isNotEmpty) {
              final defaultBank = bankAccounts.first;
              _bankNameController.text = defaultBank['bank_name'] ?? '';
              _bankAccountHolderController.text = defaultBank['account_holder'] ?? '';
              _bankIbanController.text = defaultBank['iban'] ?? '';
            }
          }

          // Load Checkout Settings (NEW)
          final checkoutSettings = store.themeConfig['checkout_settings'] ?? {};
          _allowGuestCheckout = checkoutSettings['allow_guest_checkout'] ?? true;
          
          // Load Courier Service Settings (NEW)
          final courierSettings = store.shippingSettings['courier_service'] ?? {};
          _courierServiceEnabled = courierSettings['enabled'] ?? false;
          _courierRegions = List<Map<String, dynamic>>.from(courierSettings['regions'] ?? []);
          
          // Load COD Payment Settings (NEW - Cash & POS)
          _codCashEnabled = store.paymentSettings['cod_cash_enabled'] ?? true;
          _codCashFeeController.text = (store.paymentSettings['cod_cash_fee'] ?? 10).toString();
          _codPosEnabled = store.paymentSettings['cod_pos_enabled'] ?? false;
          _codPosCommissionController.text = (store.paymentSettings['cod_pos_commission'] ?? 3).toString();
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
        // Platform-managed: onesignal, resend, r2 keys are removed
        'google_analytics_id': _googleAnalyticsIdController.text,
        'google_search_console_code': _googleSearchConsoleController.text,
        'r2_images_unoptimized': _r2ImagesUnoptimized,
      },
      'theme_config': {
        'colors': {
          'primary': _useCustomColor ? _themePrimaryColorController.text : null,
        },
        'base_theme': _baseTheme,
        'mobile': {
          'grid_columns': _themeMobileGrid ? 2 : 1,
          'show_cart_button': _themeShowCartBtn,
        },
        'layout': {
          'header_style': _themeHeaderStyle,
          'large_logo': _logoLargeController.text,
        },
        'homepage': {
          'show_hero': _themeShowHero,
          'hero': {
            'title': _heroTitleController.text,
            'subtitle': _heroSubtitleController.text,
            'badge': _heroBadgeController.text,
            'image': _heroImageController.text,
          },
          'category_section': {
            'mode': _themeCategoryMode,
            'limit': _themeCategoryLimit,
            'title': _themeCategoryTitleController.text,
          },
          'features': _heroFeatures,
          'sections': _homepageSections, // SAVE SECTIONS

        },
        // Checkout Settings (NEW)
        'checkout_settings': {
          'allow_guest_checkout': _allowGuestCheckout,
        },

      },
      // Shipping Settings (NEW)
      'shipping_settings': {
        'free_shipping_threshold': double.tryParse(_freeShippingThresholdController.text) ?? 500,
        'default_shipping_cost': double.tryParse(_defaultShippingCostController.text) ?? 49.90,
        'cod_fee': double.tryParse(_codFeeController.text) ?? 10,
        // Courier Service (NEW)
        'courier_service': {
          'enabled': _courierServiceEnabled,
          'regions': _courierRegions,
        },
      },
      // Payment Settings (NEW)
      'payment_settings': {
        'bank_transfer_enabled': true,
        // COD Cash
        'cod_cash_enabled': _codCashEnabled,
        'cod_cash_fee': double.tryParse(_codCashFeeController.text) ?? 10,
        // COD POS
        'cod_pos_enabled': _codPosEnabled,
        'cod_pos_commission': double.tryParse(_codPosCommissionController.text) ?? 3,
        'bank_accounts': [
          {
            'bank_name': _bankNameController.text,
            'account_holder': _bankAccountHolderController.text,
            'iban': _bankIbanController.text,
            'is_default': true,
          }
        ],
      },
      'policy_privacy': _policyPrivacyController.text,
      'policy_terms': _policyTermsController.text,
      'policy_cancellation': _policyCancellationController.text,
      // Note: limits and maintenance mode handled by specific switches/inputs instantly
    };


    try {
      await _settingsRepo.updateStoreSettings(_store!.id, updates);
        if (mounted) {
          await _saveFaqs(); // Save FAQs specifically
          
          // ======= ON-DEMAND REVALIDATION =======
          // Trigger Next.js cache invalidation so frontend gets new data immediately
          try {
            final revalidateUrl = 'https://hlwlikit.com/api/revalidate';
            await Supabase.instance.client.functions.invoke('edge-proxy', body: {
              'url': revalidateUrl,
              'method': 'POST',
              'body': {
                'tags': ['store-settings', 'all'],
                'secret': 'hlwlikit-revalidate-secret-2024',
              }
            });
          } catch (revalidateError) {
            // Non-blocking: settings saved successfully even if revalidation fails
          }
          
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Tüm ayarlar kaydedildi ve site güncellendi ✅'), backgroundColor: Colors.green),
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

    return DefaultTabController(
      length: 5, // Now 5 tabs
      child: Scaffold(
        appBar: AppBar(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('MAĞAZA AYARLARI', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.primary, letterSpacing: 0.5)),
              Text(_store!.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ],
          ),
          bottom: const TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: 'Genel'),
              Tab(text: 'Görünüm'),
              Tab(text: 'İçerik'), // New Tab
              Tab(text: 'Sistem & API'),
              Tab(text: 'Yasal'),
            ],
          ),
          actions: [
             Padding(
               padding: const EdgeInsets.only(right: 16),
               child: IconButton(
                 onPressed: _saveAll,
                 icon: const Icon(LucideIcons.save),
                 tooltip: 'Kaydet',
               ),
             )
          ],
        ),
        body: TabBarView(
          children: [
            // TAB 1: GENEL (Basic, Contact, Kargo, IBAN, Social, SEO)
            SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                   _buildSection(context, 'Temel Bilgiler', LucideIcons.store, [
                      _buildInput('Mağaza Adı (Site Başlığı)', _nameController),
                      _buildInput('Domain (Salt Okunur)', _domainController, readOnly: true),
                      
                      // LOGO UPLOAD
                      const SizedBox(height: 16),
                      const Text('Mağaza Logosu', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      const SizedBox(height: 8),
                      CommonImagePicker(
                        initialImageUrl: _logoController.text.isNotEmpty ? _logoController.text : null,
                        uploadPath: 'store_content/logo',
                        width: 180, // Smaller Fixed Size
                        height: 180, // Square
                        fit: BoxFit.contain, // Don't crop logo
                        label: 'Logo Seç',
                        onImagePicked: (file) async {},
                        onUploadComplete: (url) {
                          setState(() {
                             _logoController.text = url;
                          });
                        },
                      ),
                       // Helper text for URL (optional, maybe hidden or tiny)
                      if (_logoController.text.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(_logoController.text, style: const TextStyle(fontSize: 10, color: Colors.grey)),
                        ),
                   ]),
                   const SizedBox(height: 24),
                   _buildSection(context, 'İletişim', LucideIcons.phone, [
                      _buildInput('Telefon', _phoneController, icon: LucideIcons.phone),
                      _buildInput('E-posta (İletişim)', _emailController, icon: LucideIcons.mail),
                      _buildInput('Adres', _addressController, icon: LucideIcons.mapPin, maxLines: 2),
                   ]),
                   const SizedBox(height: 24),
                   
                   // =================== KARGO AYARLARI (MOVED TO TOP) ===================
                   _buildHighlightedSection(context, 'Kargo Ayarları', LucideIcons.truck, Colors.blue, [
                      Row(
                        children: [
                          Expanded(
                            child: _buildNumberCard('Ücretsiz Kargo', _freeShippingThresholdController, '₺', 'Bu tutarın üzerinde ücretsiz kargo'),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildNumberCard('Kargo Ücreti', _defaultShippingCostController, '₺', 'Standart kargo ücreti'),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildNumberCard('Kapıda Ödeme', _codFeeController, '₺', 'Ekstra ücret'),
                          ),
                        ],
                      ),
                   ]),
                   const SizedBox(height: 24),
                   
                   // =================== CHECKOUT AYARLARI (NEW) ===================
                   _buildHighlightedSection(context, 'Checkout & Ödeme Ayarları', LucideIcons.shoppingCart, Theme.of(context).primaryColor, [
                      SwitchListTile(
                        title: const Text('Misafir Checkout İzin Ver', style: TextStyle(fontWeight: FontWeight.w500)),
                        subtitle: const Text('Giriş yapmadan alışveriş yapılabilsin', style: TextStyle(color: Colors.grey, fontSize: 12)),
                        value: _allowGuestCheckout,
                        activeColor: Theme.of(context).primaryColor,
                        onChanged: (val) => setState(() => _allowGuestCheckout = val),
                      ),
                      const Divider(),
                      const Text('Kapıda Ödeme Seçenekleri', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 12),
                      // Cash COD
                      Row(
                        children: [
                          Expanded(
                            child: SwitchListTile(
                              title: const Text('💵 Kapıda Nakit', style: TextStyle(fontWeight: FontWeight.w500)),
                              subtitle: const Text('Kurye/Kargo\'ya nakit ödeme', style: TextStyle(color: Colors.grey, fontSize: 12)),
                              value: _codCashEnabled,
                              activeColor: Colors.green,
                              onChanged: (val) => setState(() => _codCashEnabled = val),
                            ),
                          ),
                          if (_codCashEnabled)
                            SizedBox(
                              width: 120,
                              child: TextField(
                                controller: _codCashFeeController,
                                decoration: const InputDecoration(
                                  labelText: 'Ücret (₺)',
                                  border: OutlineInputBorder(),
                                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                ),
                                keyboardType: TextInputType.number,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      // POS COD
                      Row(
                        children: [
                          Expanded(
                            child: SwitchListTile(
                              title: const Text('💳 Kapıda Kredi Kartı (POS)', style: TextStyle(fontWeight: FontWeight.w500)),
                              subtitle: const Text('Kurye/Kargo\'da POS ile ödeme', style: TextStyle(color: Colors.grey, fontSize: 12)),
                              value: _codPosEnabled,
                              activeColor: Colors.blue,
                              onChanged: (val) => setState(() => _codPosEnabled = val),
                            ),
                          ),
                          if (_codPosEnabled)
                            SizedBox(
                              width: 120,
                              child: TextField(
                                controller: _codPosCommissionController,
                                decoration: const InputDecoration(
                                  labelText: 'Komisyon (%)',
                                  border: OutlineInputBorder(),
                                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                ),
                                keyboardType: TextInputType.number,
                              ),
                            ),
                        ],
                      ),
                   ]),
                   const SizedBox(height: 24),
                   
                   // =================== MOTORLU KURYE SERVİSİ (NEW) ===================
                   _buildHighlightedSection(context, 'Motorlu Kurye Servisi', LucideIcons.bike, Colors.orange, [
                      SwitchListTile(
                        title: const Text('Kurye Servisi Aktif', style: TextStyle(fontWeight: FontWeight.w500)),
                        subtitle: const Text('Seçilen bölgelerde aynı gün teslim', style: TextStyle(color: Colors.grey, fontSize: 12)),
                        value: _courierServiceEnabled,
                        activeColor: Colors.orange,
                        onChanged: (val) => setState(() => _courierServiceEnabled = val),
                      ),
                      if (_courierServiceEnabled) ...[
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Kurye Bölgeleri', style: TextStyle(fontWeight: FontWeight.w600)),
                            ElevatedButton.icon(
                              onPressed: _addCourierRegion,
                              icon: const Icon(LucideIcons.plus, size: 16),
                              label: const Text('Bölge Ekle'),
                              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        if (_courierRegions.isEmpty)
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.orange.shade200),
                              borderRadius: BorderRadius.circular(8),
                              color: Colors.orange.shade50,
                            ),
                            child: const Row(
                              children: [
                                Icon(LucideIcons.info, color: Colors.orange),
                                SizedBox(width: 12),
                                Expanded(child: Text('Henüz bölge eklenmemiş. "Bölge Ekle" ile başlayın.', style: TextStyle(color: Colors.orange))),
                              ],
                            ),
                          )
                        else
                          ...List.generate(_courierRegions.length, (i) {
                            final region = _courierRegions[i];
                            return Card(
                              margin: const EdgeInsets.only(bottom: 8),
                              child: ListTile(
                                leading: const Icon(LucideIcons.mapPin, color: Colors.orange),
                                title: Text(region['city'] ?? 'Bilinmeyen', style: const TextStyle(fontWeight: FontWeight.w500)),
                                subtitle: Text('Ücret: ${region['fee']}₺ • Min: ${region['min_order']}₺'),
                                trailing: IconButton(
                                  icon: const Icon(LucideIcons.trash2, color: Colors.red),
                                  onPressed: () => setState(() => _courierRegions.removeAt(i)),
                                ),
                              ),
                            );
                          }),
                      ],
                   ]),
                   const SizedBox(height: 24),
                   
                   // =================== BANKA BİLGİLERİ (MOVED TO TOP) ===================
                   _buildHighlightedSection(context, 'Banka / IBAN Bilgileri', LucideIcons.wallet, Colors.green, [
                      const Text('Havale/EFT ödemeleri için gösterilecek banka hesap bilgileri.', style: TextStyle(color: Colors.grey, fontSize: 13)),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(child: _buildInput('Banka Adı', _bankNameController, icon: LucideIcons.building)),
                          const SizedBox(width: 16),
                          Expanded(child: _buildInput('Hesap Sahibi', _bankAccountHolderController, icon: LucideIcons.user)),
                        ],
                      ),
                      _buildInput('IBAN', _bankIbanController, icon: LucideIcons.creditCard, hint: 'TR00 0000 0000 0000 0000 0000 00'),
                   ]),
                   const SizedBox(height: 24),
                   
                   _buildSection(context, 'Sosyal Medya', LucideIcons.share2, [
                      _buildInput('Instagram URL', _instagramController, icon: LucideIcons.instagram),
                      _buildInput('Facebook URL', _facebookController, icon: LucideIcons.facebook),
                      _buildInput('Twitter / X URL', _twitterController, icon: LucideIcons.twitter),
                      _buildInput('YouTube URL', _youtubeController, icon: LucideIcons.youtube),
                   ]),
                   const SizedBox(height: 24),
                   _buildSection(context, 'SEO Ayarları', LucideIcons.search, [
                      _buildInput('Meta Başlık (Title)', _seoTitleController),
                      _buildInput('Meta Açıklama (Description)', _seoDescController, maxLines: 2),
                   ]),
                ],
              ),
            ),


            // TAB 2: GÖRÜNÜM (Theme Engine, Homepage)
            SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                   _buildSection(context, 'Tema Ayarları', LucideIcons.palette, [
                      const Text('Mağazanızın renk ve düzen seçeneklerini özelleştirin.', style: TextStyle(color: Colors.grey)),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        value: _baseTheme,
                        decoration: const InputDecoration(labelText: 'Temel Tema (Base Theme)', border: OutlineInputBorder(), helperText: 'Shadcn UI renk paleti'),
                        items: const [
                          DropdownMenuItem(value: 'halloween', child: Text('Halloween (Varsayılan)')),
                          DropdownMenuItem(value: 'zinc', child: Text('Zinc')),
                          DropdownMenuItem(value: 'slate', child: Text('Slate')),
                          DropdownMenuItem(value: 'stone', child: Text('Stone')),
                          DropdownMenuItem(value: 'gray', child: Text('Gray')),
                          DropdownMenuItem(value: 'neutral', child: Text('Neutral')),
                          DropdownMenuItem(value: 'red', child: Text('Red (Kırmızı)')),
                          DropdownMenuItem(value: 'rose', child: Text('Rose (Gül)')),
                          DropdownMenuItem(value: 'orange', child: Text('Orange (Turuncu)')),
                          DropdownMenuItem(value: 'green', child: Text('Green (Yeşil)')),
                          DropdownMenuItem(value: 'blue', child: Text('Blue (Mavi)')),
                          DropdownMenuItem(value: 'yellow', child: Text('Yellow (Sarı)')),
                          DropdownMenuItem(value: 'violet', child: Text('Violet (Mor)')),
                        ],
                        onChanged: (val) => setState(() => _baseTheme = val ?? 'halloween'),
                      ),
                      const SizedBox(height: 16),
                      const SizedBox(height: 24),
                      const SizedBox(height: 24),
                      const Text('Marka Rengi (Butonlar & Vurgular)', style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      // Role-based Color Picking
                      if (Provider.of<UserProvider>(context).isSuperAdmin) ...[
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 12,
                            runSpacing: 12,
                            children: _brandColors.map((color) {
                               final isSelected = _useCustomColor && _themePrimaryColorController.text.toUpperCase() == color['color']!.toUpperCase();
                               return InkWell(
                                 onTap: () {
                                   setState(() {
                                     _useCustomColor = true;
                                     _themePrimaryColorController.text = color['color']!;
                                   });
                                 },
                                 borderRadius: BorderRadius.circular(50),
                                 child: Container(
                                   width: 48,
                                   height: 48,
                                   decoration: BoxDecoration(
                                     color: _parseColor(color['color']!),
                                     shape: BoxShape.circle,
                                     border: isSelected 
                                       ? Border.all(color: Colors.black, width: 3)
                                       : Border.all(color: Colors.grey.withOpacity(0.3), width: 1),
                                     boxShadow: isSelected ? [BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4))] : null,
                                   ),
                                   child: isSelected ? const Icon(LucideIcons.check, color: Colors.white, size: 20) : null,
                                 ),
                               );
                            }).toList(),
                          ),
                          const SizedBox(height: 16),
                          // Custom Color Toggle/Input
                          ExpansionTile(
                            title: const Text('Veya özel bir renk kodu girin', style: TextStyle(fontSize: 14)),
                            trailing: Icon(_useCustomColor ? LucideIcons.chevronDown : LucideIcons.chevronRight, size: 16),
                            children: [
                                 Padding(
                                   padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                   child: Row(
                                     children: [
                                        Expanded(child: _buildInput('HEX Kodu', _themePrimaryColorController, hint: '#BC1254', icon: LucideIcons.palette)),
                                        const SizedBox(width: 12),
                                        TextButton(
                                          onPressed: () {
                                            setState(() => _useCustomColor = false);
                                            Provider.of<ThemeProvider>(context, listen: false).setPrimaryColor(const Color(0xFFF97316)); // Back to Orange default
                                          },
                                          child: const Text('Sıfırla (Temayı Kullan)'),
                                        )
                                     ],
                                   ),
                                 ),
                            ],
                          ),
                      ] else ...[
                          // Read-Only Display for Store Admins
                          Container(
                             margin: const EdgeInsets.only(top: 8),
                             padding: const EdgeInsets.all(12),
                             decoration: BoxDecoration(color: Colors.grey.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                             child: Row(
                               children: [
                                  Container(
                                    width: 32, height: 32,
                                    decoration: BoxDecoration(
                                      color: _useCustomColor ? _parseColor(_themePrimaryColorController.text) : Colors.grey,
                                      shape: BoxShape.circle,
                                      border: Border.all(color: AppColors.lightBorder)
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(_useCustomColor ? 'Özel Renk Seçili: ${_themePrimaryColorController.text}' : 'Varsayılan Tema Rengi Kullanılıyor', style: const TextStyle(fontWeight: FontWeight.bold)),
                                        const Text('Bu ayar yalnızca Süper Yönetici tarafından değiştirilebilir.', style: TextStyle(fontSize: 11, color: Colors.grey)),
                                      ],
                                    ),
                                  ),
                                  const Icon(LucideIcons.lock, size: 16, color: Colors.grey),
                               ],
                             ),
                          ),
                      ],
                      const Divider(),
                      const Text('Mobil Görünüm', style: TextStyle(fontWeight: FontWeight.bold)),
                      SwitchListTile(
                        title: const Text('2 Sütunlu Ürün Listesi'),
                        subtitle: const Text('Mobilde ürünleri yan yana ikişerli göster'),
                        value: _themeMobileGrid,
                        onChanged: (val) => setState(() => _themeMobileGrid = val),
                        contentPadding: EdgeInsets.zero,
                      ),
                      SwitchListTile(
                        title: const Text('Sepete Ekle Butonu Göster'),
                        subtitle: const Text('Liste görünümünde direkt sepete ekle butonu olsun'),
                        value: _themeShowCartBtn,
                        onChanged: (val) => setState(() => _themeShowCartBtn = val),
                        contentPadding: EdgeInsets.zero,
                      ),
                   ]),
                   const SizedBox(height: 24),
                   _buildSection(context, 'Anasayfa Düzeni', LucideIcons.layoutTemplate, [
                      const Text('Anasayfa bileşenlerini yönetin.', style: TextStyle(color: Colors.grey)),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        value: _themeHeaderStyle,
                        decoration: const InputDecoration(labelText: 'Header (Üst Menü) Stili', border: OutlineInputBorder()),
                        items: const [
                          DropdownMenuItem(value: 'default', child: Text('Varsayılan (Logo Solda)')),
                          DropdownMenuItem(value: 'centered', child: Text('Ortalanmış Logo')),
                          DropdownMenuItem(value: 'minimal', child: Text('Minimal')),
                        ],
                        onChanged: (val) => setState(() => _themeHeaderStyle = val ?? 'default'),
                      ),
                      const SizedBox(height: 16),
                      SwitchListTile(
                        title: const Text('Hero Slider Göster'),
                        subtitle: const Text('Anasayfa en üstte büyük banner alanı'),
                        value: _themeShowHero,
                        onChanged: (val) => setState(() => _themeShowHero = val),
                        contentPadding: EdgeInsets.zero,
                      ),
                      // Hero Content Fields (Collapsible when enabled)
                      if (_themeShowHero) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.slate50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.slate200),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('🎨 Hero İçeriği', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                              const SizedBox(height: 12),
                              _buildInput('Başlık', _heroTitleController, hint: 'Kaliteli Vape Ürünleri...'),
                              _buildInput('Alt Başlık', _heroSubtitleController, hint: 'En popüler markalar...', maxLines: 2),
                              _buildInput('Badge Yazısı', _heroBadgeController, hint: 'Premium Vaping Deneyimi'),
                              _buildInput('Badge Yazısı', _heroBadgeController, hint: 'Premium Vaping Deneyimi'),
                              // HERO IMAGE UPLOAD
                              const SizedBox(height: 16),
                              const Text('Hero Görseli', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                              const SizedBox(height: 8),
                              CommonImagePicker(
                                initialImageUrl: _heroImageController.text.isNotEmpty ? _heroImageController.text : null,
                                uploadPath: 'store_content/hero',
                                height: 250, // Banner height
                                fit: BoxFit.cover, // Fill the banner
                                label: 'Banner Görseli Seç',
                                onImagePicked: (file) async {},
                                onUploadComplete: (url) {
                                  setState(() {
                                     _heroImageController.text = url;
                                  });
                                },
                              ),
                              if (_heroImageController.text.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Text(_heroImageController.text, style: const TextStyle(fontSize: 10, color: Colors.grey)),
                                ),
                              const SizedBox(height: 8),
                            ],
                          ),
                        ),
                      ],
                      const Divider(),

                      const Divider(),
                      _buildHomepageSectionsEditor(),
                      const Divider(),

                      const Text('Gelişmiş Görseller', style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      _buildInput('Büyük Logo URL (Masaüstü Header)', _logoLargeController, hint: 'https://...'),
                      const Text('Varsa, masaüstü menüde bu logo kullanılır. Yoksa normal logo + metin görünür.', style: TextStyle(fontSize: 11, color: Colors.grey)),
                   ]),
                ],
              ),
            ),

            // TAB 3: İÇERİK (CMS)
            SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                   _buildSection(context, 'Vitrin Özellikleri (Hero Stats)', LucideIcons.star, [
                      const Text('Anasayfa banner altında görünen 3-4 maddelik özellikler.', style: TextStyle(color: Colors.grey)),
                      const SizedBox(height: 16),
                      ..._heroFeatures.map((f) {
                        final idx = _heroFeatures.indexOf(f);
                        return Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            leading: Icon(_getIcon(f['icon'] ?? 'star'), color: Theme.of(context).primaryColor),
                            title: Text(f['title'] ?? ''),
                            subtitle: Text(f['desc'] ?? ''),
                            trailing: IconButton(icon: const Icon(LucideIcons.trash, size: 16), onPressed: () => setState(() => _heroFeatures.removeAt(idx))),
                          ),
                        );
                      }).toList(),
                      ElevatedButton.icon(
                        icon: const Icon(LucideIcons.plus, size: 16),
                        label: const Text('Özellik Ekle'),
                        onPressed: () => _addHeroFeatureDialog(),
                      )
                   ]),
                   const SizedBox(height: 24),
                   _buildSection(context, 'Sıkça Sorulan Sorular', LucideIcons.helpCircle, [
                      const Text('/sss sayfasında görünecek soru ve cevaplar.', style: TextStyle(color: Colors.grey)),
                      const SizedBox(height: 16),
                      ReorderableListView(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        onReorder: (oldIdx, newIdx) {
                           setState(() {
                             if (oldIdx < newIdx) newIdx -= 1;
                             final item = _faqs.removeAt(oldIdx);
                             _faqs.insert(newIdx, item);
                           });
                        },
                        children: [
                          for (int i = 0; i < _faqs.length; i++)
                            Card(
                              key: ValueKey(_faqs[i]['id'] ?? i),
                              margin: const EdgeInsets.only(bottom: 8),
                              child: ListTile(
                                title: Text(_faqs[i]['question']),
                                subtitle: Text(_faqs[i]['answer'], maxLines: 1, overflow: TextOverflow.ellipsis),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(icon: const Icon(LucideIcons.edit, size: 16), onPressed: () => _editFaqDialog(i)),
                                    IconButton(icon: const Icon(LucideIcons.trash, size: 16, color: Colors.red), onPressed: () => setState(() => _faqs.removeAt(i))),
                                  ],
                                ),
                              ),
                            )
                        ],
                      ),
                      const SizedBox(height: 8),
                      ElevatedButton.icon(
                        icon: const Icon(LucideIcons.plus, size: 16),
                        label: const Text('Soru Ekle'),
                        onPressed: () => _editFaqDialog(null),
                      )
                   ]),
                ],
              ),
            ),

            // TAB 3: SİSTEM & API (Integrations, Operations)
            SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                   _buildSection(context, 'Operasyonel', LucideIcons.settings, [
                      SwitchListTile(
                        title: const Text('Bakım Modu'),
                        subtitle: const Text('Mağazayı geçici olarak kapatır'),
                        value: _store!.maintenanceMode,
                        onChanged: (val) => _updateSingleField('maintenance_mode', val), // Simplified Optimistic UI handled by reload usually
                      ),
                      const Divider(),
                      _buildNumberInput('Minimum Sipariş Tutarı', _store!.minOrderAmount.toString(), (val) {
                         final v = double.tryParse(val) ?? 0.0;
                         _updateSingleField('min_order_amount', v);
                      }),
                      if (Provider.of<UserProvider>(context).isSuperAdmin) ...[
                        const Divider(),
                         Padding(
                           padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                           child: Row(
                             children: [
                               const Expanded(child: Text("Komisyon Tipi", style: TextStyle(fontWeight: FontWeight.w500))),
                               DropdownButton<String>(
                                 value: _store!.commissionType,
                                 onChanged: (String? newVal) {
                                   if (newVal != null) _updateSingleField('commission_type', newVal);
                                 },
                                 items: const [
                                   DropdownMenuItem(value: 'percentage', child: Text('Yüzde (%)')),
                                   DropdownMenuItem(value: 'fixed', child: Text('Sabit Tutar')),
                                 ],
                               ),
                             ],
                           ),
                         ),
                         _buildNumberInput(
                           _store!.commissionType == 'percentage' ? 'Komisyon Oranı (%)' : 'Komisyon Tutarı', 
                           _store!.commissionRate.toString(), 
                           (val) {
                             final v = double.tryParse(val) ?? 0.0;
                             _updateSingleField('commission_rate', v);
                           }
                         ),
                         const Divider(color: Colors.red),
                         SwitchListTile(
                            title: const Text('Mağaza Erişimi (Yetkili)', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                            subtitle: const Text('Ödeme yapılmadığında mağazayı askıya al.'),
                            value: !_store!.isSuspended,
                            activeColor: Colors.green,
                            inactiveThumbColor: Colors.red,
                            onChanged: (val) => _updateSingleField('is_suspended', !val),
                         ),
                      ],
                   ]),
                   const SizedBox(height: 24),
                   _buildSection(context, 'Entegrasyonlar & API', LucideIcons.webhook, [
                      // Platform-level info
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.green.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.green.shade200),
                        ),
                        child: Row(
                          children: [
                            Icon(LucideIcons.checkCircle, size: 20, color: Colors.green.shade600),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Platform Yönetimli Servisler', style: TextStyle(fontWeight: FontWeight.bold)),
                                  SizedBox(height: 4),
                                  Text('Push Bildirimleri ve Görsel Depolama platform seviyesinde yönetilmektedir. Ek yapılandırma gerekmiyor.', 
                                    style: TextStyle(fontSize: 12, color: Colors.grey)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      // R2 Optimization Toggle (keep this)
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.blue.shade200),
                        ),
                        child: SwitchListTile(
                          title: const Text('R2 Resim Optimizasyonunu Atla', style: TextStyle(fontWeight: FontWeight.w600)),
                          subtitle: const Text('Açık olursa R2\'den gelen resimler Vercel\'de tekrar optimize edilmez (önerilir - kota tasarrufu sağlar).', style: TextStyle(fontSize: 12, color: Colors.grey)),
                          value: _r2ImagesUnoptimized,
                          activeColor: Colors.blue,
                          contentPadding: EdgeInsets.zero,
                          onChanged: (val) => setState(() => _r2ImagesUnoptimized = val),
                        ),
                      ),
                      const Divider(height: 32),
                      const Text('Google & SEO', style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      _buildInput('Google Analytics ID (G-XXXX)', _googleAnalyticsIdController, hint: 'G-XXXXXXXXXX'),
                      _buildInput('Google Search Console (Doğrulama Kodu)', _googleSearchConsoleController, hint: 'meta tag content değeri'),
                   ]),
                ],
              ),
            ),

            // TAB 4: YASAL (Policies)
            SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                   _buildSection(context, 'Yasal Metinler', LucideIcons.fileText, [
                      const Text('Mağazanız için geçerli yasal metinleri buraya giriniz. Markdown formatı desteklenmektedir.', style: TextStyle(color: Colors.grey)),
                      const SizedBox(height: 16),
                      MarkdownEditor(
                        controller: _policyCancellationController,
                        label: '📋 Mesafeli Satış Sözleşmesi & İptal İade',
                        hint: 'Sözleşme metnini buraya giriniz...',
                      ),
                      const SizedBox(height: 24),
                      MarkdownEditor(
                        controller: _policyPrivacyController,
                        label: '🔒 Gizlilik Politikası',
                        hint: 'Gizlilik politikası metnini buraya giriniz...',
                      ),
                      const SizedBox(height: 24),
                      MarkdownEditor(
                        controller: _policyTermsController,
                        label: '📜 Kullanım Koşulları',
                        hint: 'Kullanım koşulları metnini buraya giriniz...',
                      ),
                   ]),
                ],

              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(BuildContext context, String title, IconData icon, List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Modern Header
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.03),
              borderRadius: const BorderRadius.only(topLeft: Radius.circular(16), topRight: Radius.circular(16)),
              border: Border(bottom: BorderSide(color: AppColors.slate200)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, size: 20, color: AppColors.primary),
                ),
                const SizedBox(width: 14),
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ],
            ),
          ),
          // Content
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: children,
            ),
          ),
        ],
      ),
    );
  }

  // ============ HIGHLIGHTED SECTION (Colorful Header) ============
  Widget _buildHighlightedSection(BuildContext context, String title, IconData icon, Color color, List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 16, offset: const Offset(0, 4))],
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Gradient Header
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [color.withOpacity(0.1), color.withOpacity(0.05)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: const BorderRadius.only(topLeft: Radius.circular(16), topRight: Radius.circular(16)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, size: 22, color: color),
                ),
                const SizedBox(width: 14),
                Text(title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: color.withOpacity(0.9))),
              ],
            ),
          ),
          // Content
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: children,
            ),
          ),
        ],
      ),
    );
  }

  // ============ NUMBER CARD (For Kargo Settings) ============
  Widget _buildNumberCard(String label, TextEditingController controller, String suffix, String hint) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.lightBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  decoration: InputDecoration(
                    suffixText: suffix,
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(hint, style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
        ],
      ),
    );
  }

  Widget _buildInput(String label, TextEditingController controller, {IconData? icon, bool readOnly = false, String? hint, int maxLines = 1, bool obscureText = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: controller,
        readOnly: readOnly,
        maxLines: maxLines,
        obscureText: obscureText,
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
  // FAQ & CMS Helpers
  Future<void> _loadFaqs() async {
    if (_store == null) return;
    try {
      final res = await Supabase.instance.client
          .from('store_faqs')
          .select()
          .eq('store_id', _store!.id)
          .order('display_order');
      if (mounted) setState(() => _faqs = List<Map<String, dynamic>>.from(res));
    } catch (e) {
      print('FAQ Load Error: $e');
    }
  }

  Future<void> _saveFaqs() async {
    if (_store == null) return;
    // 1. Delete all for this store (simplest sync strategy given low volume) -> Or Upsert.
    // Better: Upsert existing, Delete removed?
    // Simplified: Delete all and re-insert is risky for huge data but fine for <50 items.
    // Let's do: Upsert logic manually.
    
    // Actually simpler: Just loop and upsert. If ID is present update, else insert.
    // And handle deletions? Tracking deletions is complex in this UI state.
    // Strategy: Delete not in current List?
    // Simplest robust way for small list: Sync local list to DB.
    
    final db = Supabase.instance.client;
    // Get existing IDs
    final existingParams = await db.from('store_faqs').select('id').eq('store_id', _store!.id);
    final existingIds = (existingParams as List).map((e) => e['id']).toSet();
    
    final currentIds = _faqs.where((e) => e['id'] != null).map((e) => e['id']).toSet();
    final toDelete = existingIds.difference(currentIds);

    if (toDelete.isNotEmpty) {
      await db.from('store_faqs').delete().inFilter('id', toDelete.toList());
    }

    for (int i = 0; i < _faqs.length; i++) {
       final faq = _faqs[i];
       final data = {
         'store_id': _store!.id,
         'question': faq['question'],
         'answer': faq['answer'],
         'display_order': i,
         'is_active': true
       };
       if (faq['id'] != null) {
         await db.from('store_faqs').update(data).eq('id', faq['id']);
       } else {
         final res = await db.from('store_faqs').insert(data).select().single();
         setState(() {
           _faqs[i]['id'] = res['id'];
         });
       }
    }
  }

  void _addHeroFeatureDialog() {
    String title = '', desc = '', icon = 'star';
    showDialog(context: context, builder: (ctx) => AlertDialog(
       title: const Text('Özellik Ekle'),
       content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(decoration: const InputDecoration(labelText: 'Başlık (Örn: Hızlı Kargo)'), onChanged: (v) => title = v),
          TextField(decoration: const InputDecoration(labelText: 'Açıklama (Örn: 24 Saatte...)'), onChanged: (v) => desc = v),
          TextField(decoration: const InputDecoration(labelText: 'İkon (Lucide adı: truck, star...)'), onChanged: (v) => icon = v),
       ]),
       actions: [
         TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('İptal')),
         ElevatedButton(onPressed: () {
           setState(() => _heroFeatures.add({'title': title, 'desc': desc, 'icon': icon}));
           Navigator.pop(ctx);
         }, child: const Text('Ekle')),
       ],
    ));
  }

  void _editFaqDialog(int? index) {
    // Controller instead of string vars for editing
    final qCtrl = TextEditingController(text: index != null ? _faqs[index]['question'] : '');
    final aCtrl = TextEditingController(text: index != null ? _faqs[index]['answer'] : '');
    
    showDialog(context: context, builder: (ctx) => AlertDialog(
       title: Text(index != null ? 'Soru Düzenle' : 'Yeni Soru'),
       content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: qCtrl, decoration: const InputDecoration(labelText: 'Soru')),
          const SizedBox(height: 8),
          TextField(controller: aCtrl, decoration: const InputDecoration(labelText: 'Cevap'), maxLines: 3),
       ]),
       actions: [
         TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('İptal')),
         ElevatedButton(onPressed: () {
           final newItem = {
             if (index != null) 'id': _faqs[index]['id'], // Preserve ID
             'question': qCtrl.text, 
             'answer': aCtrl.text
           };
           setState(() {
             if (index != null) _faqs[index] = newItem; else _faqs.add(newItem);
           });
           Navigator.pop(ctx);
         }, child: const Text('Kaydet')),
       ],
    ));
  }
}

class _SecretInputField extends StatefulWidget {
  final String label;
  final TextEditingController controller;
  final String? hint;

  const _SecretInputField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
  });

  @override
  State<_SecretInputField> createState() => _SecretInputFieldState();
}

class _SecretInputFieldState extends State<_SecretInputField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: widget.controller,
        obscureText: _obscure,
        decoration: InputDecoration(
          labelText: widget.label,
          hintText: widget.hint,
          border: const OutlineInputBorder(),
          suffixIcon: IconButton(
            icon: Icon(_obscure ? LucideIcons.eye : LucideIcons.eyeOff),
            onPressed: () => setState(() => _obscure = !_obscure),
          ),
        ),
      ),
    );
  }
}

