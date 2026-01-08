
import '../theme/app_colors.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart'; // Already imported but ensuring top
import 'package:lucide_icons/lucide_icons.dart';
import '../models/models.dart';
import '../repositories/repositories.dart';
import '../theme/theme_provider.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PromotionsScreen extends StatefulWidget {
  const PromotionsScreen({super.key});

  @override
  State<PromotionsScreen> createState() => _PromotionsScreenState();
}

class _PromotionsScreenState extends State<PromotionsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _promoRepo = PromotionRepository();
  final _settingsRepo = StoreSettingsRepository();
  
  List<Promotion> _promotions = [];
  bool _isLoading = true;

  // Notification State
  final _notifTitleCtrl = TextEditingController();
  final _notifMsgCtrl = TextEditingController();
  bool _isSending = false;
  String? _selectedSegment = 'Subscribed Users'; // OneSignal segment

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadPromotions();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _notifTitleCtrl.dispose();
    _notifMsgCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadPromotions() async {
    try {
      final promos = await _promoRepo.getPromotions();
      if (mounted) {
        setState(() {
          _promotions = promos;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _sendPushNotification() async {
    if (_notifTitleCtrl.text.isEmpty || _notifMsgCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Başlık ve Mesaj zorunludur')));
      return;
    }

    setState(() => _isSending = true);

    try {
      // 1. Get Store Keys
      final store = await _settingsRepo.getStoreSettings(); // Gets current store
      if (store == null) throw Exception('Mağaza ayarları bulunamadı');

      /*
      final appId = store.integrations['onesignal_app_id'];
      final apiKey = store.integrations['onesignal_api_key'];

      if (appId == null || apiKey == null || appId.isEmpty || apiKey.isEmpty) {
        throw Exception('OneSignal ayarları eksik. Lütfen Ayarlar > Entegrasyonlar kısmından yapılandırın.');
      }
      */
      const appId = ""; // Temporary bypass for build
      const apiKey = "";

      // 2. Send via Proxy API (bypasses CORS)
      final proxyUrl = Uri.parse('https://hlwlikit.com/api/notifications/send');
      final headers = {
        'Content-Type': 'application/json; charset=utf-8',
      };

      final body = jsonEncode({
        'onesignal_app_id': appId,
        'onesignal_api_key': apiKey,
        'title': _notifTitleCtrl.text,
        'message': _notifMsgCtrl.text,
        // 'url': 'https://hlwlikit.com', // Optional: Deep link
      });

      final response = await http.post(proxyUrl, headers: headers, body: body);
      final result = jsonDecode(response.body);

      if (response.statusCode == 200 && result['success'] == true) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('Bildirim gönderildi! 🚀 (${result['recipients'] ?? 0} kişiye)'), 
            backgroundColor: Colors.green
          ));
          _notifTitleCtrl.clear();
          _notifMsgCtrl.clear();
        }
      } else {
        throw Exception(result['error'] ?? 'Bilinmeyen hata');
      }


    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hata: $e'), backgroundColor: Colors.red));
      }
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }
  
  Future<void> _toggleActive(Promotion p, bool val) async {
    setState(() {
       // Optimistic update handled by rebuild usually, but let's re-fetch to be safe
    });
    await _promoRepo.update(p.id, {'is_active': val});
    _loadPromotions();
  }

  Future<void> _deletePromotion(Promotion p) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Kampanyayı Sil'),
        content: Text('${p.name} kampanyasını silmek istediğinize emin misiniz?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('İptal')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Sil'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _promoRepo.delete(p.id);
      _loadPromotions();
    }
  }

  Future<void> _openCreateDialog([Promotion? promotion]) async {
    await showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Dismiss',
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, animation, secondaryAnimation) {
        return Align(
          alignment: Alignment.centerRight,
          child: CreatePromotionDrawer(promotion: promotion),
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(1, 0),
            end: Offset.zero,
          ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
          child: child,
        );
      },
    );
    _loadPromotions();
  }

  String _getReadableConfig(Promotion p) {
    if (p.type == 'buy_x_get_y') {
      final buy = p.config['buy_qty'] ?? 0;
      final get = p.config['get_qty'] ?? 0;
      return '$buy Al $get Öde (En ucuz $get ürün bedava)';
    } else if (p.type == 'app_download_bonus') {
      final code = p.config['coupon_code'] ?? '-';
      final discount = p.config['discount_percent'] ?? 0;
      return 'Uygulamayı indirene %$discount İndirim (Kupon: $code)';
    } else if (p.type == 'spending_goal') {
        final amount = p.config['amount'] ?? 0;
        final discount = p.config['discount_amount'] ?? 0;
        return '$amount TL Üzeri Alışverişe $discount TL İndirim';
    } else if (p.type == 'percentage_discount') {
        final discount = p.config['discount_percent'] ?? 0;
        return 'Tüm Sepette %$discount İndirim (Bayram/Özel Gün)';
    }
    return p.config.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
         Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: Theme.of(context).dividerColor)),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('PAZARLAMA',
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primary, letterSpacing: 1.0)),
                        const SizedBox(height: 4),
                        const Text('Kampanya & Bildirim', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, letterSpacing: -0.5)),
                      ],
                    ),
                    if (_tabController.index == 0) // Only show add button on promotions tab logic (reactive handled by listener optimally, but let's keep simple)
                    ElevatedButton.icon(
                      onPressed: () => _openCreateDialog(),
                      icon: const Icon(LucideIcons.plus, size: 18),
                      label: const Text('Yeni Kampanya'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                TabBar(
                  controller: _tabController,
                  isScrollable: true,
                  tabAlignment: TabAlignment.start,
                  labelColor: AppColors.primary,
                  unselectedLabelColor: Colors.grey,
                  indicatorColor: AppColors.primary,
                  onTap: (index) => setState(() {}), // Rebuild to toggle button visibility
                  tabs: const [
                    Tab(text: 'Kampanyalar', icon: Icon(LucideIcons.ticket)),
                    Tab(text: 'Bildirim Gönder (Push)', icon: Icon(LucideIcons.bellRing)),
                  ],
                ),
              ],
            ),
          ),
          
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                // 1. Promotions Tab
                _isLoading 
                  ? const Center(child: CircularProgressIndicator())
                  : _promotions.isEmpty 
                      ? Center(child: Text('Henüz kampanya yok', style: TextStyle(color: Colors.grey.shade500)))
                      : ListView.separated(
                          padding: const EdgeInsets.all(32),
                          itemCount: _promotions.length,
                          separatorBuilder: (context, index) => const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final p = _promotions[index];
                            return _buildPromotionCard(p);
                          },
                        ),

                // 2. Notifications Tab
                SingleChildScrollView(
                  padding: const EdgeInsets.all(32),
                  child: Center(
                    child: Container(
                      constraints: const BoxConstraints(maxWidth: 600),
                      padding: const EdgeInsets.all(32),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Theme.of(context).dividerColor),
                        boxShadow: [
                          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, 10)),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                           Row(
                             children: [
                               Container(
                                 padding: const EdgeInsets.all(12),
                                 decoration: BoxDecoration(color: Colors.orange.shade50, borderRadius: BorderRadius.circular(8)),
                                 child: Icon(LucideIcons.radio, color: Colors.orange.shade700),
                               ),
                               const SizedBox(width: 16),
                               const Expanded(
                                 child: Column(
                                   crossAxisAlignment: CrossAxisAlignment.start,
                                   children: [
                                     Text('Anlık Bildirim Gönder', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                                     Text('Tüm müşterilere anında ulaşın', style: TextStyle(color: Colors.grey, fontSize: 13)),
                                   ],
                                 ),
                               ),
                             ],
                           ),
                           const Divider(height: 48),
                           
                           const Text('Başlık', style: TextStyle(fontWeight: FontWeight.bold)),
                           const SizedBox(height: 8),
                           TextField(
                             controller: _notifTitleCtrl,
                             decoration: const InputDecoration(
                               hintText: 'Örn: Fırsatları Kaçırma! 🎁',
                               border: OutlineInputBorder(),
                             ),
                           ),
                           const SizedBox(height: 24),
                           
                           const Text('Mesaj', style: TextStyle(fontWeight: FontWeight.bold)),
                           const SizedBox(height: 8),
                           TextField(
                             controller: _notifMsgCtrl,
                             maxLines: 4,
                             decoration: const InputDecoration(
                               hintText: 'Örn: Bu hafta sonuna özel tüm likitlerde %20 indirim başladı...',
                               border: OutlineInputBorder(),
                             ),
                           ),
                           const SizedBox(height: 24),
                           
                           const Text('Hedef Kitle', style: TextStyle(fontWeight: FontWeight.bold)),
                           const SizedBox(height: 8),
                           DropdownButtonFormField<String>(
                             value: _selectedSegment,
                             decoration: const InputDecoration(border: OutlineInputBorder()),
                             items: const [
                               DropdownMenuItem(value: 'Subscribed Users', child: Text('Tüm Kayıtlı Kullanıcılar')),
                               DropdownMenuItem(value: 'Active Users', child: Text('Son 24 Saat Aktif Olanlar')),
                               DropdownMenuItem(value: 'Inactive Users', child: Text('Uzun Süredir Girmeyenler')),
                             ],
                             onChanged: (val) => setState(() => _selectedSegment = val),
                           ),
                           
                           const SizedBox(height: 32),
                           
                           SizedBox(
                             width: double.infinity,
                             height: 50,
                             child: ElevatedButton.icon(
                               onPressed: _isSending ? null : _sendPushNotification,
                               icon: _isSending ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(LucideIcons.send),
                               label: Text(_isSending ? 'Gönderiliyor...' : 'Bildirimi Gönder'),
                               style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                               ),
                             ),
                           ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPromotionCard(Promotion p) {
    return Card(
      elevation: 0,
       shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Theme.of(context).dividerColor),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Icon
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                p.type == 'app_download_bonus' ? LucideIcons.smartphone : 
                p.type == 'percentage_discount' ? LucideIcons.percent : LucideIcons.gift,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 16),
            
            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 4),
                  Text(p.description ?? p.typeLabel, style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: Colors.blue.shade100),
                    ),
                    child: Text(
                      _getReadableConfig(p),
                      style: TextStyle(fontSize: 12, color: Colors.blue.shade800, fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              ),
            ),
            
            // Actions
            Row(
              children: [
                IconButton(
                  icon: const Icon(LucideIcons.edit2, size: 18, color: Colors.grey),
                  onPressed: () => _openCreateDialog(p),
                  tooltip: 'Düzenle',
                ),
                IconButton(
                  icon: const Icon(LucideIcons.trash2, size: 18, color: Colors.red),
                  onPressed: () => _deletePromotion(p),
                  tooltip: 'Sil',
                ),
                const SizedBox(width: 8),
                Switch(
                  value: p.isActive,
                  onChanged: (val) => _toggleActive(p, val),
                  activeColor: AppColors.primary,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class CreatePromotionDrawer extends StatefulWidget {
  final Promotion? promotion;
  const CreatePromotionDrawer({super.key, this.promotion});

  @override
  State<CreatePromotionDrawer> createState() => _CreatePromotionDrawerState();
}

class _CreatePromotionDrawerState extends State<CreatePromotionDrawer> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameCtrl;
  late TextEditingController _descCtrl;
  late String _selectedType;
  
  // Specific inputs
  late TextEditingController _buyQtyCtrl;
  late TextEditingController _getQtyCtrl;
  late TextEditingController _appCodeCtrl;
  late TextEditingController _discountCtrl;
  late TextEditingController _spendingAmountCtrl;
  late TextEditingController _spendingDiscountCtrl;
  
  // NEW: Enhanced campaign fields
  late TextEditingController _minCartCtrl;
  late TextEditingController _couponCodeCtrl;
  late TextEditingController _usageLimitCtrl;
  DateTime? _startDate;
  DateTime? _endDate;

  String? _selectedStoreId;
  List<Map<String, dynamic>> _stores = [];
  bool _isLoadingStores = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final p = widget.promotion;
    _nameCtrl = TextEditingController(text: p?.name);
    _descCtrl = TextEditingController(text: p?.description);
    _selectedType = p?.type ?? 'percentage_discount';
    _selectedStoreId = p?.storeId;
    
    // Config parsing
    final config = p?.config ?? {};
    _buyQtyCtrl = TextEditingController(text: config['buy_qty']?.toString() ?? '5');
    _getQtyCtrl = TextEditingController(text: config['get_qty']?.toString() ?? '1');
    _appCodeCtrl = TextEditingController(text: config['coupon_code']?.toString() ?? 'APP5');
    _discountCtrl = TextEditingController(text: config['discount_percent']?.toString() ?? '10');
    _spendingAmountCtrl = TextEditingController(text: config['amount']?.toString() ?? '1000');
    _spendingDiscountCtrl = TextEditingController(text: config['discount_amount']?.toString() ?? '100');
    
    // NEW fields
    _minCartCtrl = TextEditingController(text: config['min_cart']?.toString() ?? '0');
    _couponCodeCtrl = TextEditingController(text: config['coupon_code']?.toString() ?? '');
    _usageLimitCtrl = TextEditingController(text: config['usage_limit']?.toString() ?? '');
    
    // Parse dates if exists
    if (config['start_date'] != null) {
      _startDate = DateTime.tryParse(config['start_date']);
    }
    if (config['end_date'] != null) {
      _endDate = DateTime.tryParse(config['end_date']);
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
       final userProvider = Provider.of<UserProvider>(context, listen: false);
       if (userProvider.isSuperAdmin) {
         _loadStores();
       }
    });
  }

  Future<void> _loadStores() async {
    setState(() => _isLoadingStores = true);
    try {
      final response = await Supabase.instance.client.from('stores').select('id, name').order('name');
      if (mounted) {
        setState(() {
          _stores = List<Map<String, dynamic>>.from(response);
          _isLoadingStores = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoadingStores = false);
    }
  }

  Future<void> _pickDate(bool isStart) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: (isStart ? _startDate : _endDate) ?? DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _startDate = picked;
        } else {
          _endDate = picked;
        }
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isSaving = true);
    
    try {
      Map<String, dynamic> config = {};
      
      // Base config for all types
      if (_minCartCtrl.text.isNotEmpty && double.tryParse(_minCartCtrl.text) != null) {
        config['min_cart'] = double.parse(_minCartCtrl.text);
      }
      if (_couponCodeCtrl.text.isNotEmpty) {
        config['coupon_code'] = _couponCodeCtrl.text.toUpperCase();
      }
      if (_usageLimitCtrl.text.isNotEmpty && int.tryParse(_usageLimitCtrl.text) != null) {
        config['usage_limit'] = int.parse(_usageLimitCtrl.text);
      }
      if (_startDate != null) {
        config['start_date'] = _startDate!.toIso8601String();
      }
      if (_endDate != null) {
        config['end_date'] = _endDate!.toIso8601String();
      }
      
      // Type-specific config
      if (_selectedType == 'buy_x_get_y') {
        config['buy_qty'] = int.parse(_buyQtyCtrl.text);
        config['get_qty'] = int.parse(_getQtyCtrl.text);
      } else if (_selectedType == 'app_download_bonus') {
        config['coupon_code'] = _appCodeCtrl.text;
        config['discount_percent'] = double.parse(_discountCtrl.text);
      } else if (_selectedType == 'spending_goal') {
        config['amount'] = double.parse(_spendingAmountCtrl.text);
        config['discount_amount'] = double.parse(_spendingDiscountCtrl.text);
      } else if (_selectedType == 'percentage_discount') {
        config['discount_percent'] = double.parse(_discountCtrl.text);
      } else if (_selectedType == 'free_shipping') {
        // No additional config needed
      }

      final userProvider = Provider.of<UserProvider>(context, listen: false);
      String? storeId;
      
      if (userProvider.isSuperAdmin) {
        storeId = _selectedStoreId; 
      } else {
        storeId = userProvider.assignedStoreId;
      }

      final data = {
        'name': _nameCtrl.text,
        'description': _descCtrl.text,
        'type': _selectedType,
        'config': config,
        'is_active': true,
        'store_id': storeId,
      };

      if (widget.promotion == null) {
        await PromotionRepository().create(data);
      } else {
        await PromotionRepository().update(widget.promotion!.id, data);
      }

      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        setState(() => _isSaving = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hata: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 16,
      child: Container(
        width: 450,
        height: double.infinity,
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(16),
            bottomLeft: Radius.circular(16),
          ),
        ),
        child: Column(
          children: [
            // Header - Clean White
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.only(topLeft: Radius.circular(16)),
                border: Border(bottom: BorderSide(color: AppColors.lightBorder)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(LucideIcons.ticket, color: AppColors.primary, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    widget.promotion == null ? 'Yeni Kampanya' : 'Kampanyayı Düzenle',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.black54),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            
            // Form
            Expanded(
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Basic Info Section
                      _buildSectionTitle('📋 Temel Bilgiler'),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _nameCtrl,
                        decoration: _inputDecoration('Kampanya Adı', hint: 'Örn: Bayram İndirimi'),
                        validator: (v) => v!.isEmpty ? 'Zorunlu' : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _descCtrl,
                        decoration: _inputDecoration('Açıklama (Opsiyonel)'),
                        maxLines: 2,
                      ),
                      
                      const SizedBox(height: 24),
                      Consumer<UserProvider>(
                        builder: (context, user, child) {
                          if (!user.isSuperAdmin) return const SizedBox.shrink();
                          return Column(
                            children: [
                              DropdownButtonFormField<String?>(
                                value: _selectedStoreId,
                                decoration: _inputDecoration('Geçerli Mağaza'),
                                items: [
                                  const DropdownMenuItem(value: null, child: Text('Tüm Mağazalar (Global)')),
                                  ..._stores.map((s) => DropdownMenuItem(value: s['id'] as String, child: Text(s['name']))),
                                ],
                                onChanged: (v) => setState(() => _selectedStoreId = v),
                              ),
                              const SizedBox(height: 20),
                            ],
                          );
                        },
                      ),

                      // Campaign Type
                      _buildSectionTitle('🎯 Kampanya Tipi'),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: _selectedType,
                        decoration: _inputDecoration('Tip Seçin'),
                        items: const [
                          DropdownMenuItem(value: 'percentage_discount', child: Text('💰 Genel İndirim (%)')),
                          DropdownMenuItem(value: 'buy_x_get_y', child: Text('🎁 X Al Y Öde (Bedava)')),
                          DropdownMenuItem(value: 'spending_goal', child: Text('🏆 Harcama Hedefi (₺)')),
                          DropdownMenuItem(value: 'free_shipping', child: Text('🚚 Ücretsiz Kargo')),
                          DropdownMenuItem(value: 'app_download_bonus', child: Text('📱 Uygulama Primi')),
                        ],
                        onChanged: (v) => setState(() => _selectedType = v!),
                      ),
                      const SizedBox(height: 20),
                      
                      // Type-specific fields
                      _buildTypeSpecificFields(),
                      
                      const SizedBox(height: 24),
                      _buildSectionTitle('📅 Geçerlilik Tarihi'),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _buildDateField('Başlangıç', _startDate, () => _pickDate(true)),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildDateField('Bitiş', _endDate, () => _pickDate(false)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text('Boş bırakırsan süresiz geçerli', style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
                      
                      const SizedBox(height: 24),
                      _buildSectionTitle('⚙️ Ek Ayarlar'),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _minCartCtrl,
                              decoration: _inputDecoration('Min. Sepet (₺)', hint: '0 = Limitsiz'),
                              keyboardType: TextInputType.number,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _usageLimitCtrl,
                              decoration: _inputDecoration('Kullanım Limiti', hint: 'Boş = Sınırsız'),
                              keyboardType: TextInputType.number,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _couponCodeCtrl,
                        decoration: _inputDecoration('Kupon Kodu (Opsiyonel)', hint: 'INDIRIM10'),
                        textCapitalization: TextCapitalization.characters,
                      ),
                      const SizedBox(height: 8),
                      Text('Kupon girilirse sadece kod ile aktif olur', style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
                    ],
                  ),
                ),
              ),
            ),
            
            // Footer Actions
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                border: Border(top: BorderSide(color: AppColors.lightBorder)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Text('İptal'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: _isSaving ? null : _save,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                      ),
                      child: Text(_isSaving ? 'Kaydediliyor...' : (widget.promotion == null ? '✨ Oluştur' : '💾 Güncelle')),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold));
  }

  InputDecoration _inputDecoration(String label, {String? hint}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );
  }

  Widget _buildDateField(String label, DateTime? date, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.lightBorder),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(LucideIcons.calendar, size: 18, color: Colors.grey.shade600),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                date != null ? '${date.day}/${date.month}/${date.year}' : label,
                style: TextStyle(color: date != null ? Colors.black : Colors.grey.shade500),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeSpecificFields() {
    if (_selectedType == 'buy_x_get_y') {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.orange.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.orange.shade200),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: TextFormField(controller: _buyQtyCtrl, decoration: _inputDecoration('Al (X adet)'), keyboardType: TextInputType.number)),
                const SizedBox(width: 12),
                Expanded(child: TextFormField(controller: _getQtyCtrl, decoration: _inputDecoration('Öde (Y adet)'), keyboardType: TextInputType.number)),
              ],
            ),
            const SizedBox(height: 8),
            Text('X adet alana Y adet fiyatı uygulanır', style: TextStyle(color: Colors.orange.shade700, fontSize: 12)),
          ],
        ),
      );
    } else if (_selectedType == 'percentage_discount') {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.green.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.green.shade200),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFormField(controller: _discountCtrl, decoration: _inputDecoration('İndirim Oranı (%)'), keyboardType: TextInputType.number),
            const SizedBox(height: 8),
            Text('Tüm sepete bu oranda indirim uygulanır', style: TextStyle(color: Colors.green.shade700, fontSize: 12)),
          ],
        ),
      );
    } else if (_selectedType == 'spending_goal') {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.blue.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.blue.shade200),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: TextFormField(controller: _spendingAmountCtrl, decoration: _inputDecoration('Hedef (₺)'), keyboardType: TextInputType.number)),
                const SizedBox(width: 12),
                Expanded(child: TextFormField(controller: _spendingDiscountCtrl, decoration: _inputDecoration('İndirim (₺)'), keyboardType: TextInputType.number)),
              ],
            ),
            const SizedBox(height: 8),
            Text('Hedef tutarı geçen sepetlere indirim düşer', style: TextStyle(color: Colors.blue.shade700, fontSize: 12)),
          ],
        ),
      );
    } else if (_selectedType == 'free_shipping') {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.primary.withOpacity(0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.primary.withOpacity(0.2)),
        ),
        child: Row(
          children: [
            Icon(LucideIcons.truck, color: AppColors.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Text('Kargo ücreti otomatik sıfırlanır', style: TextStyle(color: AppColors.primary)),
            ),
          ],
        ),
      );
    } else if (_selectedType == 'app_download_bonus') {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.teal.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.teal.shade200),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFormField(controller: _appCodeCtrl, decoration: _inputDecoration('Kupon Kodu')),
            const SizedBox(height: 12),
            TextFormField(controller: _discountCtrl, decoration: _inputDecoration('İndirim (%)'), keyboardType: TextInputType.number),
            const SizedBox(height: 8),
            Text('Uygulama indirenlere otomatik tanımlanır', style: TextStyle(color: Colors.teal.shade700, fontSize: 12)),
          ],
        ),
      );
    }
    return const SizedBox.shrink();
  }
}
