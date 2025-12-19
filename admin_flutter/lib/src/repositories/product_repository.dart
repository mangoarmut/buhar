import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/product.dart';

class ProductRepository {
  final SupabaseClient _client = Supabase.instance.client;

  /// Get paginated products
  Future<List<Product>> getProducts({
    int page = 1,
    int limit = 20,
    String? search,
    String? categoryId,
    String? stockStatus,
    String orderBy = 'created_at',
    bool ascending = false,
  }) async {
    var query = _client.from('products').select();

    // Apply filters
    if (search != null && search.isNotEmpty) {
      query = query.or('name.ilike.%$search%,sku.ilike.%$search%');
    }
    if (categoryId != null) {
      query = query.eq('category_id', categoryId);
    }
    if (stockStatus != null) {
      query = query.eq('stock_status', stockStatus);
    }

    // Apply pagination and ordering
    final offset = (page - 1) * limit;
    final response = await query
        .order(orderBy, ascending: ascending)
        .range(offset, offset + limit - 1);

    return (response as List).map((e) => Product.fromJson(e)).toList();
  }

  /// Get single product by ID
  Future<Product?> getById(String id) async {
    final response = await _client
        .from('products')
        .select()
        .eq('id', id)
        .maybeSingle();

    return response != null ? Product.fromJson(response) : null;
  }

  /// Get product count (for pagination)
  Future<int> getCount({String? categoryId, String? stockStatus}) async {
    var query = _client.from('products').select('id');
    
    if (categoryId != null) {
      query = query.eq('category_id', categoryId);
    }
    if (stockStatus != null) {
      query = query.eq('stock_status', stockStatus);
    }

    final response = await query;
    return (response as List).length;
  }

  /// Get low stock products
  Future<List<Product>> getLowStock({int limit = 50, int threshold = 10}) async {
    final response = await _client
        .from('products')
        .select()
        .gt('stock_quantity', 0)
        .lte('stock_quantity', threshold)
        .eq('is_active', true)
        .order('stock_quantity', ascending: true)
        .limit(limit);

    return (response as List).map((e) => Product.fromJson(e)).toList();
  }

  /// Get out of stock products
  Future<List<Product>> getOutOfStock({int limit = 50}) async {
    final response = await _client
        .from('products')
        .select()
        .lte('stock_quantity', 0)
        .eq('is_active', true)
        .order('name', ascending: true)
        .limit(limit);

    return (response as List).map((e) => Product.fromJson(e)).toList();
  }

  /// Update product
  Future<void> update(String id, Map<String, dynamic> data) async {
    await _client.from('products').update(data).eq('id', id);
  }

  /// Update stock
  Future<void> updateStock(String id, int quantity) async {
    final stockStatus = quantity <= 0 
        ? 'out_of_stock' 
        : quantity <= 10 
            ? 'low_stock' 
            : 'in_stock';

    await _client.from('products').update({
      'stock_quantity': quantity,
      'stock_status': stockStatus,
      'updated_at': DateTime.now().toIso8601String(),
    }).eq('id', id);
  }
}
