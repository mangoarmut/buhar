import 'dart:async';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../theme/theme_provider.dart';
import '../models/models.dart';
import '../repositories/repositories.dart';
import 'product_detail_screen.dart';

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

  @override
  void initState() {
    super.initState();
    _loadProducts();
    _loadMetadata();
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

  Future<void> _updateStock(String productId, int newStock) async {
    try {
      await _productRepo.updateStock(productId, newStock);
      _loadProducts();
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

  String _formatCurrency(double value) {
    return '₺${value.toStringAsFixed(2)}';
  }

  Future<void> _openProductDetail([Product? product]) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => ProductDetailScreen(product: product),
      ),
    );

    if (result == true) {
      _loadProducts();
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
            padding: const EdgeInsets.all(32),
            child: Row(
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
                  children: [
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
                  ],
                ),
              ],
            ),
          ),

          // Search & Filters
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: LayoutBuilder(
              builder: (context, constraints) {
                // ... same layout logic ...
                  return Row(
                  children: [
                    // Search Box
                    Expanded(
                      flex: 2,
                      child: TextField(
                        controller: _searchController,
                        decoration: const InputDecoration(
                          hintText: 'Ürün ara (isim veya SKU)...',
                          prefixIcon: Icon(LucideIcons.search, size: 20, color: Colors.grey),
                          // Border provided by Theme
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
                    // Stock Filter
                    Expanded(
                      flex: 1,
                      child: DropdownButtonFormField<String>(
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
                      ),
                    ),
                    const SizedBox(width: 16),
                    // Page Size Dropdown
                    Container(
                      width: 100,
                      child: DropdownButtonFormField<int>(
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
                      ),
                    ),
                  ],
                );
              },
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
                              brands: _brands ?? [],
                              categories: _categories ?? [],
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


}

class ProductListItem extends StatefulWidget {
  final Product product;
  final List<Category> categories;
  final List<Brand> brands;
  final VoidCallback onUpdate;
  final VoidCallback onDetailTap;

  const ProductListItem({
    super.key,
    required this.product,
    required this.categories,
    required this.brands,
    required this.onUpdate,
    required this.onDetailTap,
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
    _selectedCategoryId = widget.product.categoryId;
    _selectedBrandId = widget.product.brandId;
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
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: _isExpanded ? AppColors.primary.withOpacity(0.5) : AppColors.lightBorder,
          width: _isExpanded ? 2 : 1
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
              // Image
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade200),
                  image: widget.product.imageUrl != null
                      ? DecorationImage(
                          image: NetworkImage(widget.product.imageUrl!),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
                child: widget.product.imageUrl == null
                    ? Icon(LucideIcons.image, color: Colors.grey.shade300, size: 24)
                    : null,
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
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.lightBorder)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.lightBorder)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      filled: true,
      fillColor: Colors.grey.shade50,
    );
  }
}
