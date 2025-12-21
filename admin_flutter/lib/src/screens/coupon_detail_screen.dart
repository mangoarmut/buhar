import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../models/coupon.dart';
import '../repositories/coupon_repository.dart';
import '../theme/theme_provider.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart'; // For store query

class CouponDetailScreen extends StatefulWidget {
  final Coupon? coupon;
  final VoidCallback onBack;

  const CouponDetailScreen({super.key, this.coupon, required this.onBack});

  @override
  State<CouponDetailScreen> createState() => _CouponDetailScreenState();
}

class _CouponDetailScreenState extends State<CouponDetailScreen> {
  final _formKey = GlobalKey<FormState>();
  final _repo = CouponRepository();
  
  late TextEditingController _codeCtrl;
  late TextEditingController _valueCtrl;
  late TextEditingController _minPurchaseCtrl;
  late TextEditingController _usageLimitCtrl;
  
  String _discountType = 'percentage';
  bool _isActive = true;
  DateTime? _startDate;
  DateTime? _endDate;
  bool _isSaving = false;

  String? _selectedStoreId;
  List<Map<String, dynamic>> _stores = [];

  @override
  void initState() {
    super.initState();
    _codeCtrl = TextEditingController(text: widget.coupon?.code ?? '');
    _valueCtrl = TextEditingController(text: widget.coupon?.discountValue.toString() ?? '');
    _minPurchaseCtrl = TextEditingController(text: widget.coupon?.minPurchaseAmount.toString() ?? '0');
    _usageLimitCtrl = TextEditingController(text: widget.coupon?.usageLimit?.toString() ?? '');
    
    if (widget.coupon != null) {
      _discountType = widget.coupon!.discountType;
      _isActive = widget.coupon!.isActive;
      _startDate = widget.coupon!.startDate;
      _endDate = widget.coupon!.endDate;
      _selectedStoreId = widget.coupon!.storeId;
    } else {
      _startDate = DateTime.now();
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
       final userProvider = Provider.of<UserProvider>(context, listen: false);
       if (userProvider.isSuperAdmin) {
         _loadStores();
       }
    });
  }

  Future<void> _loadStores() async {
    try {
      final response = await Supabase.instance.client.from('stores').select('id, name').order('name');
      if (mounted) {
        setState(() {
          _stores = List<Map<String, dynamic>>.from(response);
        });
      }
    } catch (e) {
      // Handle error
    }
  }

  @override
  void dispose() {
    _codeCtrl.dispose();
    _valueCtrl.dispose();
    _minPurchaseCtrl.dispose();
    _usageLimitCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isSaving = true);
    
    try {
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      String? storeId;
      if (userProvider.isSuperAdmin) {
        storeId = _selectedStoreId;
      } else {
        storeId = userProvider.assignedStoreId;
      }

      final coupon = Coupon(
        id: widget.coupon?.id ?? '', 
        code: _codeCtrl.text.toUpperCase(),
        discountType: _discountType,
        discountValue: double.parse(_valueCtrl.text),
        minPurchaseAmount: double.tryParse(_minPurchaseCtrl.text) ?? 0,
        startDate: _startDate,
        endDate: _endDate,
        usageLimit: int.tryParse(_usageLimitCtrl.text),
        isActive: _isActive,
        storeId: storeId,
      );

      if (widget.coupon == null) {
        // Create
        // Need to check specific implementation of repo insert. 
        // Assuming repo .toJson() maps it correctly. 
        // We need to ensure we don't send empty ID for insert if primary key is UUID default.
        // We will modify repo insert to exclude ID.
        await _repo.createCoupon(coupon);
      } else {
        // Update
        await _repo.updateCoupon(coupon);
      }

      widget.onBack();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hata: $e')));
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                IconButton(
                  onPressed: widget.onBack,
                  icon: const Icon(LucideIcons.arrowLeft, size: 20),
                  style: IconButton.styleFrom(
                    backgroundColor: Theme.of(context).cardColor,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: BorderSide(color: Theme.of(context).dividerColor)),
                  ),
                ),
                const SizedBox(width: 16),
                Text(
                  widget.coupon == null ? 'Yeni Kupon' : 'Kuponu Düzenle', 
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)
                ),
                const Spacer(),
                ElevatedButton.icon(
                  onPressed: _isSaving ? null : _save,
                  icon: _isSaving 
                      ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Icon(LucideIcons.save, size: 16),
                  label: const Text('Kaydet'),
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
                ),
              ],
            ),
            const SizedBox(height: 32),

            // Form
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 2,
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Temel Bilgiler', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _codeCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Kupon Kodu',
                              hintText: 'örn. YAZ2024',
                              border: OutlineInputBorder(),
                            ),
                            textCapitalization: TextCapitalization.characters,
                            validator: (v) => v == null || v.isEmpty ? 'Kodu giriniz' : null,
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: DropdownButtonFormField<String>(
                                  value: _discountType,
                                  decoration: const InputDecoration(labelText: 'İndirim Tipi', border: OutlineInputBorder()),
                                  items: const [
                                    DropdownMenuItem(value: 'percentage', child: Text('Yüzde (%)')),
                                    DropdownMenuItem(value: 'fixed_amount', child: Text('Sabit Tutar (₺)')),
                                  ],
                                  onChanged: (v) => setState(() => _discountType = v!),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: TextFormField(
                                  controller: _valueCtrl,
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(labelText: 'Değer', border: OutlineInputBorder()),
                                  validator: (v) => v == null || v.isEmpty ? 'Değeri giriniz' : null,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _minPurchaseCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Minimum Sepet Tutarı',
                              hintText: '0',
                              border: OutlineInputBorder(),
                            ),
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _usageLimitCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Kullanım Limiti',
                              hintText: 'Boş bırakılırsa limitsiz',
                              border: OutlineInputBorder(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 24),
                
                // Right Column (Date & Status)
                Expanded(
                  flex: 1,
                  child: Column(
                    children: [
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Durum', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                              const SizedBox(height: 16),
                              SwitchListTile(
                                title: const Text('Aktif'),
                                value: _isActive,
                                onChanged: (v) => setState(() => _isActive = v),
                                contentPadding: EdgeInsets.zero,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      
                      // Store Selector (Super Admin)
                      Consumer<UserProvider>(
                        builder: (context, user, child) {
                          if (!user.isSuperAdmin) return const SizedBox.shrink();
                          return Column(
                            children: [
                              Card(
                                child: Padding(
                                  padding: const EdgeInsets.all(24),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text('Mağaza', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                      const SizedBox(height: 16),
                                      DropdownButtonFormField<String?>(
                                        value: _selectedStoreId,
                                        isExpanded: true,
                                        decoration: const InputDecoration(
                                          border: OutlineInputBorder(),
                                          helperText: 'Boş bırakılırsa tüm mağazalarda geçerli (Global)',
                                          helperMaxLines: 2,
                                        ),
                                        items: [
                                          const DropdownMenuItem(value: null, child: Text('Tüm Mağazalar (Global)')),
                                          ..._stores.map((s) => DropdownMenuItem(value: s['id'] as String, child: Text(s['name']))),
                                        ],
                                        onChanged: (v) => setState(() => _selectedStoreId = v),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 24),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 24),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Zamanlama', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                              const SizedBox(height: 16),
                              ListTile(
                                title: const Text('Başlangıç Tarihi'),
                                subtitle: Text(_startDate?.toString().split(' ')[0] ?? 'Seçilmedi'),
                                trailing: const Icon(LucideIcons.calendar),
                                onTap: () async {
                                  final date = await showDatePicker(
                                    context: context,
                                    initialDate: _startDate ?? DateTime.now(),
                                    firstDate: DateTime.now().subtract(const Duration(days: 1)),
                                    lastDate: DateTime(2030),
                                  );
                                  if (date != null) setState(() => _startDate = date);
                                },
                                contentPadding: EdgeInsets.zero,
                              ),
                              const Divider(),
                              ListTile(
                                title: const Text('Bitiş Tarihi'),
                                subtitle: Text(_endDate?.toString().split(' ')[0] ?? 'Süresiz'),
                                trailing: const Icon(LucideIcons.calendar),
                                onTap: () async {
                                  final date = await showDatePicker(
                                    context: context,
                                    initialDate: _endDate ?? DateTime.now().add(const Duration(days: 7)),
                                    firstDate: DateTime.now(),
                                    lastDate: DateTime(2030),
                                  );
                                  if (date != null) setState(() => _endDate = date);
                                },
                                contentPadding: EdgeInsets.zero,
                              ),
                            ],
                          ),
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
}
