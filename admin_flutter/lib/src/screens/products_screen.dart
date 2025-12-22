import 'dart:async';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../theme/theme_provider.dart';
import '../models/models.dart';
import '../repositories/repositories.dart';
import 'product_detail_screen.dart';
import '../widgets/widgets.dart';
import '../widgets/bulk_price_update_dialog.dart';
import '../widgets/bulk_category_update_dialog.dart';
import '../widgets/bulk_stock_status_dialog.dart';
import '../widgets/bulk_duplicate_dialog.dart';

import '../widgets/bulk_add_variants_dialog.dart';
import '../services/services.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  final _productRepo = ProductRepository();
  final _categoryRepo = CategoryRepository();
  final _brandRepo = BrandRepository();
  
  List<Product> _products = [];
  List<Category> _categories = [];
  List<Brand> _brands = [];
  bool _isLoading = true;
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

  // SPA State
  Product? _selectedProduct;
  bool _isCreating = false;
  
  // Bulk Selection State
  final Set<String> _selectedIds = {};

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
      builder: (context) => BulkPriceUpdateDialog(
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
      builder: (context) => BulkCategoryUpdateDialog(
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
      builder: (context) => BulkStockStatusDialog(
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
      builder: (context) => BulkDuplicateDialog(
        selectedCount: _selectedIds.length,
        categories: _categories,
        onDuplicate: (targetCategoryId, targetBrandId, skuSuffix, includeVariants) async {
          Navigator.pop(context); // Close dialog first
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

  Future<void> _selectAllFiltered() async {
    setState(() => _isLoading = true);
    try {
      final ids = await _productRepo.getAllIds(
        search: _searchQuery.isNotEmpty ? _searchQuery : null,
        stockStatus: _selectedStockStatus,
        categoryId: _filterCategoryId,
        brandId: _filterBrandId,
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
  
  final _excelService = ExcelService();
  
  Future<void> _exportProducts() async {
    try {
      List<Product> productsToExport;
      if (_selectedIds.isNotEmpty) {
         productsToExport = _products.where((p) => _selectedIds.contains(p.id)).toList();
      } else {
        setState(() => _isLoading = true);
        productsToExport = await _productRepo.getProducts(limit: 1000); 
        setState(() => _isLoading = false);
      }
      
      await _excelService.exportProducts(productsToExport);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
           SnackBar(content: Text('${productsToExport.length} ürün Excel olarak indirildi'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
           SnackBar(content: Text('Export Hatası: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _importProducts() async {
    try {
      final data = await _excelService.importProducts();
      if (data.isEmpty) return; // Cancelled

      setState(() => _isLoading = true);
      
      await _productRepo.bulkUpsert(data);
      
      await _loadProducts(); // Reload to show changes
      
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
           SnackBar(content: Text('${data.length} ürün başarıyla yüklendi/güncellendi.'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
           SnackBar(content: Text('Import Hatası: $e'), backgroundColor: Colors.red),
        );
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
    if (loadMore) {
      setState(() => _isLoadingMore = true);
    } else {
      setState(() {
        _isLoading = true;
        _currentPage = 1;
        _hasMore = true;
      });
    }
    
    try {
      final products = await _productRepo.getProducts(
        page: loadMore ? _currentPage + 1 : 1,
        limit: _pageSize,
        search: _searchQuery.isNotEmpty ? _searchQuery : null,
        stockStatus: _selectedStockStatus,
        categoryId: _filterCategoryId,
        brandId: _filterBrandId,
      );
      
      setState(() {
        if (loadMore) {
          _products.addAll(products);
          _currentPage++;
        } else {
          _products = products;
        }
        _hasMore = products.length >= _pageSize;
        _isLoading = false;
        _isLoadingMore = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _isLoadingMore = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Hata: ${e.toString()}')),
        );
      }
    }
  }

  void _openProductDetail([Product? product]) {
    setState(() {
      _selectedProduct = product;
      _isCreating = product == null;
    });
  }

  void _closeDetail({bool refresh = false}) {
    setState(() {
      _selectedProduct = null;
      _isCreating = false;
    });
    if (refresh) {
      _loadProducts();
    }
  }

  @override
  Widget build(BuildContext context) {
    // SPA Switching
    if (_isCreating || _selectedProduct != null) {
      return ProductDetailScreen(
        product: _selectedProduct,
        onBack: () => _closeDetail(refresh: true),
      );
    }

    final isDesktop = MediaQuery.of(context).size.width > 800;

    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Bulk Action Bar (Overlay or insert)
          if (_selectedIds.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12), // Reduced padding
              color: AppColors.primary.withValues(alpha: 0.1),
              child: isDesktop 
                  ? Row(
                      children: [
                        Text('${_selectedIds.length} ürün seçildi', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
                        const Spacer(),
                        ElevatedButton.icon(
                          onPressed: _performBulkStatusUpdate,
                          icon: const Icon(LucideIcons.power, size: 16),
                          label: const Text('Durum'),
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.blueGrey, foregroundColor: Colors.white),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton.icon(
                          onPressed: _performBulkPriceUpdate,
                          icon: const Icon(LucideIcons.tag, size: 16),
                          label: const Text('Fiyat'),
                          style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton.icon(
                          onPressed: _performBulkCategoryUpdate,
                          icon: const Icon(LucideIcons.folderInput, size: 16),
                          label: const Text('Kategori'),
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, foregroundColor: Colors.white),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton.icon(
                          onPressed: _performBulkStockStatusUpdate,
                          icon: const Icon(LucideIcons.box, size: 16),
                          label: const Text('Stok'),
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, foregroundColor: Colors.white),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton.icon(
                          onPressed: _performBulkPriceUpdate,
                          icon: const Icon(LucideIcons.tag, size: 16),
                          label: const Text('Fiyat'),
                          style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
                        ),
                        const SizedBox(width: 8),
                        TextButton(onPressed: () => setState(() => _selectedIds.clear()), child: const Text('İptal')),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                             Text('${_selectedIds.length} seçildi', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
                             TextButton(onPressed: () => setState(() => _selectedIds.clear()), child: const Text('İptal')),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: _performBulkStatusUpdate,
                                icon: const Icon(LucideIcons.power, size: 16),
                                label: const Text('Durum'),
                                style: ElevatedButton.styleFrom(backgroundColor: Colors.blueGrey, foregroundColor: Colors.white),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: _performBulkPriceUpdate,
                                icon: const Icon(LucideIcons.tag, size: 16),
                                label: const Text('Fiyat'),
                                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
            ),

          // Header (Hide if bulk active? Or keep)
          if (_selectedIds.isEmpty)
            Padding(
              padding: EdgeInsets.all(isDesktop ? 32 : 16),
              child: isDesktop 
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('ÜRÜN YÖNETİMİ',
                                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primary, letterSpacing: 1.0)),
                            const SizedBox(height: 4),
                            const Text('Ürünler', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, letterSpacing: -0.5)),
                          ],
                        ),
                        Row(
                          children: _buildHeaderActions(),
                        ),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Ürünler', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: -0.5)),
                        const SizedBox(height: 16),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(children: _buildHeaderActions()),
                        ),
                      ],
                    ),
            ),
          
          // Search & Filters
          Padding(
            padding: EdgeInsets.symmetric(horizontal: isDesktop ? 32 : 16),
            child: isDesktop
                ? Row(
                    children: [
                      // Select All Checkbox
                      Row(
                        children: [
                          Checkbox(
                            value: _selectedIds.isNotEmpty && _selectedIds.length >= _products.length,
                            onChanged: (val) => _selectAll(),
                            activeColor: AppColors.primary,
                          ),
                          if (_products.isNotEmpty)
                             TextButton(
                               onPressed: _selectAllFiltered, 
                               child: const Text('Tümünü Seç (DB)', style: TextStyle(fontSize: 12))
                             ),
                        ],
                      ),
                      // Search Box
                      Expanded(
                        flex: 2,
                        child: TextField(
                          controller: _searchController,
                          decoration: const InputDecoration(
                            hintText: 'Ürün ara...',
                            prefixIcon: Icon(LucideIcons.search, size: 20, color: Colors.grey),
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
                      const SizedBox(width: 16),
                      // Category & Brand Filter
                      Expanded(flex: 1, child: _buildCategoryDropdown()),
                      const SizedBox(width: 16),
                      Expanded(flex: 1, child: _buildBrandDropdown()),
                      const SizedBox(width: 16),
                      // Stock Filter
                      Expanded(
                        flex: 1,
                        child: _buildStockDropdown(),
                      ),
                      const SizedBox(width: 16),
                      // Page Size Dropdown
                      SizedBox(width: 100, child: _buildPageSizeDropdown()),
                    ],
                  )
                : Column(
                    children: [
                      TextField(
                        controller: _searchController,
                        decoration: const InputDecoration(
                          hintText: 'Ürün ara...',
                          prefixIcon: Icon(LucideIcons.search, size: 20, color: Colors.grey),
                        ),
                        onChanged: (value) {
                          if (_debounce?.isActive ?? false) _debounce!.cancel();
                          _debounce = Timer(const Duration(milliseconds: 500), () {
                            setState(() => _searchQuery = value);
                            _loadProducts();
                          });
                        },
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(child: _buildCategoryDropdown()),
                          const SizedBox(width: 12),
                          Expanded(child: _buildBrandDropdown()),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(child: _buildStockDropdown()),
                          const SizedBox(width: 12),
                          SizedBox(width: 80, child: _buildPageSizeDropdown()),
                          const SizedBox(width: 12),
                           SizedBox(
                            width: 24,
                            child: Checkbox(
                              value: _selectedIds.isNotEmpty && _selectedIds.length == _products.length,
                              onChanged: (val) => _selectAll(),
                              activeColor: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
          ),

          const SizedBox(height: 24),

          // Products Grid/List
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _products.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(LucideIcons.package, size: 64, color: Colors.grey.shade300),
                            const SizedBox(height: 16),
                            Text('Ürün bulunamadı', style: TextStyle(color: Colors.grey.shade500)),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: () => _loadProducts(),
                        child: ListView.separated(
                          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 8),
                          itemCount: _products.length + (_hasMore ? 1 : 0),
                          separatorBuilder: (context, index) => const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            if (index == _products.length) {
                              return Padding(
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                child: Center(
                                  child: _isLoadingMore
                                      ? const CircularProgressIndicator()
                                      : OutlinedButton.icon(
                                          onPressed: () => _loadProducts(loadMore: true),
                                          icon: const Icon(LucideIcons.chevronsDown, size: 16),
                                          label: const Text('Daha Fazla Yükle'),
                                          style: OutlinedButton.styleFrom(
                                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                                          ),
                                        ),
                                ),
                              );
                            }
                            return ProductListItem(
                              product: _products[index],
                              brands: _brands,
                              categories: _categories,
                              isSelected: _selectedIds.contains(_products[index].id),
                              onSelect: (val) => _toggleSelection(_products[index].id),
                              onUpdate: () => _loadProducts(),
                              onDetailTap: () => _openProductDetail(_products[index]),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }


  List<Widget> _buildHeaderActions() {
    return [
      IconButton(
        onPressed: _importProducts,
        icon: const Icon(LucideIcons.upload),
        tooltip: 'Excel Yükle (Import)',
      ),
      const SizedBox(width: 8),
      IconButton(
        onPressed: _exportProducts,
        icon: const Icon(LucideIcons.download),
        tooltip: 'Excel İndir',
      ),
      const SizedBox(width: 8),
      IconButton(
        icon: const Icon(LucideIcons.refreshCw),
        onPressed: () => _loadProducts(),
      ),
      const SizedBox(width: 8),
      ElevatedButton.icon(
        onPressed: () => _openProductDetail(),
        icon: const Icon(LucideIcons.plus, size: 18),
        label: const Text('Yeni Ürün'),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 0,
        ),
      ),
    ];
  }

  Widget _buildStockDropdown() {
    return DropdownButtonFormField<String>(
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
            color: _isExpanded ? AppColors.primary.withValues(alpha: 0.5) : Theme.of(context).dividerColor,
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
                  color: _getStockColor(widget.product).withValues(alpha: 0.1),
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
