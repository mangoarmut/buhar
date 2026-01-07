
import '../theme/app_colors.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/models.dart';
import '../repositories/repositories.dart';
import '../services/promotion_engine.dart';
import '../theme/theme_provider.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';

class CreateOrderScreen extends StatefulWidget {
  const CreateOrderScreen({super.key});

  @override
  State<CreateOrderScreen> createState() => _CreateOrderScreenState();
}

class _CreateOrderScreenState extends State<CreateOrderScreen> {
  final _productRepo = ProductRepository();
  final _customerRepo = CustomerRepository();
  final _orderRepo = OrderRepository();
  final _promoEngine = PromotionEngine();

  // State
  List<Product> _searchResults = [];
  bool _isSearching = false;
  Timer? _debounce;
  final _searchCtrl = TextEditingController();

  List<CartItem> _cart = [];
  PromotionResult? _promoResult;
  bool _calculatingPromo = false;

  Customer? _selectedCustomer;
  // TODO: Add customer search logic if needed, for now just simple "Guest" or select logic

  @override
  void initState() {
    super.initState();
    // Pre-load some products?
    _searchProducts('');
  }

  void _searchProducts(String query) async {
    setState(() => _isSearching = true);
    try {
      final storeId = Provider.of<UserProvider>(context, listen: false).assignedStoreId;
      final products = await _productRepo.getProducts(search: query.isEmpty ? null : query, limit: 10, storeId: storeId);
      setState(() => _searchResults = products);
    } catch (e) {
      print(e);
    } finally {
      if (mounted) setState(() => _isSearching = false);
    }
  }

  void _addToCart(Product p) {
    setState(() {
      final existing = _cart.indexWhere((c) => c.product.id == p.id);
      if (existing != -1) {
        _cart[existing].quantity++;
      } else {
        _cart.add(CartItem(product: p));
      }
    });
    _recalcTotal();
  }

  void _removeFromCart(CartItem item) {
    setState(() {
      _cart.remove(item);
    });
    _recalcTotal();
  }

  void _updateQty(CartItem item, int delta) {
    setState(() {
      item.quantity += delta;
      if (item.quantity <= 0) {
        _cart.remove(item);
      }
    });
    _recalcTotal();
  }

  Future<void> _recalcTotal() async {
    setState(() => _calculatingPromo = true);
    try {
      final result = await _promoEngine.calculate(_cart);
      setState(() => _promoResult = result);
    } finally {
      if (mounted) setState(() => _calculatingPromo = false);
    }
  }

  Future<void> _createOrder() async {
    if (_cart.isEmpty) return;
    if (_selectedCustomer == null) {
      // Prompt for customer or use Guest
      // For speed, let's create a quick guest
    }

    // Creating order logic would go here
    // But for this task boundaries, UI verification is key first.
    
    // Simulate creation
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Sipariş oluşturuldu!')));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Yeni Sipariş (POS)'),
        elevation: 0,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        iconTheme: IconThemeData(color: Theme.of(context).textTheme.bodyLarge?.color),
        titleTextStyle: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color, fontSize: 18, fontWeight: FontWeight.bold),
      ),
      body: Row(
        children: [
          // Left: Product Search
          Expanded(
            flex: 3,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: TextField(
                    controller: _searchCtrl,
                    decoration: const InputDecoration(
                      hintText: 'Ürün Ara...',
                      prefixIcon: Icon(LucideIcons.search),
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (val) {
                      if (_debounce?.isActive ?? false) _debounce!.cancel();
                      _debounce = Timer(const Duration(milliseconds: 300), () => _searchProducts(val));
                    },
                  ),
                ),
                Expanded(
                  child: _isSearching 
                    ? const Center(child: CircularProgressIndicator())
                    : ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: _searchResults.length,
                        separatorBuilder: (_,__) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final p = _searchResults[index];
                          return Card(
                            child: ListTile(
                              leading: Container(
                                width: 40, height: 40,
                                color: AppColors.lightBorder,
                                child: (p.imageUrl != null) 
                                  ? Image.network(p.imageUrl!, fit: BoxFit.cover)
                                  : const Icon(LucideIcons.image),
                              ),
                              title: Text(p.name),
                              subtitle: Text('${p.price} TL'),
                              trailing: IconButton(
                                icon: const Icon(LucideIcons.plusCircle, color: AppColors.primary),
                                onPressed: () => _addToCart(p),
                              ),
                            ),
                          );
                        },
                      ),
                ),
              ],
            ),
          ),
          const VerticalDivider(width: 1),
          // Right: Cart
          Expanded(
            flex: 2,
            child: Column(
              children: [
                // Cart Header
                Container(
                  padding: const EdgeInsets.all(16),
                  color: Theme.of(context).cardTheme.color,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Sepet', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      Chip(label: Text('${_cart.length} Ürün')),
                    ],
                  ),
                ),
                Expanded(
                  child: _cart.isEmpty
                      ? Center(child: Text('Sepet boş', style: TextStyle(color: Colors.grey.shade400)))
                      : ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: _cart.length,
                          separatorBuilder: (_,__) => const Divider(),
                          itemBuilder: (context, index) {
                            final item = _cart[index];
                            return Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(item.product.name, style: const TextStyle(fontWeight: FontWeight.w500)),
                                      Text('${item.product.price} TL x ${item.quantity}', style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
                                    ],
                                  ),
                                ),
                                Row(
                                  children: [
                                    IconButton(
                                      icon: const Icon(LucideIcons.minusCircle, size: 20),
                                      onPressed: () => _updateQty(item, -1),
                                    ),
                                    Text('${item.quantity}', style: const TextStyle(fontWeight: FontWeight.bold)),
                                    IconButton(
                                      icon: const Icon(LucideIcons.plusCircle, size: 20),
                                      onPressed: () => _updateQty(item, 1),
                                    ),
                                  ],
                                ),
                                Text('₺${item.subtotal.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold)),
                              ],
                            );
                          },
                        ),
                ),
                // Totals Section
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardTheme.color,
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -4))],
                  ),
                  child: Column(
                    children: [
                      _buildRow('Ara Toplam', _promoResult?.originalTotal ?? 0),
                      if ((_promoResult?.discountAmount ?? 0) > 0) ...[
                         const Divider(),
                         ...(_promoResult?.appliedPromotions ?? []).map((s) => 
                           Padding(
                             padding: const EdgeInsets.symmetric(vertical: 4),
                             child: Row(
                               mainAxisAlignment: MainAxisAlignment.spaceBetween,
                               children: [
                                 Text(s.split(':')[0], style: const TextStyle(color: Colors.green, fontSize: 12)),
                                 Text(s.split(':')[1], style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 12)),
                               ],
                             ),
                           )
                         ),
                         const Divider(),
                         _buildRow('İndirim', -(_promoResult?.discountAmount ?? 0), isGreen: true),
                      ],
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('GENEL TOPLAM', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          Text('₺${_promoResult?.finalTotal.toStringAsFixed(2) ?? "0.00"}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: AppColors.primary)),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _cart.isEmpty ? null : _createOrder,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text('Siparişi Tamamla', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRow(String label, double val, {bool isGreen = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: isGreen ? Colors.green : null)),
          Text('₺${val.toStringAsFixed(2)}', style: TextStyle(fontWeight: FontWeight.bold, color: isGreen ? Colors.green : null)),
        ],
      ),
    );
  }
}
