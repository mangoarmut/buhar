import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:math';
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
    String? storeId,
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
        .select('*, variants:product_variants(*), product_categories(category_id)')
        .eq('id', id)
        .maybeSingle();

    print('🔍 DEBUG getById: response = $response');
    if (response != null) {
      print('🔍 DEBUG getById: product_categories = ${response['product_categories']}');
      print('🔍 DEBUG getById: variants = ${response['variants']}');
    }

    return response != null ? Product.fromJson(response) : null;
  }

  /// Get product count (for pagination)
  Future<int> getCount({String? categoryId, String? brandId, String? stockStatus, String? storeId}) async {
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
    if (storeId != null) {
      query = query.eq('store_id', storeId);
    }

    final response = await query;

    return (response as List).length;
  }

  /// Get all product IDs matching filters (for bulk selection)
  Future<List<String>> getAllIds({
    String? search,
    String? categoryId,
    String? brandId,
    String? stockStatus,
    String? storeId,
  }) async {
    var query = _client.from('products').select('id');

    // Apply filters matching getProducts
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
    if (storeId != null) {
      query = query.eq('store_id', storeId);
    }

    final response = await query;
    return (response as List).map((e) => e['id'] as String).toList();
  }

  /// Get low stock products with variants
  Future<List<Product>> getLowStock({int limit = 10, int threshold = 10, String? storeId}) async {
    var query = _client
        .from('products')
        .select('*, variants:product_variants(*)')
        .gt('stock_quantity', 0)
        .lte('stock_quantity', threshold)
        .eq('is_active', true);

    if (storeId != null) {
      query = query.eq('store_id', storeId);
    }

    final response = await query
        .order('stock_quantity', ascending: true)
        .limit(limit);

    return (response as List).map((e) => Product.fromJson(e)).toList();
  }

  /// Get out of stock products with variants
  Future<List<Product>> getOutOfStock({int limit = 10, String? storeId}) async {
    var query = _client
        .from('products')
        .select('*, variants:product_variants(*)')
        .lte('stock_quantity', 0)
        .eq('is_active', true);

    if (storeId != null) {
      query = query.eq('store_id', storeId);
    }

    final response = await query
        .order('name', ascending: true)
        .limit(limit);

    return (response as List).map((e) => Product.fromJson(e)).toList();
  }

  /// Get sufficient stock products with variants
  Future<List<Product>> getSufficientStock({int limit = 10, int threshold = 10, String? storeId}) async {
    var query = _client
        .from('products')
        .select('*, variants:product_variants(*)')
        .gt('stock_quantity', threshold)
        .eq('is_active', true);

    if (storeId != null) {
      query = query.eq('store_id', storeId);
    }

    final response = await query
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
    // 1. Extract category_ids if present
    List<String>? categoryIds;
    if (data.containsKey('category_ids')) {
      categoryIds = (data['category_ids'] as List?)?.map((e) => e.toString()).toList();
      data.remove('category_ids'); // Remove from main payload
    }

    data['updated_at'] = DateTime.now().toIso8601String();
    
    // 2. Update Product
    await _client.from('products').update(data).eq('id', id);

    // 3. Sync Categories if changed
    if (categoryIds != null) {
      print('🔧 DEBUG: Syncing ${categoryIds.length} categories for product $id');
      print('🔧 DEBUG: Category IDs: $categoryIds');
      
      // Simplest Strategy: Delete All & Re-Insert (Transaction ideal but this works)
      await _client.from('product_categories').delete().eq('product_id', id);
      print('🔧 DEBUG: Deleted old categories');
      
      if (categoryIds.isNotEmpty) {
        final pivotData = categoryIds.map((catId) => {
          'product_id': id,
          'category_id': catId,
        }).toList();
        
        await _client.from('product_categories').insert(pivotData);
        print('🔧 DEBUG: Inserted new categories: $pivotData');
        
        // Also update the legacy category_id for backwards compatibility (Set to first one)
        await _client.from('products').update({
          'category_id': categoryIds.first 
        }).eq('id', id);
      } else {
        // If empty, clear legacy too
        await _client.from('products').update({
          'category_id': null
        }).eq('id', id);
      }
    }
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
    // 1. Extract category_ids
    List<String>? categoryIds;
    if (data.containsKey('category_ids')) {
      categoryIds = (data['category_ids'] as List?)?.map((e) => e.toString()).toList();
      data.remove('category_ids');
    }
    
    // Set legacy category_id from first item if present and not set
    if (categoryIds != null && categoryIds.isNotEmpty && !data.containsKey('category_id')) {
      data['category_id'] = categoryIds.first;
    }

    // 2. Insert Product
    final response = await _client
        .from('products')
        .insert(data)
        .select()
        .single();
    
    final newProduct = Product.fromJson(response);
    final newId = newProduct.id;

    // 3. Insert Categories
    if (categoryIds != null && categoryIds.isNotEmpty) {
      final pivotData = categoryIds.map((catId) => {
        'product_id': newId,
        'category_id': catId,
      }).toList();
      
      await _client.from('product_categories').insert(pivotData);
    }
    
    return newProduct;
  }

  // Variant Methods

  Future<void> createVariant(Map<String, dynamic> data) async {
    final res = await _client.from('product_variants').insert(data).select().single();
    
    // Auto-create inventory if stock > 0
    // This ensures the inventory trigger syncs back correctly
    final stock = data['stock_quantity'];
    if (stock != null && stock is int && stock > 0) {
       // Fetch default warehouse (limit 1 for now)
       final warehouse = await _client.from('warehouses').select('id').limit(1).maybeSingle();
       if (warehouse != null) {
          await _client.from('inventory').insert({
             'product_id': data['product_id'],
             'product_variant_id': res['id'],
             'warehouse_id': warehouse['id'],
             'quantity': stock
          });
       }
    }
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

  Future<void> bulkUpdateCategory(List<String> ids, String categoryId) async {
    await _client.from('products')
        .update({'category_id': categoryId})
        .filter('id', 'in', ids);
  }

  Future<void> bulkUpdateStockStatus(List<String> ids, String status) async {
    // If setting to 'out_of_stock', we might want to set qty to 0 too? 
    // Usually yes. But if setting to 'in_stock', what qty? Maybe just status.
    // For now, just status.
    final Map<String, dynamic> data = {'stock_status': status};
    if (status == 'out_of_stock') {
      data['stock_quantity'] = 0;
    }
    
    await _client.from('products')
        .update(data)
        .filter('id', 'in', ids);
  }

  /// Bulk Duplicate Products
  /// Fetches products, creates a copy with new Category ID and SKU suffix, and inserts them.
  Future<int> bulkDuplicate({
    required List<String> ids,
    required String targetCategoryId,
    String skuSuffix = 'STK', // Treating this as PREFIX now
    bool includeVariants = true,
  }) async {
    int successCount = 0;
    
    // 1. Fetch original products with variants
    final response = await _client
        .from('products')
        .select('*, variants:product_variants(*)')
        .filter('id', 'in', ids);
        
    final originals = (response as List).map((e) => Product.fromJson(e)).toList();

    for (final original in originals) {
      try {
        // 2. Prepare new Product payload
        // Generate Random SKU: PREFIX-ABC12 (5 chars)
        final randomCode = DateTime.now().microsecondsSinceEpoch.toString().substring(8) + 
                           (1000 + (original.sku.hashCode % 8999)).toString(); 
        
        var newSku = '$skuSuffix-${_generateRandomString(5)}'; 
        
        final newProductData = {
          'name': original.name, 
          'slug': '${original.slug}-${_generateRandomString(6)}',
          'sku': newSku,
          'description': original.description,
          'short_description': original.shortDescription,
          'price': original.price,
          'compare_price': original.comparePrice, 
          'cost_price': original.costPrice,
          'stock_quantity': original.stockQuantity,
          'stock_status': original.stockStatus,
          'low_stock_threshold': original.lowStockThreshold,
          'category_id': targetCategoryId, 
          'brand_id': original.brandId,
          'image_url': original.imageUrl,
          'gallery_urls': original.galleryUrls,
          'weight': original.weight,
          'dimensions': original.dimensions,
          'is_active': false, 
          'is_featured': false,
          'is_new': true,
          'is_bestseller': false,
          'seo_title': original.seoTitle,
          'seo_description': original.seoDescription,
        };

        // 3. Insert new Product with Retry Logic
        bool inserted = false;
        int attempts = 0;
        
        while (!inserted && attempts < 3) {
          try {
             attempts++;
             final newProductRes = await _client.from('products').insert(newProductData).select().single();
             final newProductId = newProductRes['id'];
             inserted = true;
     
             // 4. Duplicate Variants (Only if requested)
             if (includeVariants && original.variants != null && original.variants!.isNotEmpty) {
               for (final variant in original.variants!) {
                  final newVariantSku = '$newSku-${variant.name.replaceAll(" ", "").substring(0, 3)}'; // Sku-Var
                  await _client.from('product_variants').insert({
                    'product_id': newProductId,
                    'name': variant.name,
                    'sku': newVariantSku,
                    'price': variant.price,
                    'stock_quantity': variant.stockQuantity,
                    'stock_status': variant.stockStatus,
                    'options': variant.options,
                  });
               }
             }
             
             successCount++;
          } catch (e) {
             // If duplicate key error, retry with new SKU
             if (e.toString().contains('duplicate key') || e.toString().contains('23505')) {
                print('Duplicate SKU collision for $newSku, retrying ($attempts/3)...');
                newSku = '$skuSuffix-${_generateRandomString(5)}';
                newProductData['sku'] = newSku;
             } else {
               print('Error duplicating product ${original.name}: $e');
               break; // Non-recoverable error
             }
          }
        }
      } catch (e) {
        print('Error duplicating product ${original.name}: $e');
      }
    }
    
    return successCount;
  }

  String _generateRandomString(int length) {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final random = Random.secure();
    return List.generate(length, (index) => chars[random.nextInt(chars.length)]).join();
  }


  Future<void> bulkAddVariants({
    required List<String> productIds,
    required List<Map<String, dynamic>> variantsData,
  }) async {
    // For each product, add each variant in the list
    for (final productId in productIds) {
      try {
        // Fetch product to get base SKU
        final productRes = await _client.from('products').select('sku').eq('id', productId).maybeSingle();
        if (productRes == null) continue;
        final String baseSku = productRes['sku'];

        for (final variant in variantsData) {
          final String variantName = variant['name'];
          // Generate SKU: BaseSKU-VariantName (cleaned)
          final cleanName = variantName.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '').toUpperCase();
          final String variantSku = '$baseSku-$cleanName';

          await _client.from('product_variants').insert({
            'product_id': productId,
            'name': variantName,
            'sku': variantSku,
            'price': variant['price'],
            'stock_quantity': variant['stock'],
            'stock_status': (variant['stock'] as int) > 0 ? 'in_stock' : 'out_of_stock',
            'options': {}, // Default empty options
          });
        }
      } catch (e) {
        print('Error adding variants to product $productId: $e');
      }
    }
  }

  // Stock Approval Workflow
  
  /// Get pending stock requests (for Admins)
  Future<List<Map<String, dynamic>>> getStockRequests() async {
    final response = await _client
        .from('stock_change_requests')
        .select('*, products(name, sku), warehouses(name), profiles:requester_id(first_name, last_name)')
        .eq('status', 'pending')
        .order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(response);
  }

  /// Submit a stock change request (for Editors)
  Future<void> requestStockChange({
    required String productId,
    required int newQuantity,
    required int currentQuantity,
    String? warehouseId,
    String? variantId,
    String? reason,
  }) async {
    await _client.from('stock_change_requests').insert({
      'product_id': productId,
      'warehouse_id': warehouseId,
      'variant_id': variantId,
      'requested_quantity': newQuantity,
      'current_quantity': currentQuantity,
      'reason': reason,
    });
  }

  /// Approve or Reject a request
  Future<void> updateStockRequestStatus(String requestId, String status) async {
    if (status != 'approved' && status != 'rejected') return;
    
    await _client.from('stock_change_requests').update({
      'status': status,
      'updated_at': DateTime.now().toIso8601String(),
    }).eq('id', requestId);
    
    // If Approved, we must apply the stock change using an RPC or direct update
    // Ideally, use a Database Trigger or Edge Function to ensure atomicity.
    // For now, we will do it client-side (Admin triggers it), but inside a transaction if possible.
    // Since Supabase Flutter doesn't support easy transactions yet, we'll do it sequentially.
  }

  // Helper to apply the approved stock
  Future<void> applyApprovedStock(String requestId) async {
     // 1. Get the request details
     final req = await _client.from('stock_change_requests').select().eq('id', requestId).single();
     
     final productId = req['product_id'];
     final warehouseId = req['warehouse_id'];
     final variantId = req['variant_id'];
     final newQty = req['requested_quantity'] as int;

     // 2. Call the new Inventory System (if present) OR fall back to simple product/variant update
     // We will use the existing updateStock / updateVariantStock logic or Inventory logic.
     
     // Note: If warehouseId is present, we must update `inventory` table.
     // If not, we update `products.stock_quantity`.
     
     if (warehouseId != null) {
       // Update Inventory
       final inventoryRepo = Supabase.instance.client.from('inventory');
       
       if (variantId != null) {
           await inventoryRepo.upsert({
             'product_id': productId,
             'warehouse_id': warehouseId,
             'product_variant_id': variantId,
             'quantity': newQty,
           });
       } else {
           await inventoryRepo.upsert({
             'product_id': productId,
             'warehouse_id': warehouseId,
             'quantity': newQty,
           });
       }
     } else {
       // Global Stock Update (Legacy or Simple)
       if (variantId != null) {
         await updateVariantStock(variantId, newQty);
       } else {
         await updateStock(productId, newQty);
       }
     }
     
     // 3. Mark as Approved
     await updateStockRequestStatus(requestId, 'approved');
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
  Future<void> delete(String id) async {
    await _client.from('products').delete().eq('id', id);
  }

  Future<void> bulkDelete(List<String> ids) async {
    // Manually Cascade Delete dependencies to avoid 409 Conflict
    // 1. Delete Dependencies
    await _client.from('product_variants').delete().filter('product_id', 'in', ids);
    await _client.from('product_categories').delete().filter('product_id', 'in', ids);
    await _client.from('product_reviews').delete().filter('product_id', 'in', ids);
    // 2. Delete Products
    await _client.from('products').delete().filter('id', 'in', ids);
  }
}
