import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/product.dart';

class ProductRepository {
  final SupabaseClient _client = Supabase.instance.client;

  /// Get paginated products
  Future<List<Product>> getProducts({
    int page = 1,
    int limit = 10,
    String? search,
    String? categoryId,
    String? brandId,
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
    if (brandId != null) {
      query = query.eq('brand_id', brandId);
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
        .select('*, variants:product_variants(*)')
        .eq('id', id)
        .maybeSingle();

    return response != null ? Product.fromJson(response) : null;
  }

  /// Get product count (for pagination)
  Future<int> getCount({String? categoryId, String? brandId, String? stockStatus}) async {
    var query = _client.from('products').select('id');
    
    if (categoryId != null) {
      query = query.eq('category_id', categoryId);
    }
    if (brandId != null) {
      query = query.eq('brand_id', brandId);
    }
    if (stockStatus != null) {
      query = query.eq('stock_status', stockStatus);
    }

    final response = await query;
    return (response as List).length;
  }

  /// Get low stock products with variants
  Future<List<Product>> getLowStock({int limit = 10, int threshold = 10}) async {
    final response = await _client
        .from('products')
        .select('*, variants:product_variants(*)')
        .gt('stock_quantity', 0)
        .lte('stock_quantity', threshold)
        .eq('is_active', true)
        .order('stock_quantity', ascending: true)
        .limit(limit);

    return (response as List).map((e) => Product.fromJson(e)).toList();
  }

  /// Get out of stock products with variants
  Future<List<Product>> getOutOfStock({int limit = 10}) async {
    final response = await _client
        .from('products')
        .select('*, variants:product_variants(*)')
        .lte('stock_quantity', 0)
        .eq('is_active', true)
        .order('name', ascending: true)
        .limit(limit);

    return (response as List).map((e) => Product.fromJson(e)).toList();
  }

  /// Get sufficient stock products with variants
  Future<List<Product>> getSufficientStock({int limit = 10, int threshold = 10}) async {
    final response = await _client
        .from('products')
        .select('*, variants:product_variants(*)')
        .gt('stock_quantity', threshold)
        .eq('is_active', true)
        .order('stock_quantity', ascending: false) // Highest stock first
        .limit(limit);

    print('DEBUG: Fetched ${response.length} sufficient products');
    if (response.isNotEmpty) {
      print('DEBUG: First product variants: ${(response[0]['variants'] as List?)?.length}');
    }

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

  /// Update variant stock
  Future<void> updateVariantStock(String variantId, int quantity) async {
    final stockStatus = quantity <= 0 
        ? 'out_of_stock' 
        : quantity <= 10 
            ? 'low_stock' 
            : 'in_stock';

    await _client.from('product_variants').update({
      'stock_quantity': quantity,
      'stock_status': stockStatus,
      'updated_at': DateTime.now().toIso8601String(),
    }).eq('id', variantId);
    
    // Note: You might want to trigger a recalculation of the parent product's total stock here
    // or rely on a database trigger.
  }

  /// Create new product
  Future<Product> create(Map<String, dynamic> data) async {
    final response = await _client
        .from('products')
        .insert(data)
        .select()
        .single();
    
    return Product.fromJson(response);
  }

  // Variant Methods

  Future<void> createVariant(Map<String, dynamic> data) async {
    await _client.from('product_variants').insert(data);
  }

  Future<void> updateVariant(String id, Map<String, dynamic> data) async {
    await _client.from('product_variants').update(data).eq('id', id);
  }

  Future<void> deleteVariant(String id) async {
    await _client.from('product_variants').delete().eq('id', id);
  }

  Future<void> bulkUpdatePrice({
    required List<String> ids,
    required String type,
    required double value,
    required int rounding,
  }) async {
    await _client.rpc('bulk_update_prices', params: {
      'p_product_ids': ids,
      'p_update_type': type,
      'p_value': value,
      'p_rounding': rounding,
    });
  }

  Future<void> bulkUpdateStatus(List<String> ids, bool isActive) async {
    await _client.from('products')
        .update({'is_active': isActive})
        .filter('id', 'in', ids);
  }

  Future<void> bulkUpsert(List<Map<String, dynamic>> products) async {
    // Supabase upsert: checks primary key (ID). If match, update. Else insert.
    // For Excel import, we might want to also match by SKU if ID is missing?
    // Standard upsert works on PK (id). 
    // If we want SKU match, we need a custom function or handle ID mapping manually.
    // For now, let's assume if ID is present -> Update, if ID is empty -> Insert.
    
    // Split into batches to avoid packet size limits
    const batchSize = 100;
    for (var i = 0; i < products.length; i += batchSize) {
      var end = (i + batchSize < products.length) ? i + batchSize : products.length;
      var batch = products.sublist(i, end);
      
      // Clean up batch: Remove empty IDs so Postgres generates new UUIDs
      var cleanBatch = batch.map((p) {
        if (p['id'] == null || p['id'].toString().isEmpty) {
          p.remove('id');
        }
        return p;
      }).toList();

      await _client.from('products').upsert(cleanBatch);
    }
  }
}
