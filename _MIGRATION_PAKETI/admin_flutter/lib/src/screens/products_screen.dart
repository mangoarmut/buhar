import 'dart:async';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import '../theme/theme_provider.dart';
import '../models/models.dart';
import '../repositories/repositories.dart';
import 'product_detail_screen.dart';
import '../widgets/widgets.dart';
import '../widgets/product_table_view.dart'; // New Import
import '../widgets/bulk_price_update_dialog.dart';
import '../widgets/bulk_category_update_dialog.dart';
import '../widgets/bulk_stock_status_dialog.dart';
import '../widgets/bulk_duplicate_dialog.dart';
import '../services/excel_service.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  final _productRepo = ProductRepository();
  final _categoryRepo = CategoryRepository();
  final _brandRepo = BrandRepository();
  final _excelService = ExcelService();
  
  List<Product> _products = [];
  List<Category> _categories = [];
  List<Brand> _brands = [];
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _hasMore = true;
  int _currentPage = 1;
  int _pageSize = 10;
  String? _selectedStockStatus;
  String _searchQuery = '';
  Timer? _debounce;
  final _searchController = TextEditingController();
  
  // Filter State
  String? _filterCategoryId;
  String? _filterBrandId;

  // Bulk Selection State
  final Set<String> _selectedIds = {};
  
  // Trash Mode State
  bool _isTrashMode = false;

  @override
  void initState() {
    super.initState();
    _loadProducts();
    _loadMetadata();
  }

  void _toggleSelection(String id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
      } else {
        _selectedIds.add(id);
      }
    });
  }

  void _selectAll() {
    setState(() {
      if (_selectedIds.length == _products.length) {
        _selectedIds.clear();
      } else {
        _selectedIds.addAll(_products.map((p) => p.id));
      }
    });
  }

  Future<void> _performBulkStatusUpdate() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Toplu Durum Güncelleme'),
        children: [
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, true),
            child: const Padding(padding: EdgeInsets.all(8.0), child: Text('Seçilileri AKTİF Yap', style: TextStyle(color: Colors.green))),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, false),
            child: const Padding(padding: EdgeInsets.all(8.0), child: Text('Seçilileri PASİF Yap', style: TextStyle(color: Colors.red))),
          ),
        ],
      ),
    );

    if (result != null) {
      try {
        await _productRepo.bulkUpdateStatus(_selectedIds.toList(), result);
        if (mounted) {
           ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Durumlar güncellendi'), backgroundColor: Colors.green));
           _loadProducts();
           setState(() => _selectedIds.clear());
        }
      } catch (e) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hata: $e'), backgroundColor: Colors.red));
      }
    }
  }

  Future<void> _performBulkPriceUpdate() async {
    final selectedProducts = _products.where((p) => _selectedIds.contains(p.id)).toList();
    await BulkPriceUpdateDialog.show(
      context,
      products: selectedProducts,
      onUpdate: (products, newPrice) async {
        for (final product in products) {
          await _productRepo.update(product.id, {'price': newPrice});
        }
        _loadProducts();
        setState(() => _selectedIds.clear());
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Fiyatlar güncellendi 💸'), backgroundColor: Colors.green),
          );
        }
      },
    );
  }

  Future<void> _performBulkCategoryUpdate() async {
    await showDialog(
      context: context,
      builder: (dialogContext) => BulkCategoryUpdateDialog(
        selectedCount: _selectedIds.length,
        categories: _categories,
        onUpdate: (categoryId) async {
          await _productRepo.bulkUpdateCategory(_selectedIds.toList(), categoryId);
          _loadProducts();
          setState(() => _selectedIds.clear());
          if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Kategoriler güncellendi 📂'), backgroundColor: Colors.green));
        },
      ),
    );
  }

  Future<void> _performBulkStockStatusUpdate() async {
    await showDialog(
      context: context,
      builder: (dialogContext) => BulkStockStatusDialog(
        selectedCount: _selectedIds.length,
        onUpdate: (status) async {
          await _productRepo.bulkUpdateStockStatus(_selectedIds.toList(), status);
          _loadProducts();
          setState(() => _selectedIds.clear());
          if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Stok durumları güncellendi 📦'), backgroundColor: Colors.green));
        },
      ),
    );
  }

  Future<void> _performBulkDuplicate() async {
    await showDialog(
      context: context,
      builder: (dialogContext) => BulkDuplicateDialog(
        selectedCount: _selectedIds.length,
        categories: _categories,
        onDuplicate: (targetCategoryId, targetBrandId, skuSuffix, includeVariants) async {
          Navigator.pop(dialogContext); // Close dialog first
          setState(() => _isLoading = true);
          
          try {
            final count = await _productRepo.bulkDuplicate(
              ids: _selectedIds.toList(),
              targetCategoryId: targetCategoryId,
              skuSuffix: skuSuffix,
              includeVariants: includeVariants,
            );
            
            if (mounted) {
               ScaffoldMessenger.of(context).showSnackBar(
                 SnackBar(content: Text('$count ürün başarıyla çoğaltıldı ✨'), backgroundColor: Colors.green),
               );
            }
          } catch (e) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Hata: $e'), backgroundColor: Colors.red),
              );
            }
          } finally {
             _loadProducts(); 
             setState(() { 
               _selectedIds.clear();
               _isLoading = false;
             });
          }
        },
      ),
    );
  }

  Future<void> _performBulkDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${_selectedIds.length} Ürünü Sil'),
        content: const Text('Seçili ürünleri silmek istediğinize emin misiniz? Bu işlem geri alınamaz.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('İptal')),
          TextButton(
             onPressed: () => Navigator.pop(context, true), 
             style: TextButton.styleFrom(foregroundColor: Colors.red),
             child: const Text('SİL'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const AlertDialog(
           title: Text('İşlem Yapılıyor...'),
           content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                 LinearProgressIndicator(),
                 SizedBox(height: 16),
                 Text('Lütfen bekleyin, ürünler siliniyor...'),
              ],
           ),
        ),
      );

      try {
         if (_isTrashMode) {
            await _productRepo.bulkForceDelete(_selectedIds.toList(), onProgress: (p) {});
            if (mounted) {
                Navigator.of(context).pop(); 
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ürünler KALICI olarak silindi 💥'), backgroundColor: Colors.red));
            }
         } else {
            await _productRepo.bulkDelete(_selectedIds.toList(), onProgress: (p) {});
            if (mounted) {
               Navigator.of(context).pop(); 
               ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ürünler çöp kutusuna taşındı 🗑️'), backgroundColor: Colors.orange));
            }
         }
         
         if (mounted) {
            setState(() => _selectedIds.clear());
            _loadProducts();
         }
       } catch (e) {
         if (mounted) {
            Navigator.of(context).pop(); 
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hata: $e'), backgroundColor: Colors.red));
         }
       }
    }
  }

  Future<void> _loadMetadata() async {
    try {
      final categories = await _categoryRepo.getCategories();
      final brands = await _brandRepo.getBrands();
      if (mounted) {
        setState(() {
          _categories = categories;
          _brands = brands;
        });
      }
    } catch (e) {
      print('Err loading metadata: $e');
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadProducts({bool loadMore = false}) async {
    if (loadMore && !_hasMore) return;
    if (_isLoading || (_isLoadingMore && loadMore)) return;

    try {
      if (loadMore) {
        setState(() => _isLoadingMore = true);
      } else {
        setState(() {
          _isLoading = true;
          _currentPage = 1;
          _hasMore = true;
          if (_isTrashMode) _hasMore = false; 
        });
      }
      
      final storeId = Provider.of<UserProvider>(context, listen: false).currentStoreId;
      List<Product> fetchedProducts;
      
      if (_isTrashMode) {
        fetchedProducts = await _productRepo.getDeletedProducts(storeId: storeId);
      } else {
        fetchedProducts = await _productRepo.getProducts(
          page: loadMore ? _currentPage + 1 : 1,
          limit: _pageSize,
          search: _searchQuery.isNotEmpty ? _searchQuery : null,
          stockStatus: _selectedStockStatus,
          categoryId: _filterCategoryId,
          brandId: _filterBrandId,
          storeId: storeId,
          orderBy: 'created_at',
          ascending: false,
        );
      }
      
      if (mounted) {
        setState(() {
          if (loadMore) {
            _products.addAll(fetchedProducts);
            if (fetchedProducts.isNotEmpty) _currentPage++;
          } else {
            _products = fetchedProducts;
          }
          
          if (!_isTrashMode) {
             _hasMore = fetchedProducts.length >= _pageSize;
          }
          
          _isLoading = false;
          _isLoadingMore = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _isLoadingMore = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hata: $e')));
      }
    }
  }

  Future<void> _openProductDetail([Product? product]) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProductDetailScreen(
          product: product,
          onBack: () => Navigator.pop(context),
        ),
      ),
    );
    _loadProducts(); // Refresh list on return
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. Header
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
                    Text('ÜRÜN YÖNETİMİ', 
                         style: theme.textTheme.labelSmall?.copyWith(color: theme.primaryColor, fontWeight: FontWeight.bold)),
                    Text('Ürünler', style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                  ],
                ),
                Row(
                  children: [
                    // New Product
                    ElevatedButton.icon(
                      onPressed: () => _openProductDetail(),
                      icon: const Icon(LucideIcons.plus, size: 18),
                      label: const Text('Yeni Ürün'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: theme.primaryColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        textStyle: theme.textTheme.labelLarge,
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Trash Toggle
                    IconButton(
                      onPressed: () {
                        setState(() {
                          _isTrashMode = !_isTrashMode;
                          _products.clear();
                          _selectedIds.clear();
                        });
                        _loadProducts();
                      },
                       icon: Icon(_isTrashMode ? LucideIcons.rotateCcw : LucideIcons.trash2, 
                         color: _isTrashMode ? Colors.green : theme.hintColor),
                       tooltip: _isTrashMode ? 'Listeye Dön' : 'Çöp Kutusu',
                    ),
                  ],
                ),
              ],
            ),
          ),

          // 2. Filters & Search
          if (_selectedIds.isEmpty)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Column(
              children: [
                Row(
                  children: [
                    // Search
                    Expanded(
                      flex: 2,
                      child: TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          hintText: 'Ürün ara (İsim, SKU)...',
                          prefixIcon: Icon(LucideIcons.search, size: 18, color: theme.hintColor),
                          filled: true,
                          fillColor: theme.cardColor,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: theme.dividerColor)),
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: theme.dividerColor)),
                          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: theme.primaryColor)),
                          contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 12),
                        ),
                        onChanged: (value) {
                          if (_debounce?.isActive ?? false) _debounce!.cancel();
                          _debounce = Timer(const Duration(milliseconds: 500), () {
                            setState(() => _searchQuery = value);
                            _loadProducts();
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Dropdowns (Desktop only usually, but kept simple here)
                    Expanded(flex: 1, child: SizedBox(height: 48, child: _buildCategoryDropdown())),
                    const SizedBox(width: 12),
                    Expanded(flex: 1, child: SizedBox(height: 48, child: _buildBrandDropdown())),
                  ],
                ),
              ],
            ),
          ),

          // 3. Bulk Actions
          if (_selectedIds.isNotEmpty)
             Container(
              margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: theme.primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: theme.primaryColor.withOpacity(0.2)),
              ),
                child: Row(
                    children: [
                      Text('${_selectedIds.length} ürün seçildi', style: theme.textTheme.labelLarge?.copyWith(color: theme.primaryColor)),
                      const Spacer(),
                       IconButton(
                        icon: const Icon(LucideIcons.trash2, color: Colors.red),
                        tooltip: 'Sil',
                        onPressed: _performBulkDelete,
                       ),
                       IconButton(
                        icon: const Icon(LucideIcons.toggleRight, color: Colors.orange), // Status
                        tooltip: 'Durum Değiştir',
                        onPressed: _performBulkStatusUpdate,
                       ),
                       IconButton(
                        icon: Icon(LucideIcons.tag, color: Theme.of(context).primaryColor), // Category
                        tooltip: 'Kategori Değiştir',
                        onPressed: _performBulkCategoryUpdate,
                       ),
                       IconButton(
                        icon: const Icon(LucideIcons.dollarSign, color: Colors.green), // Price
                        tooltip: 'Fiyat Güncelle',
                        onPressed: _performBulkPriceUpdate,
                       ),
                       IconButton(
                        icon: const Icon(LucideIcons.boxSelect, color: Colors.blue),
                        tooltip: 'Stok Durumu',
                        onPressed: _performBulkStockStatusUpdate,
                       ),
                       IconButton(
                        icon: Icon(LucideIcons.x, color: theme.hintColor),
                        tooltip: 'İptal',
                        onPressed: () => setState(() => _selectedIds.clear()),
                       ),
                    ],
                  ),
            ),
            
          const SizedBox(height: 8),

          // 4. Content
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _products.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(LucideIcons.packageOpen, size: 64, color: theme.hintColor.withOpacity(0.3)),
                            const SizedBox(height: 16),
                            Text(_isTrashMode ? 'Çöp kutusu boş' : 'Ürün bulunamadı', 
                                style: theme.textTheme.bodyLarge?.copyWith(color: theme.hintColor)),
                          ],
                        ),
                      )
                    : ProductTableView(
                        products: _products,
                        categoryMap: {for (var c in _categories) c.id: c.name},
                        selectedIds: _selectedIds,
                        onToggleSelection: _toggleSelection,
                        onSelectAll: _selectAll,
                        onSelectProduct: _openProductDetail,
                      ),
          ),
          
          // 5. Pagination
           if (_hasMore && !_isTrashMode)
             Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  border: Border(top: BorderSide(color: theme.dividerColor)),
                ),
               child: Center(
                 child: OutlinedButton(
                   onPressed: () => _loadProducts(loadMore: true),
                   child: _isLoadingMore 
                     ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) 
                     : const Text('Daha Fazla Yükle'),
                 ),
               ),
             ),
        ],
      ),
    );
  }

  Widget _buildCategoryDropdown() {
    return DropdownButtonFormField<String>(
      value: _filterCategoryId,
      decoration: InputDecoration(
        labelText: 'Kategori',
        contentPadding: const EdgeInsets.symmetric(horizontal: 12),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      ),
      items: [
        const DropdownMenuItem(value: null, child: Text('Tümü')),
        ..._categories.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))),
      ],
      onChanged: (val) {
        setState(() {
          _filterCategoryId = val;
          _currentPage = 1;
        });
        _loadProducts();
      },
    );
  }

  Widget _buildBrandDropdown() {
    return DropdownButtonFormField<String>(
      value: _filterBrandId,
      decoration: InputDecoration(
        labelText: 'Marka',
        contentPadding: const EdgeInsets.symmetric(horizontal: 12),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      ),
      items: [
        const DropdownMenuItem(value: null, child: Text('Tümü')),
        ..._brands.map((b) => DropdownMenuItem(value: b.id, child: Text(b.name))),
      ],
      onChanged: (val) {
        setState(() {
          _filterBrandId = val;
          _currentPage = 1;
        });
        _loadProducts();
      },
    );
  }
}
