import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/product.dart';

class ProductRepository {
  final SupabaseClient _client = Supabase.instance.client;

  /// Get paginated products
  Future<List<Product>> getProducts({
    int page = 1,
    int limit = 10,
    String? search,
    int? categoryId,
    int? brandId,
    String? stockStatus,
    String? storeId,
    String orderBy = 'created_at',
    bool ascending = false,
  }) async {
    var query = _client.from('products').select('*, variants:product_variants(*)');
    
    if (search != null && search.isNotEmpty) {
      query = query.ilike('name', '%$search%');
    }
    
    if (categoryId != null) {
      query = query.eq('category_id', categoryId);
    }
    
    if (brandId != null) {
      query = query.eq('brand_id', brandId);
    }
    
    // stockStatus filtering might need careful handling if it's string vs integer enum
    if (stockStatus != null) {
      query = query.eq('stock_status', stockStatus);
    }
    
    // Pagination
    final from = (page - 1) * limit;
    final to = from + limit - 1;
    
    final List<dynamic> data = await query.range(from, to).order(orderBy, ascending: ascending);
    
    return data.map((json) {
       // Handle nested variants if Supabase returns them
       // If not returned by default (foreign key issue), we might need explicit join or separate fetch
       // Assuming RLS/FKs are set up to allow join
       return Product.fromJson(json);
    }).toList();
  }

  /// Get single product by ID
  Future<Product?> getById(int id) async {
    final data = await _client.from('products').select('*, variants:product_variants(*)').eq('id', id).maybeSingle();
    if (data == null) return null;
    return Product.fromJson(data);
  }

  /// Create new product
  Future<Product> create(Product product) async {
    // Omit ID for insert
    final json = product.toJson();
    json.remove('id');
    json.remove('variants'); // Handle variants separately if needed
    
    final data = await _client.from('products').insert(json).select().single();
    final newProduct = Product.fromJson(data);
    
    // If variants were passed, create them
    /*
    if (product.variants != null) {
       for (var v in product.variants!) {
          // ensure product_id is set
          // ... 
       }
    }
    */
    
    return newProduct;
  }

  /// Update product
  Future<void> update(Product product) async {
    final json = product.toJson();
    json.remove('variants'); // Don't update nested variants via product update
    await _client.from('products').update(json).eq('id', product.id!);
  }

  /// Delete product
  Future<void> delete(int id) async {
    await _client.from('products').delete().eq('id', id);
  }

  /// Update stock
  Future<void> updateStock(int id, int quantity) async {
    final stockStatus = quantity <= 0 
          ? StockStatus.outOfStock 
          : quantity <= 10 
              ? StockStatus.lowStock 
              : StockStatus.inStock;
              
    await _client.from('products').update({
       'stock_quantity': quantity,
       'stock_status': stockStatus,
       'updated_at': DateTime.now().toIso8601String(),
    }).eq('id', id);
  }

  /// Get Low Stock Products (For Dashboard)
  Future<List<Product>> getLowStock({String? storeId}) async {
    final List<dynamic> data = await _client.from('products')
            .select('*, variants:product_variants(*)')
            .or('stock_status.eq.low_stock,stock_status.eq.out_of_stock')
            .limit(5);
            
    return data.map((json) => Product.fromJson(json)).toList();
  }
  
  // --- Variant Methods ---
  
  Future<void> createVariant(ProductVariant variant) async {
     final json = variant.toJson();
     json.remove('id');
     await _client.from('product_variants').insert(json);
  }

  Future<void> updateVariant(ProductVariant variant) async {
    await _client.from('product_variants').update(variant.toJson()).eq('id', variant.id!);
  }

  Future<void> deleteVariant(int id) async {
    await _client.from('product_variants').delete().eq('id', id);
  }

  // --- Methods added to fix build errors ---

  Future<Product> createProduct(Product product) async {
    return create(product);
  }
  
  Future<void> deleteProduct(int id) async {
     await delete(id);
  }
  
  // Placeholder for Stock Requests
  Future<List<dynamic>> getStockRequests() async {
    return [];
  }
  
  Future<List<ProductVariant>> getVariants(int productId) async {
    final List<dynamic> data = await _client.from('product_variants').select().eq('product_id', productId);
    return data.map((json) => ProductVariant.fromJson(json)).toList();
  }

  Future<void> applyApprovedStock(int requestId) async {
    // Placeholder
  }

  Future<void> updateStockRequestStatus(int requestId, String status) async {
    // Placeholder
  }

  Future<void> requestStockChange({
    required int productId,
    int? variantId, 
    int? warehouseId,
    required int currentQuantity,
    required int newQuantity,
    required String reason,
  }) async {
    // Placeholder
  }

  Future<Product?> findBySku(String sku, String storeId) async {
     // Check variants first
     final variantData = await _client.from('product_variants').select('product_id').eq('sku', sku).maybeSingle();
     if (variantData != null) {
        return getById(variantData['product_id']);
     }
     
     // Check main product (if it has SKU, not in current model but assuming)
     return null;
  }
}
