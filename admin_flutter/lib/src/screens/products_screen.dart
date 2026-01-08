import 'dart:async';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import '../models/models.dart'; // Exports Serverpod Product + Local Category
import '../repositories/repositories.dart';
import '../theme/app_colors.dart'; // Added
import 'product_detail_screen.dart';
import '../widgets/product_table_view.dart';
// import '../widgets/bulk_price_update_dialog.dart'; // Commented out until updated
// import '../widgets/bulk_category_update_dialog.dart';
// import '../widgets/bulk_stock_status_dialog.dart';
// import '../widgets/bulk_duplicate_dialog.dart';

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
  List<Category> _categories = []; // Local Category Logic
  List<Brand> _brands = []; // Local Brand Logic
  
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _hasMore = true;
  int _currentPage = 1;
  int _pageSize = 10;
  String? _selectedStockStatus;
  String _searchQuery = '';
  Timer? _debounce;
  final _searchController = TextEditingController();
  
  // Filter query params
  int? _filterCategoryId;
  int? _filterBrandId;

  // Bulk Selection State (Now INT)
  final Set<int> _selectedIds = {};

  @override
  void initState() {
    super.initState();
    _loadProducts();
    _loadMetadata();
  }

  Future<void> _loadProducts({bool refresh = false}) async {
    if (refresh) {
      _currentPage = 1;
      _products.clear();
      _hasMore = true;
    }
    
    if (!_hasMore || (_isLoading && !refresh) || _isLoadingMore) return;

    setState(() {
      if (refresh) _isLoading = true;
      else _isLoadingMore = true;
    });

    try {
      final items = await _productRepo.getProducts(
        page: _currentPage,
        limit: _pageSize,
        search: _searchQuery,
        categoryId: _filterCategoryId,
        brandId: _filterBrandId,
        // stockStatus: _selectedStockStatus, // If repo supports it
      );

      if (mounted) {
        setState(() {
          if (refresh) _products = items;
          else _products.addAll(items);
          
          _hasMore = items.length >= _pageSize;
          if (_hasMore) _currentPage++;
          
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

  Future<void> _loadMetadata() async {
    try {
      final cats = await _categoryRepo.getCategories(pageSize: 100);
      final brands = await _brandRepo.getBrands(pageSize: 100);
      if (mounted) {
        setState(() {
          _categories = cats;
          _brands = brands;
        });
      }
    } catch (_) {}
  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      setState(() {
        _searchQuery = query;
        _currentPage = 1;
      });
      _loadProducts(refresh: true);
    });
  }

  void _openProductDetail([Product? product]) async {
    final result = await Navigator.push(
      context, 
      MaterialPageRoute(builder: (_) => ProductDetailScreen(
        product: product, 
        onBack: () => Navigator.pop(context, true)
      ))
    );
    if (result == true) {
      _loadProducts(refresh: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 768;

    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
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
                    Text('ÜRÜN YÖNETİMİ',
                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.primary, letterSpacing: 0.5)),
                    const Text('Ürünler', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  ],
                ),
                ElevatedButton.icon(
                  onPressed: () => _openProductDetail(),
                  icon: const Icon(LucideIcons.plus, size: 18),
                  label: const Text('Yeni Ürün'),
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
                ),
              ],
            ),
          ),
          
          // Filters
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          hintText: 'Ürün ara (SKU, İsim)...',
                          prefixIcon: Icon(LucideIcons.search, size: 20, color: Colors.grey.shade400),
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                          contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 12),
                        ),
                        onChanged: _onSearchChanged,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: _buildCategoryDropdown()),
                    const SizedBox(width: 12),
                    Expanded(child: _buildBrandDropdown()),
                  ],
                ),
              ],
            ),

          ),
          
          const SizedBox(height: 16),
          
          // Table
          Expanded(
            child: _isLoading 
              ? const Center(child: CircularProgressIndicator())
              : ProductTableView(
                  products: _products,
                  categoryMap: const {}, // Legacy map required by widget
                  selectedIds: const {},
                  onToggleSelection: (id) {},
                  onSelectAll: () {}, // Changed from (val) to ()
                  onSelectProduct: _openProductDetail,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryDropdown() {
    return const SizedBox(); // Placeholder to fix build
  }

  Widget _buildBrandDropdown() {
    return const SizedBox(); // Placeholder to fix build
  }
}

