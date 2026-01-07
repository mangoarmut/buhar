import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../models/models.dart';
import '../models/warehouse.dart';
import '../models/inventory_item.dart';
import '../repositories/repositories.dart';
import '../repositories/warehouse_repository.dart';
import '../repositories/inventory_repository.dart';

import '../widgets/widgets.dart';
import '../widgets/inventory_table_view.dart';
import '../widgets/header_v2.dart';
import '../widgets/modern_card.dart';
import '../widgets/fuse_cards.dart';
import '../widgets/bulk_price_update_dialog.dart';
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
  List<Product> _products = [];
  int _totalCount = 0;
  int _currentPage = 1;
  int _pageSize = 25; // Default 25, options: 25, 50, 100
  String? _activeStatus; // null = all, 'out_of_stock', 'low_stock', 'in_stock'
  
  // Selection for bulk operations
  Set<String> _selectedProductIds = {};
  bool get _allSelected => _products.isNotEmpty && _selectedProductIds.length == _products.length;
  
  List<Warehouse> _warehouses = [];
  Warehouse? _selectedWarehouse; // null = Global View
  
  // Search, Filter, Sort
  String _searchQuery = '';
  String? _selectedBrandId;
  String? _selectedCategoryId;
  String _sortBy = 'stock_asc'; // stock_asc, stock_desc, name_asc, name_desc, price_asc, price_desc
  
  List<Brand> _brands = [];
  List<Category> _categories = [];
  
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
      final brands = await BrandRepository().getBrands();
      final categories = await CategoryRepository().getCategories();
      setState(() {
        _warehouses = warehouses;
        _brands = brands;
        _categories = categories;
      });
      await _loadProducts(); // Renamed from _loadStockData
    } catch (e) {
      if (mounted) _showError('Depolar yüklenirken hata oluştu: $e');
    }
  }

  Future<void> _loadProducts() async {
    setState(() => _isLoading = true);
    try {
      final storeId = Provider.of<UserProvider>(context, listen: false).currentStoreId;
      print('DEBUG: Loading products for Store ID: $storeId with Status: $_activeStatus');
      List<Product> fetchedProducts = [];
      int count = 0;

      // Map sortBy to actual column names
      String orderByColumn = _sortBy.split('_')[0];
      if (orderByColumn == 'stock') orderByColumn = 'stock_quantity';
      
      if (_selectedWarehouse == null) {
        // Global View
        // Fetch paginated products with status filter
        fetchedProducts = await _productRepo.getProducts(
          page: _currentPage,
          limit: _pageSize,
          stockStatus: _activeStatus,
          storeId: storeId,
          search: _searchQuery.isNotEmpty ? _searchQuery : null,
          brandId: _selectedBrandId,
          categoryId: _selectedCategoryId,
          orderBy: orderByColumn,
          ascending: _sortBy.split('_')[1] == 'asc',
        );
        
        // Count (approximate or separate count query)
        count = await _productRepo.getCount(
          stockStatus: _activeStatus, 
          storeId: storeId,
          search: _searchQuery.isNotEmpty ? _searchQuery : null,
          brandId: _selectedBrandId,
          categoryId: _selectedCategoryId,
        );

        // Filter variants (client side for now, ideally repo handles it)
        fetchedProducts = fetchedProducts.where((p) => p.isActive).map((p) => p.copyWith(variants: p.variants?.where((v) => v.isActive).toList())).toList().cast<Product>();
      } else {
        // Warehouse View (Legacy/Specific)
        // TODO: Add pagination to InventoryRepo
        final wId = _selectedWarehouse!.id;
        // Fallback for warehouse view: Load all (limited) and paginate locally if needed or just show limited
        // For now, simpler: Just show we don't support full pagination on warehouse view yet or use same logic if repo supports it.
        // Assuming InventoryRepo adapts or we focus on Global view primarily.
        
        // Temporary: Using getLowStock etc logic but mapping to single list
        if (_activeStatus == 'low_stock') {
           final items = await _inventoryRepo.getLowStock(warehouseId: wId, threshold: 10);
           fetchedProducts = _mapInventoryToProducts(items);
        } else if (_activeStatus == 'out_of_stock') {
           final items = await _inventoryRepo.getOutOfStock(warehouseId: wId);
           fetchedProducts = _mapInventoryToProducts(items);
        } else {
           final items = await _inventoryRepo.getSufficientStock(warehouseId: wId, threshold: 10);
           fetchedProducts = _mapInventoryToProducts(items);
        }
        count = fetchedProducts.length; 
        
        fetchedProducts = fetchedProducts.where((p) => p.isActive).map((p) => p.copyWith(variants: p.variants?.where((v) => v.isActive).toList())).toList().cast<Product>();
      }

      setState(() {
        _products = fetchedProducts;
        _totalCount = count;
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
      print('Error loading products: $e');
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
      
      _loadProducts();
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
    
    return Column(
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
                Flexible(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('STOK YÖNETİMİ', 
                               style: theme.textTheme.labelSmall?.copyWith(color: theme.primaryColor, fontWeight: FontWeight.bold, fontSize: 10, letterSpacing: 0.5)),
                          Text('Stok Durumu', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                        ],
                      ),
                      const SizedBox(width: 16),
                      // Warehouse Dropdown
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: theme.cardColor,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: theme.dividerColor),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<Warehouse>(
                            value: _selectedWarehouse,
                            dropdownColor: theme.cardColor,
                            isDense: true,
                            hint: Text('Tüm Depolar', style: theme.textTheme.bodySmall),
                            icon: Icon(LucideIcons.chevronDown, size: 14, color: theme.iconTheme.color),
                            items: [
                              DropdownMenuItem<Warehouse>(
                                value: null,
                                child: Text('Tüm Depolar', style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold)),
                              ),
                              ..._warehouses.map((w) {
                                return DropdownMenuItem(
                                  value: w,
                                  child: Text(w.name, style: theme.textTheme.bodySmall),
                                );
                              }),
                            ],
                            onChanged: (Warehouse? newValue) {
                              setState(() {
                                _selectedWarehouse = newValue;
                              });
                              _loadProducts();
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Search Bar
                Flexible(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 300, minWidth: 150),
                    child: TextField(
                      onChanged: (value) {
                        setState(() => _searchQuery = value);
                      },
                      decoration: InputDecoration(
                        hintText: 'Ürün ara...',
                        hintStyle: theme.textTheme.bodyMedium?.copyWith(color: theme.hintColor),
                        prefixIcon: Icon(LucideIcons.search, size: 18, color: theme.hintColor),
                        suffixIcon: _searchQuery.isNotEmpty
                            ? IconButton(
                                icon: Icon(LucideIcons.x, size: 16, color: theme.hintColor),
                                onPressed: () => setState(() => _searchQuery = ''),
                              )
                            : null,
                        filled: true,
                        fillColor: theme.cardColor,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: theme.dividerColor),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: theme.dividerColor),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: theme.primaryColor),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                IconButton(
                  icon: const Icon(LucideIcons.refreshCw),
                  onPressed: _loadProducts,
                  tooltip: 'Yenile',
                  color: theme.iconTheme.color,
                ),
              ],
            ),
          ),

          // Stats Cards - Fixed height to constrain FuseStatCard's Spacer
          Padding(
            padding: const EdgeInsets.all(24),
            child: SizedBox(
              height: 120,
              child: Row(
                children: [
                  Expanded(
                    child: FuseStatCard(
                      title: 'Stok Yok',
                      value: '-', 
                      subtitle: 'Tükendi',
                      icon: LucideIcons.alertTriangle,
                      color: Colors.red,
                      onTap: () {
                         setState(() {
                           _activeStatus = 'out_of_stock';
                           _currentPage = 1;
                         });
                         _loadProducts();
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: FuseStatCard(
                      title: 'Kritik Stok',
                      value: '-', 
                      subtitle: '< 10 Adet',
                      icon: LucideIcons.alertCircle,
                      color: Colors.orange,
                      onTap: () {
                         setState(() {
                           _activeStatus = 'low_stock';
                           _currentPage = 1;
                         });
                         _loadProducts();
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: FuseStatCard(
                      title: 'Yeterli Stok',
                      value: '-',
                      subtitle: 'Sorunsuz',
                      icon: LucideIcons.packageCheck,
                      color: Colors.green,
                      onTap: () {
                         setState(() {
                           _activeStatus = 'in_stock';
                           _currentPage = 1;
                         });
                         _loadProducts();
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Filter Dropdowns
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                // Brand Filter
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: theme.cardColor,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: theme.dividerColor, width: 0.5),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String?>(
                      value: _selectedBrandId,
                      hint: Row(
                        children: [
                          Icon(LucideIcons.tag, size: 16, color: theme.hintColor),
                          const SizedBox(width: 8),
                          Text('Tüm Markalar', style: theme.textTheme.bodyMedium?.copyWith(color: theme.hintColor)),
                        ],
                      ),
                      icon: Icon(LucideIcons.chevronDown, size: 16, color: theme.iconTheme.color),
                      dropdownColor: theme.cardColor,
                      items: [
                        DropdownMenuItem<String?>(
                          value: null,
                          child: Text('Tüm Markalar', style: theme.textTheme.bodyMedium),
                        ),
                        ..._brands.map((brand) {
                          return DropdownMenuItem<String?>(
                            value: brand.id,
                            child: Text(brand.name, style: theme.textTheme.bodyMedium),
                          );
                        }),
                      ],
                      onChanged: (value) {
                        setState(() => _selectedBrandId = value);
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // Category Filter
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: theme.cardColor,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: theme.dividerColor, width: 0.5),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String?>(
                      value: _selectedCategoryId,
                      hint: Row(
                        children: [
                          Icon(LucideIcons.folderTree, size: 16, color: theme.hintColor),
                          const SizedBox(width: 8),
                          Text('Tüm Kategoriler', style: theme.textTheme.bodyMedium?.copyWith(color: theme.hintColor)),
                        ],
                      ),
                      icon: Icon(LucideIcons.chevronDown, size: 16, color: theme.iconTheme.color),
                      dropdownColor: theme.cardColor,
                      items: [
                        DropdownMenuItem<String?>(
                          value: null,
                          child: Text('Tüm Kategoriler', style: theme.textTheme.bodyMedium),
                        ),
                        ..._categories.map((category) {
                          return DropdownMenuItem<String?>(
                            value: category.id,
                            child: Text(category.name, style: theme.textTheme.bodyMedium),
                          );
                        }),
                      ],
                      onChanged: (value) {
                        setState(() => _selectedCategoryId = value);
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // Sort Dropdown
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: theme.cardColor,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: theme.dividerColor, width: 0.5),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _sortBy,
                      icon: Icon(LucideIcons.chevronDown, size: 16, color: theme.iconTheme.color),
                      dropdownColor: theme.cardColor,
                      items: [
                        DropdownMenuItem(
                          value: 'stock_asc',
                          child: Row(
                            children: [
                              const Icon(LucideIcons.arrowUp, size: 14),
                              const SizedBox(width: 8),
                              Text('Stok: Az → Çok', style: theme.textTheme.bodyMedium),
                            ],
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'stock_desc',
                          child: Row(
                            children: [
                              const Icon(LucideIcons.arrowDown, size: 14),
                              const SizedBox(width: 8),
                              Text('Stok: Çok → Az', style: theme.textTheme.bodyMedium),
                            ],
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'name_asc',
                          child: Row(
                            children: [
                              const Icon(LucideIcons.arrowUp, size: 14),
                              const SizedBox(width: 8),
                              Text('İsim: A → Z', style: theme.textTheme.bodyMedium),
                            ],
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'name_desc',
                          child: Row(
                            children: [
                              const Icon(LucideIcons.arrowDown, size: 14),
                              const SizedBox(width: 8),
                              Text('İsim: Z → A', style: theme.textTheme.bodyMedium),
                            ],
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'price_asc',
                          child: Row(
                            children: [
                              const Icon(LucideIcons.arrowUp, size: 14),
                              const SizedBox(width: 8),
                              Text('Fiyat: Ucuz → Pahalı', style: theme.textTheme.bodyMedium),
                            ],
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'price_desc',
                          child: Row(
                            children: [
                              const Icon(LucideIcons.arrowDown, size: 14),
                              const SizedBox(width: 8),
                              Text('Fiyat: Pahalı → Ucuz', style: theme.textTheme.bodyMedium),
                            ],
                          ),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _sortBy = value);
                        }
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Content
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : Column(
                    children: [
                      // Custom Tab Bar
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 24),
                        decoration: BoxDecoration(
                          border: Border(bottom: BorderSide(color: theme.dividerColor)),
                        ),
                        child: Row(
                          children: [
                            _buildTabItem('Stok Yok', 'out_of_stock', Colors.red),
                            _buildTabItem('Kritik Seviye', 'low_stock', Colors.orange),
                            _buildTabItem('Yeterli Stok', 'in_stock', Colors.green),
                          ],
                        ),
                      ),
                      
                      // Bulk Actions Bar
                      Container(
                        margin: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(
                          color: _selectedProductIds.isNotEmpty 
                              ? theme.primaryColor.withOpacity(0.08) 
                              : theme.cardColor,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _selectedProductIds.isNotEmpty 
                                ? theme.primaryColor.withOpacity(0.3) 
                                : theme.dividerColor,
                          ),
                        ),
                        child: Row(
                          children: [
                            // Select All Checkbox
                            Checkbox(
                              value: _allSelected,
                              tristate: _selectedProductIds.isNotEmpty && !_allSelected,
                              onChanged: (v) {
                                setState(() {
                                  if (_allSelected) {
                                    _selectedProductIds.clear();
                                  } else {
                                    _selectedProductIds = _products.map((p) => p.id).toSet();
                                  }
                                });
                              },
                            ),
                            Text(
                              _selectedProductIds.isEmpty 
                                  ? 'Tümünü Seç' 
                                  : '${_selectedProductIds.length} ürün seçili',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: _selectedProductIds.isNotEmpty ? FontWeight.bold : null,
                              ),
                            ),
                            const Spacer(),
                            // Bulk Price Update Button
                            ElevatedButton.icon(
                              onPressed: () {
                                final selectedProducts = _products
                                    .where((p) => _selectedProductIds.contains(p.id))
                                    .toList();
                                    
                                BulkPriceUpdateDialog.show(
                                  context,
                                  products: selectedProducts,
                                  filteredCount: _totalCount,
                                  allStoreCount: _totalCount, // Could be separate total if needed
                                  loadFilteredProducts: () async {
                                    // Load all filtered products (not just current page)
                                    final storeId = Provider.of<UserProvider>(context, listen: false).currentStoreId;
                                    return await _productRepo.getProducts(
                                      page: 1,
                                      limit: 1000,
                                      stockStatus: _activeStatus,
                                      storeId: storeId,
                                      search: _searchQuery.isNotEmpty ? _searchQuery : null,
                                      brandId: _selectedBrandId,
                                      categoryId: _selectedCategoryId,
                                    );
                                  },
                                  loadAllProducts: () async {
                                    final storeId = Provider.of<UserProvider>(context, listen: false).currentStoreId;
                                    return await _productRepo.getProducts(
                                      page: 1,
                                      limit: 5000,
                                      storeId: storeId,
                                    );
                                  },
                                  onUpdate: (products, newPrice) async {
                                    for (final product in products) {
                                      await _productRepo.update(product.id, {'price': newPrice});
                                    }
                                    _loadProducts();
                                    setState(() => _selectedProductIds.clear());
                                  },
                                );
                              },
                              icon: const Icon(LucideIcons.tag, size: 16),
                              label: Text(_selectedProductIds.isEmpty 
                                  ? 'Toplu Fiyat Güncelle' 
                                  : 'Toplu Fiyat (${_selectedProductIds.length})'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: theme.primaryColor,
                                foregroundColor: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              onPressed: () => setState(() => _selectedProductIds.clear()),
                              icon: const Icon(LucideIcons.x, size: 18),
                              tooltip: 'Seçimi Temizle',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Expanded(
                        child: InventoryTableView(
                          products: _products,
                          categoryMap: {for (var c in _categories) c.id: c.name},
                          brandMap: {for (var b in _brands) b.id: b.name},
                          onEdit: (product) => _openProductDetail(product),
                          onUpdateStock: (product, qty) => _updateStock(product.id, qty),
                          onUpdateVariantStock: (variant, qty) => _updateVariantStock(variant.productId, variant.id, qty),
                          isLoading: _isLoading,
                          selectedIds: _selectedProductIds,
                          onSelectionChanged: (productId, isSelected) {
                            setState(() {
                              if (isSelected) {
                                _selectedProductIds.add(productId);
                              } else {
                                _selectedProductIds.remove(productId);
                              }
                            });
                          },
                        ),
                      ),
                      
                      // Pagination Footer
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        decoration: BoxDecoration(
                          color: theme.cardColor,
                          border: Border(top: BorderSide(color: theme.dividerColor)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // Page Size Selector
                            Row(
                              children: [
                                Text('Göster: ', style: theme.textTheme.bodySmall),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8),
                                  decoration: BoxDecoration(
                                    border: Border.all(color: theme.dividerColor),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: DropdownButtonHideUnderline(
                                    child: DropdownButton<int>(
                                      value: _pageSize,
                                      isDense: true,
                                      items: [25, 50, 100].map((size) => DropdownMenuItem(
                                        value: size,
                                        child: Text('$size', style: theme.textTheme.bodySmall),
                                      )).toList(),
                                      onChanged: (value) {
                                        setState(() {
                                          _pageSize = value!;
                                          _currentPage = 1;
                                        });
                                        _loadProducts();
                                      },
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Text(
                                  'Toplam: $_totalCount ürün',
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                Text(
                                  'Sayfa $_currentPage / ${(_totalCount / _pageSize).ceil()}',
                                  style: theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(width: 16),
                                IconButton(
                                  icon: const Icon(LucideIcons.chevronLeft),
                                  onPressed: _currentPage > 1 
                                      ? () {
                                          setState(() => _currentPage--);
                                          _loadProducts();
                                        } 
                                      : null,
                                ),
                                IconButton(
                                  icon: const Icon(LucideIcons.chevronRight),
                                  onPressed: (_products.length >= _pageSize) 
                                      ? () {
                                          setState(() => _currentPage++);
                                          _loadProducts();
                                        } 
                                      : null, 
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
          ),
        ],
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
      for (var product in _products) {
        if (product.variants != null) {
          for (var variant in product.variants!) {
            if (variant.id == variantId) {
              variant.stockQuantity = newStock;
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
      _loadProducts(); // Revert on error
      if (mounted) _showError('Hata: ${e.toString()}');
    }
  }

  void _openProductDetail(Product product) {
    // Navigate to product detail (Using existing route or dialog)
    Navigator.pushNamed(context, '/products/edit', arguments: product);
  }


  Widget _buildModernStatCard(String title, String value, IconData icon, Color color, String subtext) {
    return ModernCard(
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.slate100, // Neutral gray instead of colored opacity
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

  Widget _buildTabItem(String title, String status, Color color) {
    final bool isActive = _activeStatus == status;
    return InkWell(
      onTap: () {
        if (_activeStatus != status) {
          setState(() {
            _activeStatus = status;
            _currentPage = 1;
            _products = []; // Clear list to show loading
          });
          _loadProducts();
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isActive ? color : Colors.transparent,
              width: 3,
            ),
          ),
        ),
        child: Text(
          title, 
          style: TextStyle(
            color: isActive ? color : Colors.grey,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  // Helper to find original stock for request
  // Helper to find original stock for request
  int _getOriginalStock(String productId) {
    for (var p in _products) {
      if (p.id == productId) return p.stockQuantity;
    }
    return 0;
  }

  int _getOriginalVariantStock(String productId, String variantId) {
    for (var p in _products) {
      if (p.id == productId && p.variants != null) {
        for (var v in p.variants!) {
          if (v.id == variantId) return v.stockQuantity;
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
