
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../models/models.dart';
import '../repositories/repositories.dart';
import '../repositories/repositories.dart';
import '../theme/theme_provider.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/warehouse.dart'; // Determine if we use Warehouse model for stores or create new Store model? Usually 'stores' table maps to Warehouse or separate? 
// Actually 'stores' table exists. We might need a Store model or just Map.
// Let's assume we can fetch stores via WarehouseRepository if it maps, OR just use generic Supabase query.
// 'stores' table -> 'warehouses' table?
// Migration 2737 added store_id REFERENCES stores(id).
// So we need to fetch from 'stores'.

class PromotionsScreen extends StatefulWidget {
  const PromotionsScreen({super.key});

  @override
  State<PromotionsScreen> createState() => _PromotionsScreenState();
}

class _PromotionsScreenState extends State<PromotionsScreen> {
  final _promoRepo = PromotionRepository();
  List<Promotion> _promotions = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPromotions();
  }

  Future<void> _loadPromotions() async {
    try {
      final promos = await _promoRepo.getPromotions();
      setState(() {
        _promotions = promos;
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
      print('Promo load error: $e');
    }
  }
  
  Future<void> _toggleActive(Promotion p, bool val) async {
    // Optimistic
    final index = _promotions.indexOf(p);
    setState(() {
      // Create copy with new status? Or just reload. 
      // Reload is safer but slower. 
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
    await showDialog(
      context: context,
      builder: (context) => CreatePromotionDialog(promotion: promotion),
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
         Padding(
            padding: const EdgeInsets.all(32),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('KAMPANYALAR',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primary, letterSpacing: 1.0)),
                    const SizedBox(height: 4),
                    const Text('Özel Fırsatlar', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, letterSpacing: -0.5)),
                  ],
                ),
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
          ),
          
          Expanded(
            child: _isLoading 
              ? const Center(child: CircularProgressIndicator())
              : _promotions.isEmpty 
                  ? Center(child: Text('Henüz kampanya yok', style: TextStyle(color: Colors.grey.shade500)))
                  : ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      itemCount: _promotions.length,
                      separatorBuilder: (context, index) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final p = _promotions[index];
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
                      },
                    ),
          ),
        ],
      ),
    );
  }
}

class CreatePromotionDialog extends StatefulWidget {
  final Promotion? promotion;
  const CreatePromotionDialog({super.key, this.promotion});

  @override
  State<CreatePromotionDialog> createState() => _CreatePromotionDialogState();
}

class _CreatePromotionDialogState extends State<CreatePromotionDialog> {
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

  String? _selectedStoreId; // null = Global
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

    // Load stores if Super Admin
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

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isSaving = true);
    
    try {
      Map<String, dynamic> config = {};
      
      if (_selectedType == 'buy_x_get_y') {
        config = {
          'buy_qty': int.parse(_buyQtyCtrl.text),
          'get_qty': int.parse(_getQtyCtrl.text),
        };
      } else if (_selectedType == 'app_download_bonus') {
        config = {
          'coupon_code': _appCodeCtrl.text,
          'discount_percent': double.parse(_discountCtrl.text),
        };
      } else if (_selectedType == 'spending_goal') {
         config = {
          'amount': double.parse(_spendingAmountCtrl.text),
          'discount_amount': double.parse(_spendingDiscountCtrl.text),
        };
      } else if (_selectedType == 'percentage_discount') {
        config = {
          'discount_percent': double.parse(_discountCtrl.text),
        };
      }

      final userProvider = Provider.of<UserProvider>(context, listen: false);
      String? storeId;
      
      if (userProvider.isSuperAdmin) {
        // Use selected store from dropdown (to be added)
        // storeId = _selectedStoreId; 
        storeId = _selectedStoreId; // We need to define this var and UI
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
    return AlertDialog(
      title: Text(widget.promotion == null ? 'Yeni Kampanya' : 'Kampanyayı Düzenle'),
      content: SizedBox(
        width: 500,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(labelText: 'Kampanya Adı', hintText: 'Örn: Bayram İndirimi'),
                  validator: (v) => v!.isEmpty ? 'Zorunlu' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _descCtrl,
                  decoration: const InputDecoration(labelText: 'Açıklama (Opsiyonel)'),
                ),
                const SizedBox(height: 20),
                
                 // Store Selector (Super Admin Only)
                Consumer<UserProvider>(
                  builder: (context, user, child) {
                    if (!user.isSuperAdmin) return const SizedBox.shrink();
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 20),
                      child: DropdownButtonFormField<String?>(
                        value: _selectedStoreId,
                        decoration: const InputDecoration(
                          labelText: 'Geçerli Mağaza', 
                          helperText: 'Seçilmezse tüm mağazalarda geçerli olur (Global Kampanya)',
                        ),
                        items: [
                          const DropdownMenuItem(value: null, child: Text('Tüm Mağazalar (Global)')),
                          ..._stores.map((s) => DropdownMenuItem(value: s['id'] as String, child: Text(s['name']))),
                        ],
                        onChanged: (v) => setState(() => _selectedStoreId = v),
                      ),
                    );
                  },
                ),

                DropdownButtonFormField<String>(
                  value: _selectedType,
                  decoration: const InputDecoration(labelText: 'Kampanya Tipi'),
                  items: const [
                    DropdownMenuItem(value: 'percentage_discount', child: Text('Genel İndirim (Bayram/Özel Gün)')),
                    DropdownMenuItem(value: 'buy_x_get_y', child: Text('X Al Y Öde (Bedava)')),
                    DropdownMenuItem(value: 'spending_goal', child: Text('Harcama Hedefi (Sepette İndirim)')),
                    DropdownMenuItem(value: 'app_download_bonus', child: Text('Uygulama İndirme Primi')),
                  ],
                  onChanged: (v) => setState(() => _selectedType = v!),
                ),
                const SizedBox(height: 20),
                
                // Dynamic Fields
                if (_selectedType == 'buy_x_get_y') ...[
                   Row(
                     children: [
                       Expanded(child: TextFormField(controller: _buyQtyCtrl, decoration: const InputDecoration(labelText: 'Alınan Adet (X)'), keyboardType: TextInputType.number)),
                       const SizedBox(width: 16),
                       Expanded(child: TextFormField(controller: _getQtyCtrl, decoration: const InputDecoration(labelText: 'Bedava Adet (Y)'), keyboardType: TextInputType.number)),
                     ],
                   ),
                   const Padding(padding: EdgeInsets.only(top: 8), child: Text('Sepette X adet varsa Y adedi en ucuz olandan düşülür.', style: TextStyle(fontSize: 12, color: Colors.grey))),
                ],
                
                if (_selectedType == 'app_download_bonus') ...[
                   TextFormField(controller: _appCodeCtrl, decoration: const InputDecoration(labelText: 'Kupon Kodu')),
                   const SizedBox(height: 12),
                   TextFormField(controller: _discountCtrl, decoration: const InputDecoration(labelText: 'İndirim Oranı (%)'), keyboardType: TextInputType.number),
                   const Padding(padding: EdgeInsets.only(top: 8), child: Text('Mobil uygulamadan ilk girişte bu kupon otomatik tanımlanır.', style: TextStyle(fontSize: 12, color: Colors.grey))),
                ],

                if (_selectedType == 'spending_goal') ...[
                   Row(
                     children: [
                       Expanded(child: TextFormField(controller: _spendingAmountCtrl, decoration: const InputDecoration(labelText: 'Hedef Tutar (TL)'), keyboardType: TextInputType.number)),
                       const SizedBox(width: 16),
                       Expanded(child: TextFormField(controller: _spendingDiscountCtrl, decoration: const InputDecoration(labelText: 'İndirim (TL)'), keyboardType: TextInputType.number)),
                     ],
                   ),
                   const Padding(padding: EdgeInsets.only(top: 8), child: Text('Belirtilen tutarın üzerindeki sepetlerde otomatik indirim düşer.', style: TextStyle(fontSize: 12, color: Colors.grey))),
                ],

                if (_selectedType == 'percentage_discount') ...[
                   TextFormField(controller: _discountCtrl, decoration: const InputDecoration(labelText: 'İndirim Oranı (%)'), keyboardType: TextInputType.number),
                   const Padding(padding: EdgeInsets.only(top: 8), child: Text('Tüm sepet tutarına bu oranda indirim uygulanır.', style: TextStyle(fontSize: 12, color: Colors.grey))),
                ],
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('İptal')),
        ElevatedButton(
          onPressed: _isSaving ? null : _save,
          child: Text(_isSaving ? 'Kaydediliyor...' : (widget.promotion == null ? 'Oluştur' : 'Güncelle')),
        ),
      ],
    );
  }
}
