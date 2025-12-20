import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../models/models.dart';
import '../repositories/repositories.dart';

class StockScreen extends StatefulWidget {
  const StockScreen({super.key});

  @override
  State<StockScreen> createState() => _StockScreenState();
}

class _StockScreenState extends State<StockScreen> {
  final _productRepo = ProductRepository();
  
  List<Product> _lowStockProducts = [];
  List<Product> _outOfStockProducts = [];
  List<Product> _sufficientStockProducts = []; // New list for healthy stock
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadStockData();
  }

  Future<void> _loadStockData() async {
    setState(() => _isLoading = true);
    try {
      final lowStock = await _productRepo.getLowStock(threshold: 10);
      final outOfStock = await _productRepo.getOutOfStock();
      final sufficientStock = await _productRepo.getSufficientStock(threshold: 10);
      
      setState(() {
        _lowStockProducts = lowStock;
        _outOfStockProducts = outOfStock;
        _sufficientStockProducts = sufficientStock;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Hata: ${e.toString()}')),
        );
      }
    }
  }

  Future<void> _updateStock(String productId, int newStock) async {
    try {
      await _productRepo.updateStock(productId, newStock);
      _loadStockData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Stok güncellendi'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Hata: ${e.toString()}'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('STOK YÖNETİMİ',
                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.orange.shade400)),
                    const Text('Stok Durumu', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  ],
                ),
                IconButton(
                  icon: const Icon(LucideIcons.refreshCw),
                  onPressed: _loadStockData,
                ),
              ],
            ),
          ),

          // Stats Cards
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    'Stok Yok',
                    '${_outOfStockProducts.length}',
                    LucideIcons.alertTriangle,
                    Colors.red,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildStatCard(
                    'Kritik Stok',
                    '${_lowStockProducts.length}',
                    LucideIcons.alertCircle,
                    Colors.orange,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildStatCard(
                    'Yeterli Stok',
                    '${_sufficientStockProducts.length}',
                    LucideIcons.packageCheck,
                    Colors.green,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Content
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : DefaultTabController(
                    length: 3, // Changed to 3
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: Container(
                            decoration: BoxDecoration(
                              color: Theme.of(context).cardColor,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: TabBar(
                              indicator: BoxDecoration(
                                color: Colors.blue,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              labelColor: Colors.white,
                              unselectedLabelColor: Colors.grey,
                              tabs: [
                                Tab(text: 'Stok Yok (${_outOfStockProducts.length})'),
                                Tab(text: 'Kritik Stok (${_lowStockProducts.length})'),
                                Tab(text: 'Yeterli (${_sufficientStockProducts.length})'),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Expanded(
                          child: TabBarView(
                            children: [
                              _buildProductList(_outOfStockProducts, Colors.red),
                              _buildProductList(_lowStockProducts, Colors.orange),
                              _buildProductList(_sufficientStockProducts, Colors.green),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade200),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: TextStyle(color: Colors.grey.shade500, fontSize: 13, fontWeight: FontWeight.w500)),
              Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)), // Slightly smaller font
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _updateVariantStock(String variantId, int newStock) async {
    // 1. Snapshot previous state for rollback
    // We can't easily deep copy the lists efficiently here, so we'll rely on reloading data on error.
    
    // 2. Optimistic Update
    setState(() {
      for (var list in [_lowStockProducts, _outOfStockProducts, _sufficientStockProducts]) {
        for (var product in list) {
          if (product.variants != null) {
            for (var variant in product.variants!) {
              if (variant.id == variantId) {
                variant.stockQuantity = newStock;
              }
            }
          }
        }
      }
    });

    try {
      // 3. Perform actual API call
      await _productRepo.updateVariantStock(variantId, newStock);
      
      // We don't need to reload everything, but we might want to re-sort/move products between tabs 
      // if the total stock changed significantly. For now, we'll just keep the optimistic value.
      if (mounted) {
         ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Stok güncellendi'), 
            backgroundColor: Colors.green,
            duration: Duration(milliseconds: 1000), // Short duration for quick feedback
          ),
        );
      }
    } catch (e) {
      // 4. Revert on error (by reloading everything to be safe)
      _loadStockData(); 
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Hata: ${e.toString()}'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Widget _buildProductList(List<Product> products, Color accentColor) {
    if (products.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(LucideIcons.packageCheck, size: 64, color: Colors.green.shade300),
            const SizedBox(height: 16),
            Text('Tüm stoklar yeterli 🎉', style: TextStyle(color: Colors.grey.shade500)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      itemCount: products.length,
      itemBuilder: (context, index) {
        final product = products[index];
        final hasVariants = product.variants != null && product.variants!.isNotEmpty;

        return Card(
          elevation: 0,
          shape: RoundedRectangleBorder(
            side: BorderSide(color: Colors.grey.shade200),
            borderRadius: BorderRadius.circular(12)
          ),
          margin: const EdgeInsets.only(bottom: 12),
          child: Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              tilePadding: const EdgeInsets.all(16),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              collapsedBackgroundColor: Colors.white,
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              // Hide expansion arrow if no variants, effectively making it a static tile if we wanted, 
              // but here we might want to allow update for main product if no variants.
              trailing: hasVariants ? null : const SizedBox.shrink(), 
              title: Row(
                children: [
                  // Product Image
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade200),
                      image: product.imageUrl != null
                          ? DecorationImage(
                              image: NetworkImage(product.imageUrl!),
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                    child: product.imageUrl == null
                        ? Icon(LucideIcons.image, color: Colors.grey.shade300, size: 20)
                        : null,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(product.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                        Text('SKU: ${product.sku}', style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
                      ],
                    ),
                  ),
                ],
              ),
              subtitle: hasVariants 
                  ? Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text('${product.variants!.length} varyasyon', style: TextStyle(color: Colors.blue.shade600, fontSize: 12, fontWeight: FontWeight.w500)),
                    )
                  : null,
              children: hasVariants 
                  ? [_buildVariantList(product)]
                  : [
                      // If no variants, allow editing main stock here essentially or just show details
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                         child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Mevcut Stok: ${product.stockQuantity}', style: const TextStyle(fontWeight: FontWeight.bold)),
                             ElevatedButton.icon(
                              onPressed: () => _showStockUpdateDialog(product),
                              icon: const Icon(LucideIcons.edit, size: 14),
                              label: const Text('Stoğu Düzenle'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: accentColor,
                                foregroundColor: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      )
                    ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildVariantList(Product product) {
    return Column(
      children: [
        const Divider(),
        // Header
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Expanded(flex: 2, child: Text('Varyasyon', style: TextStyle(color: Colors.grey.shade500, fontSize: 12))),
              Expanded(flex: 1, child: Text('SKU', style: TextStyle(color: Colors.grey.shade500, fontSize: 12))),
              Expanded(flex: 1, child: Text('Fiyat', style: TextStyle(color: Colors.grey.shade500, fontSize: 12))),
              Expanded(flex: 2, child: Text('Stok', style: TextStyle(color: Colors.grey.shade500, fontSize: 12))),
            ],
          ),
        ),
        ...product.variants!.map((variant) => _buildVariantRow(variant)).toList(),
      ],
    );
  }

  Widget _buildVariantRow(ProductVariant variant) {
    final TextEditingController stockController = TextEditingController(text: variant.stockQuantity.toString());
    
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            flex: 2, 
            child: Text(variant.name, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13))
          ),
          Expanded(
            flex: 1, 
            child: Text(variant.sku, style: TextStyle(color: Colors.grey.shade600, fontSize: 12))
          ),
          Expanded(
            flex: 1, 
            child: Text('₺${variant.price?.toStringAsFixed(2) ?? '-'}', style: const TextStyle(fontSize: 13))
          ),
          Expanded(
            flex: 2, 
            child: Row(
              children: [
                SizedBox(
                  width: 80,
                  height: 36,
                  child: TextField(
                    controller: stockController,
                    keyboardType: TextInputType.number,
                    style: const TextStyle(fontSize: 13),
                    decoration: InputDecoration(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: Colors.blue)),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: () {
                    final newStock = int.tryParse(stockController.text);
                    if (newStock != null) {
                      _updateVariantStock(variant.id, newStock);
                    }
                  },
                  icon: const Icon(LucideIcons.save, size: 18, color: Colors.green),
                  tooltip: 'Kaydet',
                )
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showStockUpdateDialog(Product product) {
    final controller = TextEditingController(text: '10');
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Stok Güncelle'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(product.name, style: const TextStyle(fontWeight: FontWeight.bold)),
            Text('Mevcut stok: ${product.stockQuantity}', style: TextStyle(color: Colors.grey.shade600)),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Yeni stok miktarı',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('İptal'),
          ),
          ElevatedButton(
            onPressed: () {
              final newStock = int.tryParse(controller.text);
              if (newStock != null && newStock >= 0) {
                Navigator.pop(context);
                _updateStock(product.id, newStock);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
            ),
            child: const Text('Güncelle'),
          ),
        ],
      ),
    );
  }
}
