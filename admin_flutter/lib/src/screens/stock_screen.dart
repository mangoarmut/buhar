import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../models/models.dart';
import '../models/warehouse.dart';
import '../models/inventory_item.dart';
import '../repositories/repositories.dart';
import '../repositories/warehouse_repository.dart';
import '../repositories/inventory_repository.dart';

import '../widgets/widgets.dart';
import '../widgets/header_v2.dart';
import '../widgets/modern_card.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import '../theme/theme_provider.dart';

class StockScreen extends StatefulWidget {
  const StockScreen({super.key});

  @override
  State<StockScreen> createState() => _StockScreenState();
}

class _StockScreenState extends State<StockScreen> {
  final _productRepo = ProductRepository();
  final _warehouseRepo = WarehouseRepository();
  final _inventoryRepo = InventoryRepository();
  
  List<Product> _lowStockProducts = [];
  List<Product> _outOfStockProducts = [];
  List<Product> _sufficientStockProducts = [];
  
  List<Warehouse> _warehouses = [];
  Warehouse? _selectedWarehouse; // null = Global View
  
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    setState(() => _isLoading = true);
    try {
      final warehouses = await _warehouseRepo.getWarehouses();
      setState(() => _warehouses = warehouses);
      await _loadStockData();
    } catch (e) {
      if (mounted) _showError('Depolar yüklenirken hata oluştu: $e');
    }
  }

  Future<void> _loadStockData() async {
    setState(() => _isLoading = true);
    try {
      List<Product> lowStock, outOfStock, sufficientStock;

      if (_selectedWarehouse == null) {
        // Global View (using Products table)
        final storeId = Provider.of<UserProvider>(context, listen: false).assignedStoreId;
        lowStock = await _productRepo.getLowStock(threshold: 10, storeId: storeId);
        outOfStock = await _productRepo.getOutOfStock(storeId: storeId);
        sufficientStock = await _productRepo.getSufficientStock(threshold: 10, storeId: storeId);
      } else {
        // Warehouse View (using Inventory table)
        final wId = _selectedWarehouse!.id;
        final lowItems = await _inventoryRepo.getLowStock(warehouseId: wId, threshold: 10);
        final outItems = await _inventoryRepo.getOutOfStock(warehouseId: wId);
        final suffItems = await _inventoryRepo.getSufficientStock(warehouseId: wId, threshold: 10);

        lowStock = _mapInventoryToProducts(lowItems);
        outOfStock = _mapInventoryToProducts(outItems);
        sufficientStock = _mapInventoryToProducts(suffItems);
      }
      
      setState(() {
        _lowStockProducts = lowStock;
        _outOfStockProducts = outOfStock;
        _sufficientStockProducts = sufficientStock;
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) _showError('Stok verisi yüklenirken hata: $e');
      setState(() => _isLoading = false);
    }
  }

  List<Product> _mapInventoryToProducts(List<InventoryItem> items) {
    // Convert InventoryItems back to Product objects for UI display
    // We override stockQuantity to reflect the WAREHOUSE stock, not global.
    return items.map((item) {
      if (item.product == null) return null;
      
      // Create a copy of the product with modified stock
      // If the item maps to a variant, we should only include THAT variant in the product's variants list
      final originalProduct = item.product!;
      
      List<ProductVariant>? tailoredVariants;
      if (item.productVariantId != null && item.variant != null) {
        final variantCopy = item.variant!;
        variantCopy.stockQuantity = item.quantity; // Override with warehouse stock
        tailoredVariants = [variantCopy];
      } else {
        // Simple product or no variant specific
        tailoredVariants = originalProduct.variants; 
      }

      // Reconstruct Product (Manual 'copyWith' since we don't have one generated yet)
      return Product(
        id: originalProduct.id,
        name: originalProduct.name,
        slug: originalProduct.slug,
        sku: originalProduct.sku,
        description: originalProduct.description,
        shortDescription: originalProduct.shortDescription,
        price: originalProduct.price,
        comparePrice: originalProduct.comparePrice,
        costPrice: originalProduct.costPrice,
        stockQuantity: item.quantity, // CRITICAL: This is the warehouse stock!
        stockStatus: item.quantity <= 0 ? 'out_of_stock' : (item.quantity <= 10 ? 'low_stock' : 'in_stock'),
        lowStockThreshold: originalProduct.lowStockThreshold,
        categoryId: originalProduct.categoryId,
        brandId: originalProduct.brandId,
        imageUrl: originalProduct.imageUrl,
        galleryUrls: originalProduct.galleryUrls,
        variants: tailoredVariants,
        weight: originalProduct.weight,
        dimensions: originalProduct.dimensions,
        isActive: originalProduct.isActive,
        isFeatured: originalProduct.isFeatured,
        createdAt: originalProduct.createdAt,
        updatedAt: originalProduct.updatedAt,
      );
    }).whereType<Product>().toList();
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  Future<void> _updateStock(String productId, int newStock) async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    
    // Approval Workflow for Editors
    if (userProvider.isEditor) {
      _showRequestDialog(
        productId: productId, 
        currentQty: _getOriginalStock(productId), 
        newQty: newStock
      );
      return; 
    }

    try {
      if (_selectedWarehouse == null) {
        // Legacy/Global update (update products table)
        if (_warehouses.isNotEmpty) {
           _showError('Lütfen işlem yapılacak depoyu seçiniz.');
           return;
        }
        await _productRepo.updateStock(productId, newStock);
      } else {
        // Update Inventory in specific warehouse
        await _inventoryRepo.updateStock(
          warehouseId: _selectedWarehouse!.id, 
          productId: productId, 
          quantity: newStock
        );
      }
      
      _loadStockData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Stok güncellendi'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      _showError('Hata: ${e.toString()}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Container(
            height: 64,
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 24),
            decoration: BoxDecoration(
              color: theme.scaffoldBackgroundColor,
              border: Border(bottom: BorderSide(color: theme.dividerColor)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('STOK YÖNETİMİ', 
                         style: theme.textTheme.labelSmall?.copyWith(color: Colors.orange.shade400, fontWeight: FontWeight.bold)),
                    Row(
                      children: [
                        Text('Stok Durumu', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                        const SizedBox(width: 16),
                        // Warehouse Dropdown
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                          decoration: BoxDecoration(
                            color: theme.cardColor,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: theme.dividerColor),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<Warehouse>(
                              value: _selectedWarehouse,
                              dropdownColor: theme.cardColor,
                              hint: Text('Tüm Depolar (Genel)', style: theme.textTheme.bodyMedium),
                              icon: Icon(LucideIcons.chevronDown, size: 16, color: theme.iconTheme.color),
                              items: [
                                DropdownMenuItem<Warehouse>(
                                  value: null,
                                  child: Text('Tüm Depolar (Genel)', style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold)),
                                ),
                                ..._warehouses.map((w) {
                                  return DropdownMenuItem(
                                    value: w,
                                    child: Text(w.name, style: theme.textTheme.bodyMedium),
                                  );
                                }),
                              ],
                              onChanged: (Warehouse? newValue) {
                                setState(() {
                                  _selectedWarehouse = newValue;
                                });
                                _loadStockData();
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(LucideIcons.refreshCw),
                  onPressed: _loadStockData,
                  tooltip: 'Yenile',
                ),
              ],
            ),
          ),

          // Stats Cards
          Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              children: [
                Expanded(
                  child: _buildModernStatCard(
                    'Stok Yok',
                    '${_outOfStockProducts.length}',
                    LucideIcons.alertTriangle,
                    Colors.red,
                    'Tükendi',
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildModernStatCard(
                    'Kritik Stok',
                    '${_lowStockProducts.length}',
                    LucideIcons.alertCircle,
                    Colors.orange,
                    '< 10 Adet',
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildModernStatCard(
                    'Yeterli Stok',
                    '${_sufficientStockProducts.length}',
                    LucideIcons.packageCheck,
                    Colors.green,
                    'Sorunsuz',
                  ),
                ),
              ],
            ),
          ),

          // Content
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : DefaultTabController(
                    length: 3, 
                    child: Column(
                      children: [
                         Container(
                           margin: const EdgeInsets.symmetric(horizontal: 24),
                           decoration: BoxDecoration(
                             border: Border(bottom: BorderSide(color: theme.dividerColor)),
                           ),
                           child: TabBar(
                             isScrollable: true,
                             indicatorColor: theme.primaryColor,
                             indicatorWeight: 3,
                             labelColor: theme.primaryColor,
                             unselectedLabelColor: theme.textTheme.bodyMedium?.color?.withOpacity(0.6),
                             labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                             tabs: [
                               Tab(text: 'Stok Yok (${_outOfStockProducts.length})'),
                               Tab(text: 'Kritik Seviye (${_lowStockProducts.length})'),
                               Tab(text: 'Yeterli Stok (${_sufficientStockProducts.length})'),
                             ],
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

  Future<void> _updateVariantStock(String productId, String variantId, int newStock) async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);

    // Approval Workflow for Editors
    if (userProvider.isEditor) {
      // Find current stock for this variant to pass as 'currentQty'
      // Find current stock for this variant to pass as 'currentQty'
      // We use _getOriginalVariantStock directly below.
      // ... logic to find qty ...
      // For now, let's just use what we have in UI or fetch. 
      // Actually we have it in the optimistic update block above, but that block runs first.
      // We should probably revert optimistic update if it's a request.
      
      // Let's refactor: Check role first.
      _showRequestDialog(
        productId: productId, 
        variantId: variantId,
        currentQty: _getOriginalVariantStock(productId, variantId), 
        newQty: newStock
      );
      return;
    }

    // 1. Optimistic Update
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
      if (_selectedWarehouse == null) {
        // Global update via ProductRepo
        await _productRepo.updateVariantStock(variantId, newStock);
      } else {
        // Warehouse update via InventoryRepo
        await _inventoryRepo.updateStock(
          warehouseId: _selectedWarehouse!.id,
          productId: productId,
          variantId: variantId,
          quantity: newStock,
        );
      }
      
      if (mounted) {
         ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Stok güncellendi'), 
            backgroundColor: Colors.green,
            duration: Duration(milliseconds: 1000), 
          ),
        );
      }
    } catch (e) {
      _loadStockData(); // Revert on error
      if (mounted) _showError('Hata: ${e.toString()}');
    }
  }

  Widget _buildModernStatCard(String title, String value, IconData icon, Color color, String subtext) {
    return ModernCard(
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
              Text(title, style: TextStyle(color: Theme.of(context).hintColor, fontSize: 13, fontWeight: FontWeight.w500)),
              const SizedBox(height: 4),
              Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 24)),
              const SizedBox(height: 4),
              Text(subtext, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProductList(List<Product> products, Color accentColor) {
    if (products.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(LucideIcons.packageCheck, size: 64, color: Colors.green.shade300),
            const SizedBox(height: 16),
            Text('Bu kategoride ürün yok 🎉', style: TextStyle(color: Theme.of(context).disabledColor)),
          ],
        ),
      );
    }
    
    final theme = Theme.of(context);

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      itemCount: products.length,
      itemBuilder: (context, index) {
        final product = products[index];
        final hasVariants = product.variants != null && product.variants!.isNotEmpty;

        return Card(
          elevation: 0,
          color: theme.cardColor,
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(
            side: BorderSide(color: theme.dividerColor),
            borderRadius: BorderRadius.circular(12)
          ),
          child: Theme(
            data: theme.copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              tilePadding: const EdgeInsets.all(16),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              collapsedBackgroundColor: theme.cardColor,
              backgroundColor: theme.cardColor,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              trailing: hasVariants 
                  ? Icon(LucideIcons.chevronDown, size: 20, color: theme.iconTheme.color)
                  : const SizedBox.shrink(),
              title: Row(
                children: [
                   NetworkImageWrapper(
                    imageUrl: product.imageUrl,
                    width: 48,
                    height: 48,
                    borderRadius: 8,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(product.name, style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
                        const SizedBox(height: 4),
                        Text('SKU: ${product.sku}', style: theme.textTheme.bodySmall?.copyWith(color: theme.hintColor)),
                      ],
                    ),
                  ),
                ],
              ),
              subtitle: hasVariants 
                  ? Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text('${product.variants!.length} varyasyon', style: TextStyle(color: theme.primaryColor, fontSize: 12, fontWeight: FontWeight.w500)),
                    )
                  : null,
              children: hasVariants 
                  ? [_buildVariantList(product)]
                  : [
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Row(
                          children: [
                            Text('Stok:', style: theme.textTheme.bodyMedium),
                            const SizedBox(width: 12),
                            SizedBox(
                              width: 100,
                              height: 40,
                              child: TextField(
                                controller: TextEditingController(text: product.stockQuantity.toString()),
                                keyboardType: TextInputType.number,
                                style: theme.textTheme.bodyMedium,
                                decoration: InputDecoration(
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                                  filled: true,
                                  fillColor: theme.inputDecorationTheme.fillColor ?? theme.scaffoldBackgroundColor,
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: theme.dividerColor)),
                                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: accentColor)),
                                ),
                                onSubmitted: (val) {
                                  final newStock = int.tryParse(val);
                                  if (newStock != null) {
                                    _updateStock(product.id, newStock);
                                  }
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text('(Enter ile kaydet)', style: theme.textTheme.bodySmall?.copyWith(color: theme.hintColor)),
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
    var theme = Theme.of(context);
    return Column(
      children: [
        Divider(color: theme.dividerColor),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Expanded(flex: 2, child: Text('Varyasyon', style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold))),
              Expanded(flex: 1, child: Text('SKU', style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold))),
              Expanded(flex: 1, child: Text('Fiyat', style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold))),
              Expanded(flex: 2, child: Text('Stok', style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold))),
            ],
          ),
        ),
        ...product.variants!.map((variant) => _buildVariantRow(variant, product.id)).toList(),
      ],
    );
  }

  Widget _buildVariantRow(ProductVariant variant, String productId) {
    final theme = Theme.of(context);
    final TextEditingController stockController = TextEditingController(text: variant.stockQuantity.toString());
    
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            flex: 2, 
            child: Text(variant.name, style: theme.textTheme.bodyMedium)
          ),
          Expanded(
            flex: 1, 
            child: Text(variant.sku, style: theme.textTheme.bodySmall)
          ),
          Expanded(
            flex: 1, 
            child: Text('₺${variant.price?.toStringAsFixed(2) ?? '-'}', style: theme.textTheme.bodyMedium)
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
                    style: theme.textTheme.bodyMedium?.copyWith(fontSize: 13),
                    decoration: InputDecoration(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
                      filled: true,
                      fillColor: theme.inputDecorationTheme.fillColor ?? theme.scaffoldBackgroundColor,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: theme.dividerColor)),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: theme.primaryColor)),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: () {
                    final newStock = int.tryParse(stockController.text);
                    if (newStock != null) {
                      _updateVariantStock(productId, variant.id, newStock);
                    }
                  },
                  icon: const Icon(LucideIcons.save, size: 18),
                  color: Colors.green, // Keep green as it's a success action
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
  // Helper to find original stock for request
  int _getOriginalStock(String productId) {
    for (var list in [_lowStockProducts, _outOfStockProducts, _sufficientStockProducts]) {
      for (var p in list) {
        if (p.id == productId) return p.stockQuantity;
      }
    }
    return 0;
  }

  int _getOriginalVariantStock(String productId, String variantId) {
    for (var list in [_lowStockProducts, _outOfStockProducts, _sufficientStockProducts]) {
      for (var p in list) {
        if (p.id == productId && p.variants != null) {
          for (var v in p.variants!) {
            if (v.id == variantId) return v.stockQuantity;
          }
        }
      }
    }
    return 0;
  }

  void _showRequestDialog({required String productId, String? variantId, required int currentQty, required int newQty}) {
     // Dialog to ask for Reason
     final reasonCtrl = TextEditingController();
     
     showDialog(
       context: context,
       builder: (context) => AlertDialog(
         title: const Text('Stok Değişiklik Talebi'),
         content: Column(
           mainAxisSize: MainAxisSize.min,
           children: [
             const Text('Bu değişiklik için yönetici onayı gereklidir.', style: TextStyle(color: Colors.orange)),
             const SizedBox(height: 16),
             Text('Yeni Miktar: $newQty'),
             const SizedBox(height: 16),
             TextField(
               controller: reasonCtrl,
               decoration: const InputDecoration(
                 labelText: 'Sebep (Örn: Sayım hatası)',
                 border: OutlineInputBorder(),
               ),
               maxLines: 2,
             ),
           ],
         ),
         actions: [
           TextButton(onPressed: () => Navigator.pop(context), child: const Text('İptal')),
           ElevatedButton(
             onPressed: () async {
               Navigator.pop(context);
               try {
                 await _productRepo.requestStockChange(
                   productId: productId,
                   variantId: variantId,
                   warehouseId: _selectedWarehouse?.id,
                   currentQuantity: currentQty,
                   newQuantity: newQty,
                   reason: reasonCtrl.text,
                 );
                 if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Talep gönderildi ✅'), backgroundColor: Colors.blue));
               } catch (e) {
                 if (mounted) _showError('Talep hatası: $e');
               }
             }, 
             child: const Text('Talep Gönder')
           )
         ],
       ),
     );
  }
}
