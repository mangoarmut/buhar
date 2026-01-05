import 'dart:async';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import '../theme/theme_provider.dart';
import '../models/models.dart';
import '../repositories/repositories.dart';
import 'product_detail_screen.dart'; // Original drawer-based editor
import '../widgets/widgets.dart';
import '../widgets/bulk_price_update_dialog.dart';
import '../widgets/bulk_category_update_dialog.dart';
import '../widgets/bulk_stock_status_dialog.dart';
import '../widgets/bulk_duplicate_dialog.dart';
import '../widgets/universal_import_dialog.dart';

import '../services/excel_service.dart';
import '../widgets/bulk_add_variants_dialog.dart';
import '../services/services.dart';
import '../services/image_upload_service.dart';
import '../widgets/data_grid.dart';
import '../widgets/modern_card.dart';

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
  bool _isLoading = false; // Fixed deadlock: Must start false so _loadProducts can run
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

  // View Mode
  bool _isGalleryView = false; // V2: Default to List

  // SPA State
  Product? _selectedProduct;
  bool _isCreating = false;
  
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
    // Show dialog
    await showDialog(
      context: context,
      builder: (dialogContext) => BulkPriceUpdateDialog(
        selectedCount: _selectedIds.length,
        onUpdate: (type, value, rounding) async {
           await _productRepo.bulkUpdatePrice(
             ids: _selectedIds.toList(),
             type: type, // 'percent' or 'fixed'
             value: value,
             rounding: rounding,
            );
           _loadProducts();
           setState(() => _selectedIds.clear());
           if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Fiyatlar güncellendi 💸'), backgroundColor: Colors.green));
        },
      ),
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
             _loadProducts(); // Reload to show new items (they are passive by default)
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
      // Show Progress Dialog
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
            await _performBulkForceDeleteLogic();
         } else {
            await _productRepo.bulkDelete(_selectedIds.toList(), onProgress: (p) {
               // Future improvement: Update progress bar value
            });
            if (mounted) {
               Navigator.of(context).pop(); // Close Progress Dialog
               ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ürünler çöp kutusuna taşındı 🗑️'), backgroundColor: Colors.orange));
            }
         }
         
         if (mounted) {
            setState(() => _selectedIds.clear());
            _loadProducts();
         }
       } catch (e) {
         if (mounted) {
            Navigator.of(context).pop(); // Close Progress Dialog on error
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hata: $e'), backgroundColor: Colors.red));
         }
       }
    }
  }

  Future<void> _performBulkForceDeleteLogic() async {
      await _productRepo.bulkForceDelete(_selectedIds.toList(), onProgress: (p) {
        // Update progress if using ValueNotifier
      });
      if (mounted) {
          Navigator.of(context).pop(); // Close Dialog
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ürünler KALICI olarak silindi 💥'), backgroundColor: Colors.red));
      }
  }

  Future<void> _performBulkRestore() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${_selectedIds.length} Ürünü Geri Al'),
        content: const Text('Bu ürünler tekrar aktif listeye eklenecek. İsim çakışması varsa otomatik yeniden adlandırılacak.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('İptal')),
          ElevatedButton(
             onPressed: () => Navigator.pop(context, true), 
             child: const Text('Geri Al'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const AlertDialog(
           title: Text('Geri Yükleniyor...'),
           content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                 LinearProgressIndicator(),
                 SizedBox(height: 16),
                 Text('Lütfen bekleyin...'),
              ],
           ),
        ),
      );

       try {
         await _productRepo.bulkRestore(_selectedIds.toList(), onProgress: (p) {});
         
         if (mounted) {
            Navigator.of(context).pop(); // Close Dialog
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${_selectedIds.length} ürün geri alındı ♻️'), backgroundColor: Colors.green));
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

  Future<void> _selectAllFiltered() async {
    setState(() => _isLoading = true);
    try {
      final ids = await _productRepo.getAllIds(
        search: _searchQuery.isNotEmpty ? _searchQuery : null,
        stockStatus: _selectedStockStatus,
        categoryId: _filterCategoryId,
        brandId: _filterBrandId,
        storeId: Provider.of<UserProvider>(context, listen: false).currentStoreId,
      );
      setState(() {
        _selectedIds.clear();
        _selectedIds.addAll(ids);
        _isLoading = false;
      });
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${ids.length} ürün seçildi')));
    } catch (e) {
      setState(() => _isLoading = false);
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
          // Trash mode doesn't support pagination yet in this implementation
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
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Hata: $e')),
        );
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
    final isDesktop = MediaQuery.of(context).size.width >= 1000;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. Header & Stats
          Padding(
            padding: EdgeInsets.all(isDesktop ? 24.0 : 12.0),
            child: Column(
              children: [
                isDesktop
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                             Text('ÜRÜN YÖNETİMİ',
                                style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.primary, letterSpacing: 0.5)),
                            const Text('Ürünler', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                          ],
                        ),
                        Row(
                          children: [
                            ..._buildHeaderActions(),
                            
                            // Extra Action Buttons (Import/Export/AI)
                            const SizedBox(width: 8),
                            PopupMenuButton<String>(
                              tooltip: 'İşlemler',
                              icon: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: Colors.grey.shade300),
                                ),
                                child: const Icon(LucideIcons.moreHorizontal, size: 20, color: AppColors.slate600),
                              ),
                              onSelected: (value) async {
                                if (value == 'template') await _handleDownloadTemplate();
                                if (value == 'import') await _handleImport();
                                if (value == 'regenerate_sku') await _handleRegenerateSkus();
                                if (value == 'migrate_images') await _handleMigrateImages();
                                if (value == 'import_json') await _handleImportJson();
                              },
                              itemBuilder: (context) => [
                                const PopupMenuItem(
                                  value: 'template',
                                  child: Row(children: [Icon(LucideIcons.download, size: 16, color: Colors.blue), SizedBox(width: 8), Text('Şablon İndir')]),
                                ),
                                const PopupMenuItem(
                                  value: 'import',
                                  child: Row(children: [Icon(LucideIcons.upload, size: 16, color: Colors.orange), SizedBox(width: 8), Text('Excel İle Yükle')]),
                                ),
                                const PopupMenuDivider(),
                                const PopupMenuItem(
                                  value: 'regenerate_sku',
                                  child: Row(children: [Icon(LucideIcons.hash, size: 16, color: Colors.purple), SizedBox(width: 8), Text('Tüm SKU\'ları Yenile')]),
                                ),
                                const PopupMenuItem(
                                  value: 'migrate_images',
                                  child: Row(children: [Icon(LucideIcons.cloud, size: 16, color: Colors.teal), SizedBox(width: 8), Text('Görselleri R2\'ye Taşı')]),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    )
                  : Column( // Mobile Header
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('ÜRÜN YÖNETİMİ',
                            style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.primary, letterSpacing: 0.5)),
                        const Text('Ürünler', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: () => setState(() => _isCreating = true),
                            icon: const Icon(LucideIcons.plus, size: 16),
                            label: const Text('Yeni Ürün', style: TextStyle(fontSize: 12)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary, 
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                            ),
                          ),
                        ),
                      ],
                    ),
              ],
            ),
          ),

          // 2. Bulk Action Bar
          if (_selectedIds.isNotEmpty)
             Container(
              margin: const EdgeInsets.symmetric(horizontal: 24),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.primary.withOpacity(0.2)),
              ),
                child: Row(
                    children: [
                      Text('${_selectedIds.length} ürün seçildi', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
                      const Spacer(),
                      // Simplified actions for cleaner UI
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
                        icon: const Icon(LucideIcons.tag, color: Colors.purple), // Category
                        tooltip: 'Kategori Değiştir',
                        onPressed: _performBulkCategoryUpdate,
                       ),
                       IconButton(
                        icon: const Icon(LucideIcons.dollarSign, color: Colors.green), // Price
                        tooltip: 'Fiyat Güncelle',
                        onPressed: _performBulkPriceUpdate,
                       ),
                       IconButton(
                        icon: const Icon(LucideIcons.copy, color: Colors.blueGrey), // Duplicate
                        tooltip: 'Çoğalt',
                        onPressed: _performBulkDuplicate,
                       ),
                         IconButton(
                        icon: const Icon(LucideIcons.boxSelect, color: Colors.blue),
                        tooltip: 'Stok Durumu',
                        onPressed: _performBulkStockStatusUpdate,
                       ),
                       IconButton(
                        icon: const Icon(LucideIcons.x, color: AppColors.slate500),
                        tooltip: 'İptal',
                        onPressed: () => setState(() => _selectedIds.clear()),
                       ),
                    ],
                  ),
            ),
            
           if (_selectedIds.isNotEmpty) const SizedBox(height: 16),

          // 3. Filters
          if (_selectedIds.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: isDesktop
                ? Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: TextField(
                          controller: _searchController,
                          decoration: InputDecoration(
                            hintText: 'Ürün ara (İsim, SKU)...',
                            prefixIcon: const Icon(LucideIcons.search, size: 20, color: AppColors.slate400),
                            filled: true,
                            fillColor: Colors.white,
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.slate200)),
                            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.slate200)),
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
                      Expanded(flex: 1, child: SizedBox(height: 48, child: _buildCategoryDropdown())),
                      const SizedBox(width: 12),
                      Expanded(flex: 1, child: SizedBox(height: 48, child: _buildBrandDropdown())),
                      const SizedBox(width: 12),
                      Expanded(flex: 1, child: SizedBox(height: 48, child: _buildStockDropdown())),
                      const SizedBox(width: 12),
                       // Trash Toggle
                      SizedBox(
                        height: 48,
                        child: IconButton.filledTonal(
                          onPressed: () {
                            setState(() {
                              _isTrashMode = !_isTrashMode;
                              _products.clear();
                              _selectedIds.clear();
                            });
                            _loadProducts();
                          },
                          icon: Icon(_isTrashMode ? LucideIcons.rotateCcw : LucideIcons.trash2, color: _isTrashMode ? Colors.green : Colors.red),
                          tooltip: _isTrashMode ? 'Listeye Dön' : 'Çöp Kutusu',
                        ),
                      ),
                    ],
                  )
                : TextField( // Mobile Search
                     controller: _searchController,
                     decoration: const InputDecoration(
                       hintText: 'Ara...', 
                       prefixIcon: Icon(LucideIcons.search),
                       filled: true,
                       fillColor: Colors.white,
                     ),
                     onChanged: (val) {
                        if (_debounce?.isActive ?? false) _debounce!.cancel();
                        _debounce = Timer(const Duration(milliseconds: 500), () {
                          setState(() => _searchQuery = val);
                          _loadProducts();
                        });
                     },
                  ),
          ),

          const SizedBox(height: 16),

          // 4. Content List
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _products.isEmpty
                    ? Center(child: Text(_isTrashMode ? 'Çöp kutusu boş' : 'Ürün bulunamadı'))
                    : _buildProductList(),
          ),
          
          // 5. Pagination / Load More
           if (_hasMore)
             Padding(
               padding: const EdgeInsets.all(16),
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

  // STANDARD LIST IMPLEMENTATION
  Widget _buildProductList() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      itemCount: _products.length,
      itemBuilder: (context, index) {
        final product = _products[index];
        final isSelected = _selectedIds.contains(product.id);
        
        return AdminListTile(
          isSelected: isSelected,
          onSelect: (val) => _toggleSelection(product.id),
          onTap: () => _openProductDetail(product),
          
          leading: Container(
             width: 48, 
             height: 48,
             decoration: BoxDecoration(
               borderRadius: BorderRadius.circular(8),
               color: Colors.grey.shade100,
             ),
             clipBehavior: Clip.antiAlias,
             child: (product.galleryUrls != null && product.galleryUrls!.isNotEmpty) 
                ? Image.network(product.galleryUrls!.first, fit: BoxFit.cover,
                    errorBuilder: (c, o, s) => const Icon(LucideIcons.image, size: 20, color: Colors.grey))
                : (product.imageUrl != null && product.imageUrl!.isNotEmpty)
                    ? Image.network(product.imageUrl!, fit: BoxFit.cover, 
                       errorBuilder: (c, o, s) => const Icon(LucideIcons.image, size: 20, color: Colors.grey))
                    : const Icon(LucideIcons.image, size: 20, color: Colors.grey),
          ),
          
          title: Text(product.name, maxLines: 1, overflow: TextOverflow.ellipsis),
          subtitle: Text('SKU: ${product.sku ?? '-'}',
            style: const TextStyle(fontSize: 12, color: AppColors.slate500)
          ),
          
          statusBadge: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: (product.stockQuantity > 0) ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: (product.stockQuantity > 0) ? Colors.green.withOpacity(0.2) : Colors.red.withOpacity(0.2)),
            ),
            child: Text(
              product.stockQuantity > 0 ? '${product.stockQuantity} Stok' : '0 Stok',
              style: TextStyle(
                fontSize: 11, fontWeight: FontWeight.bold,
                color: (product.stockQuantity > 0) ? Colors.green.shade700 : Colors.red.shade700
              ),
            ),
          ),
          
          trailing: Text(
            '₺${product.price.toStringAsFixed(2)}',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
        );
      },
    );
  }

  List<Widget> _buildHeaderActions() {
    return [
      // View Toggle
      Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.slate200),
        ),
        child: Row(
          children: [
            IconButton(
              onPressed: () => setState(() => _isGalleryView = false),
              icon: const Icon(LucideIcons.list),
              color: !_isGalleryView ? AppColors.primary : AppColors.slate400,
              tooltip: 'Liste Görünümü',
            ),
            Container(width: 1, height: 24, color: AppColors.slate200),
            IconButton(
              onPressed: () => setState(() => _isGalleryView = true),
              icon: const Icon(LucideIcons.layoutGrid),
              color: _isGalleryView ? AppColors.primary : AppColors.slate400,
              tooltip: 'Galeri Görünümü',
            ),
          ],
        ),
      ),
      const SizedBox(width: 12),
      

      IconButton(
        icon: const Icon(LucideIcons.refreshCw),
        onPressed: () => _loadProducts(),
      ),
      const SizedBox(width: 12),
      
      ElevatedButton.icon(
        onPressed: () => _openProductDetail(),
        icon: const Icon(LucideIcons.plus, size: 18),
        label: const Text('Yeni Ürün'),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          elevation: 0,
        ),
      ),
    ];
  }

  Widget _buildStockDropdown() {
    return DropdownButtonFormField<String>(
      isExpanded: true,
      value: _selectedStockStatus,
      decoration: const InputDecoration(
        hintText: 'Stok Durumu',
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      items: const [
        DropdownMenuItem(value: null, child: Text('Tümü')),
        DropdownMenuItem(value: 'in_stock', child: Text('Stokta')),
        DropdownMenuItem(value: 'low_stock', child: Text('Az Stok')),
        DropdownMenuItem(value: 'out_of_stock', child: Text('Stok Yok')),
      ],
      onChanged: (value) {
        setState(() => _selectedStockStatus = value);
        _loadProducts();
      },
    );
  }

  Widget _buildPageSizeDropdown() {
    return DropdownButtonFormField<int>(
      isExpanded: true,
      value: _pageSize,
      decoration: const InputDecoration(
        labelText: 'Adet',
        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      ),
      items: const [
        DropdownMenuItem(value: 10, child: Text('10')),
        DropdownMenuItem(value: 20, child: Text('20')),
        DropdownMenuItem(value: 50, child: Text('50')),
        DropdownMenuItem(value: 100, child: Text('100')),
      ],
      onChanged: (value) {
        if (value != null) {
          setState(() => _pageSize = value);
          _loadProducts();
        }
      },
    );
  }

  Widget _buildCategoryDropdown() {
    return DropdownButtonFormField<String>(
      isExpanded: true,
      value: _filterCategoryId,
      decoration: const InputDecoration(
        hintText: 'Kategori',
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      items: [
        const DropdownMenuItem(value: null, child: Text('Tüm Kategoriler')),
        ..._categories.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))),
      ],
      onChanged: (value) {
        setState(() => _filterCategoryId = value);
        _loadProducts();
      },
    );
  }

  Widget _buildBrandDropdown() {
    return DropdownButtonFormField<String>(
      isExpanded: true,
      value: _filterBrandId,
      decoration: const InputDecoration(
        hintText: 'Marka',
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      items: [
        const DropdownMenuItem(value: null, child: Text('Tüm Markalar')),
        ..._brands.map((b) => DropdownMenuItem(value: b.id, child: Text(b.name))),
      ],
      onChanged: (value) {
        setState(() => _filterBrandId = value);
        _loadProducts();
      },
    );
  }

  // Unused method removed

  Color _getStockColor(Product product) {
    if (product.isOutOfStock) return Colors.red;
    if (product.isLowStock) return Colors.orange;
    return Colors.green;
  }

  String _formatCurrency(double value) {
    return '₺${value.toStringAsFixed(2)}';
  }

  Future<void> _handleDownloadTemplate() async {
    // Show dialog to choose format
    await showDialog(
      context: context, 
      builder: (context) => AlertDialog(
        title: const Text('Şablon Formatı Seçin'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(LucideIcons.fileSpreadsheet, color: Colors.green),
              title: const Text('CSV Şablonu (Önerilen)'),
              subtitle: const Text('WooCommerce/Genel uyumlu'),
              onTap: () {
                Navigator.pop(context);
                try {
                  _excelService.downloadTemplateCsv();
                  if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('CSV Şablonu indirildi 📥'), backgroundColor: Colors.green));
                } catch (e) {
                  if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hata: $e'), backgroundColor: Colors.red));
                }
              },
            ),
            ListTile(
              leading: const Icon(LucideIcons.sheet, color: Colors.green),
              title: const Text('Excel Şablonu'),
              subtitle: const Text('Klasik Excel formatı'),
              onTap: () {
                Navigator.pop(context);
                try {
                  _excelService.downloadTemplate();
                  if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Excel Şablonu indirildi 📥'), backgroundColor: Colors.green));
                } catch (e) {
                  if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hata: $e'), backgroundColor: Colors.red));
                }
              },
            ),
          ],
        ),
      )
    );
  }

  Future<void> _handleImport() async {
    final storeId = Provider.of<UserProvider>(context, listen: false).assignedStoreId;
    if (storeId == null) {
       if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Hata: Mağaza bilgisi bulunamadı'), backgroundColor: Colors.red));
       return;
    }

    // Let user pick file type
    await showDialog(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('İçe Aktarma Yöntemi'),
        children: [
          // 1. Wizard (BEST)
          SimpleDialogOption(
            onPressed: () async {
              Navigator.pop(context);
              final result = await showDialog<bool>(
                context: context,
                barrierDismissible: false,
                builder: (context) => UniversalImportDialog(
                  storeId: storeId, 
                  excelService: _excelService
                ),
              );
              
              if (result == true) {
                 _loadProducts();
                 if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('İçe aktarma tamamlandı 🚀'), backgroundColor: Colors.green));
              }
            },
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
              decoration: BoxDecoration(color: Colors.purple.shade50, borderRadius: BorderRadius.circular(8)),
              child: const Row(children: [
                Icon(LucideIcons.wand2, color: Colors.purple), 
                SizedBox(width: 12), 
                Expanded(child: Text('Evrensel Sihirbaz (WooCommerce, Shopify...)', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.purple)))
              ]),
            ), 
          ),
          const Divider(),
          // 2. CSV (Fast)
          SimpleDialogOption(
            onPressed: () async {
              Navigator.pop(context);
              setState(() => _isLoading = true);
              try {
                final count = await _excelService.importFromCsv(storeId);
                _showImportResult(count);
              } catch (e) {
                _showImportError(e);
              }
            },
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 8), 
              child: Row(children: [Icon(LucideIcons.fileText, color: Colors.blue), SizedBox(width: 12), Text('Hızlı CSV (Formatımızda)')]),
            ), 
          ),
          // 3. Excel (Fast)
          SimpleDialogOption(
            onPressed: () async {
                Navigator.pop(context);
                setState(() => _isLoading = true);
                try {
                  final count = await _excelService.importProducts(storeId: storeId);
                  _showImportResult(count);
                } catch (e) {
                  _showImportError(e);
                }
            },
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Row(children: [Icon(LucideIcons.sheet, color: Colors.green), SizedBox(width: 12), Text('Hızlı Excel (Formatımızda)')]),
            ),
          ),
        ],
      )
    );
  }
  
  void _showImportResult(int count) {
      if (mounted) {
        setState(() => _isLoading = false);
        if (count > 0) {
           ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$count ürün başarıyla yüklendi 🎉'), backgroundColor: Colors.green));
           _loadProducts();
        } else {
           ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Dosya seçilmedi veya veri bulunamadı.'), backgroundColor: Colors.orange));
        }
      }
  }
  
  void _showImportError(Object e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('İçe aktarma hatası: $e'), backgroundColor: Colors.red));
      }
  }

  Future<void> _handleRegenerateSkus() async {
    // Show confirmation dialog
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(LucideIcons.alertTriangle, color: Colors.orange),
            SizedBox(width: 12),
            Text('Tüm SKU\'ları Yenile'),
          ],
        ),
        content: const Text(
          'Bu işlem TÜM ürünlerin ve varyasyonların SKU kodlarını yeniden oluşturacak.\n\n'
          'Format: KATEGORİ-XXXX (örn: TSH-A5B2)\n'
          'Varyasyon: ANA_SKU-RENK-BEDEN (örn: TSH-A5B2-KR-M)\n\n'
          'Bu işlem geri alınamaz. Devam etmek istiyor musunuz?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('İptal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.purple),
            child: const Text('Evet, Yenile', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      final storeId = Provider.of<UserProvider>(context, listen: false).assignedStoreId;
      if (storeId == null) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Hata: Mağaza bilgisi bulunamadı'), backgroundColor: Colors.red));
        return;
      }

      setState(() => _isLoading = true);

      final count = await _productRepo.regenerateAllSkus(storeId);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$count ürünün SKU kodu yenilendi ✨'), backgroundColor: Colors.purple),
        );
        _loadProducts(); // Refresh to show new SKUs
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('SKU yenileme hatası: $e'), backgroundColor: Colors.red));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleImportJson() async {
    try {
      setState(() => _isLoading = true);
      
      final storeId = Provider.of<UserProvider>(context, listen: false).assignedStoreId;
      if (storeId == null) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Hata: Mağaza bilgisi bulunamadı'), backgroundColor: Colors.red));
        return;
      }

      final count = await _excelService.importFromJson(storeId);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$count ürün başarıyla içe aktarıldı! 🎉'),
            backgroundColor: Colors.green,
          ),
        );
        _loadProducts();
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('JSON İçe Aktarma Hatası: $e'), backgroundColor: Colors.red));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _handleMigrateImages() async {
    // Show confirmation dialog
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(LucideIcons.cloud, color: Colors.teal),
            SizedBox(width: 12),
            Text('Görselleri R2\'ye Taşı'),
          ],
        ),
        content: const Text(
          'Bu işlem harici URL\'lerdeki tüm ürün görsellerini Cloudflare R2\'ye yükleyecek.\n\n'
          '• Zaten R2\'de olan görseller atlanır\n'
          '• Her görsel için indirme + yükleme yapılır\n'
          '• İşlem birkaç dakika sürebilir\n\n'
          'Devam etmek istiyor musunuz?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('İptal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.teal),
            child: const Text('Başlat', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      final storeId = Provider.of<UserProvider>(context, listen: false).assignedStoreId;
      if (storeId == null) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Hata: Mağaza bilgisi bulunamadı'), backgroundColor: Colors.red));
        return;
      }

      // Show progress dialog
      String currentProduct = '';
      int current = 0;
      int total = 0;

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => StatefulBuilder(
          builder: (context, setDialogState) {
            // Store callback for updates
            _migrationProgressCallback = (c, t, name) {
              setDialogState(() {
                current = c;
                total = t;
                currentProduct = name;
              });
            };

            return AlertDialog(
              title: const Text('Görseller Taşınıyor...'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text('$current / $total'),
                  const SizedBox(height: 8),
                  Text(currentProduct, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                ],
              ),
            );
          },
        ),
      );

      // Create upload service
      final uploadService = ImageUploadService(apiBaseUrl: '');

      final result = await _excelService.migrateImagesToR2(
        storeId: storeId,
        uploadService: uploadService,
        onProgress: _migrationProgressCallback,
      );

      // Close progress dialog
      if (mounted) Navigator.of(context).pop();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${result['success']} görsel taşındı, ${result['failed']} hata ☁️'),
            backgroundColor: result['failed'] == 0 ? Colors.teal : Colors.orange,
          ),
        );
        _loadProducts();
      }
    } catch (e) {
      if (mounted) Navigator.of(context).pop(); // Close progress dialog
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Görsel taşıma hatası: $e'), backgroundColor: Colors.red));
    }
  }

  void Function(int, int, String)? _migrationProgressCallback;

}

class ProductListItem extends StatefulWidget {
  final Product product;
  final List<Category> categories;
  final List<Brand> brands;
  final VoidCallback onUpdate;
  final VoidCallback onDetailTap;
  final bool isSelected;
  final Function(bool?) onSelect;

  const ProductListItem({
    super.key,
    required this.product,
    required this.categories,
    required this.brands,
    required this.onUpdate,
    required this.onDetailTap,
    required this.isSelected,
    required this.onSelect,
  });

  @override
  State<ProductListItem> createState() => _ProductListItemState();
}

class _ProductListItemState extends State<ProductListItem> {
  bool _isExpanded = false;
  bool _isSaving = false;
  
  late TextEditingController _nameCtrl;
  late TextEditingController _skuCtrl;
  late TextEditingController _priceCtrl;
  late TextEditingController _stockCtrl;
  
  String? _selectedCategoryId;
  String? _selectedBrandId;
  late bool _isActive;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.product.name);
    _skuCtrl = TextEditingController(text: widget.product.sku);
    _priceCtrl = TextEditingController(text: widget.product.price.toString());
    _stockCtrl = TextEditingController(text: widget.product.stockQuantity.toString());
    // Validasyon: Seçili kategori/marka listede var mı? Yoksa null yap (Crash önler)
    _selectedCategoryId = widget.categories.any((c) => c.id == widget.product.categoryId)
        ? widget.product.categoryId
        : null;
        
    _selectedBrandId = widget.brands.any((b) => b.id == widget.product.brandId)
        ? widget.product.brandId
        : null;
    _isActive = widget.product.isActive;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _skuCtrl.dispose();
    _priceCtrl.dispose();
    _stockCtrl.dispose();
    super.dispose();
  }

  Future<void> _updateProduct() async {
    setState(() => _isSaving = true);
    try {
      final repo = ProductRepository();
      await repo.update(widget.product.id, {
        'name': _nameCtrl.text,
        'sku': _skuCtrl.text,
        'price': double.tryParse(_priceCtrl.text) ?? 0,
        'stock_quantity': int.tryParse(_stockCtrl.text) ?? 0,
        'category_id': _selectedCategoryId,
        'brand_id': _selectedBrandId,
        'is_active': _isActive,
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ürün güncellendi'), backgroundColor: Colors.green),
        );
      }
      widget.onUpdate();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Hata: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  String _formatCurrency(double value) {
    return '₺${value.toStringAsFixed(2)}';
  }

  Color _getStockColor(Product product) {
    if (product.isOutOfStock) return Colors.red;
    if (product.isLowStock) return Colors.orange;
    return Colors.green;
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: Theme.of(context).cardTheme.color,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
            color: _isExpanded ? AppColors.primary.withOpacity(0.5) : Theme.of(context).dividerColor,
          width: _isExpanded ? 1.5 : 1
        ),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.all(16),
          childrenPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          onExpansionChanged: (expanded) => setState(() => _isExpanded = expanded),
          
          // HEADER (Collapsed View)
          title: Row(
            children: [
               Checkbox(
                 value: widget.isSelected,
                 onChanged: widget.onSelect,
                 activeColor: AppColors.primary,
               ),
               const SizedBox(width: 8),
              // Image
              // Image
              NetworkImageWrapper(
                imageUrl: widget.product.imageUrl,
                width: 60,
                height: 60,
                borderRadius: 8,
              ),
              const SizedBox(width: 16),
              
              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.product.name,
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'SKU: ${widget.product.sku}',
                      style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ],
          ),
          trailing: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _formatCurrency(widget.product.price),
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: _getStockColor(widget.product).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  '${widget.product.stockQuantity} Stok',
                  style: TextStyle(
                    color: _getStockColor(widget.product),
                    fontSize: 11, 
                    fontWeight: FontWeight.bold
                  ),
                ),
              ),
            ],
          ),

          // EXPANDED BODY (Form)
          children: [
            const Divider(),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: _buildTextField(controller: _nameCtrl, label: 'Ürün Adı'),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildTextField(controller: _skuCtrl, label: 'SKU'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildTextField(controller: _priceCtrl, label: 'Fiyat', isNumber: true),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildTextField(controller: _stockCtrl, label: 'Stok', isNumber: true),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _selectedCategoryId,
                    decoration: _inputDecoration('Kategori'),
                    items: widget.categories.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))).toList(),
                    onChanged: (v) => setState(() => _selectedCategoryId = v),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _selectedBrandId,
                    decoration: _inputDecoration('Marka'),
                    items: widget.brands.map((b) => DropdownMenuItem(value: b.id, child: Text(b.name))).toList(),
                    onChanged: (v) => setState(() => _selectedBrandId = v),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              title: const Text('Aktif Ürün'),
              subtitle: const Text('Mağazada görünür'),
              value: _isActive,
              onChanged: (v) => setState(() => _isActive = v),
              contentPadding: EdgeInsets.zero,
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: widget.onDetailTap,
                  icon: const Icon(LucideIcons.externalLink, size: 16),
                  label: const Text('Detaylı Düzenle'),
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  onPressed: _isSaving ? null : _updateProduct,
                  icon: _isSaving 
                      ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Icon(LucideIcons.save, size: 16),
                  label: Text(_isSaving ? 'Kaydediliyor...' : 'Güncelle'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    bool isNumber = false,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      decoration: _inputDecoration(label),
    );
  }



  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
    );
  }


}
