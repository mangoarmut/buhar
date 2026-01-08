import 'dart:async';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import '../models/models.dart'; // Exports Serverpod Product + Local Category
import '../repositories/repositories.dart';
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

  // ... (Methods) ...

  Widget _buildCategoryDropdown() {
    return DropdownButtonFormField<int>(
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
    return DropdownButtonFormField<int>(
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

