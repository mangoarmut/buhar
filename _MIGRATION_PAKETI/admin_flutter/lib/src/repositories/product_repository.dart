import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:math';
import '../models/product.dart';
import '../models/product_variant.dart';

class ProductRepository {
  final SupabaseClient _client = Supabase.instance.client;
  
  /// Expose client for batch operations from services
  SupabaseClient get client => _client;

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
    var query = _client.from('products').select('*, variants:product_variants(*)');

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
    // CRITICAL: Filter by store_id for multi-tenant isolation
    if (storeId != null) {
      query = query.eq('store_id', storeId);
    }

    // TODO: Uncomment after running migration_soft_delete.sql
    // Filter out deleted items by default
    query = query.filter('deleted_at', 'is', null);

    // Apply pagination and ordering
    final offset = (page - 1) * limit;
    print('DEBUG: ProductRepository.getProducts Query: offset=$offset, limit=$limit');
    
    final response = await query
        .order(orderBy, ascending: ascending)
        .range(offset, offset + limit - 1)
        .timeout(const Duration(seconds: 10));

    print('DEBUG: ProductRepository.getProducts Response Size: ${(response as List).length}');
    
    return (response as List).map((e) => Product.fromJson(e)).toList();
  }

  /// Get single product by ID
  Future<Product?> getById(String id, {String? storeId}) async {
    var query = _client
        .from('products')
        .select('*, variants:product_variants(*), product_categories(category_id)')
        .eq('id', id);
        
    if (storeId != null) {
      query = query.eq('store_id', storeId);
    }

    final response = await query.maybeSingle();

    // Debugging logic removed as it was empty in original
    return response != null ? Product.fromJson(response) : null;
  }

  /// Get single product by SKU (for Import checks)
  Future<Product?> findBySku(String sku, String storeId) async {
    final response = await _client
        .from('products')
        .select('*, variants:product_variants(*)')
        .eq('sku', sku)
        .eq('store_id', storeId) // SKU is unique per store/tenant usually, but here globally unique per migration. Safe to filter.
        .maybeSingle();

    return response != null ? Product.fromJson(response) : null;
  }

  /// Bulk SKU lookup (for Import optimization)
  /// Returns Map<SKU, ProductId> for existing products
  Future<Map<String, String>> findBySkus(List<String> skus, String storeId) async {
    if (skus.isEmpty) return {};
    
    // Supabase filter limitation: We chunk to avoid URL length issues
    const chunkSize = 100;
    Map<String, String> result = {};
    
    for (var i = 0; i < skus.length; i += chunkSize) {
      var chunk = skus.sublist(i, (i + chunkSize > skus.length) ? skus.length : i + chunkSize);
      
      final response = await _client
          .from('products')
          .select('id, sku')
          .eq('store_id', storeId)
          .filter('sku', 'in', chunk);
      
      for (var row in (response as List)) {
        result[row['sku'] as String] = row['id'] as String;
      }
    }
    
    return result;
  }

  /// Get product count (for pagination)
  /// Get product count (for pagination)
  Future<int> getCount({String? categoryId, String? brandId, String? stockStatus, String? storeId, String? search}) async {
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

    // Apply search filter
    if (search != null && search.isNotEmpty) {
      query = query.or('name.ilike.%$search%,sku.ilike.%$search%');
    }

    // Filter out deleted items
    query = query.filter('deleted_at', 'is', null);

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
    
    // Filter out deleted items
    query = query.filter('deleted_at', 'is', null);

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

    if (response.isNotEmpty) {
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
      
      // Simplest Strategy: Delete All & Re-Insert (Transaction ideal but this works)
      await _client.from('product_categories').delete().eq('product_id', id);
      
      if (categoryIds.isNotEmpty) {
        final pivotData = categoryIds.map((catId) => {
          'product_id': id,
          'category_id': catId,
        }).toList();
        
        await _client.from('product_categories').insert(pivotData);
        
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
  Future<List<Map<String, dynamic>>> getStockRequests({String? storeId}) async {
    var query = _client
        .from('stock_change_requests')
        .select('*, products!inner(name, sku, store_id), warehouses(name)')
        .eq('status', 'pending');
        
    if (storeId != null) {
      query = query.eq('products.store_id', storeId);
    }
        
    final response = await query.order('created_at', ascending: false);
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
  /* 
   * SOFT DELETE & RESTORE & FORCE DELETE
   */

  // --- Bulk Deletion Handling (Batched) ---
  
  // Helper for batching huge selections
  Future<void> _chunkedOperation(List<String> ids, Future<void> Function(List<String>) operation, {void Function(double)? onProgress}) async {
    const batchSize = 500; 
    int processed = 0;
    for (var i = 0; i < ids.length; i += batchSize) {
      final end = (i + batchSize < ids.length) ? i + batchSize : ids.length;
      final chunk = ids.sublist(i, end);
      try {
        await operation(chunk);
        processed += chunk.length;
        if (onProgress != null) {
           onProgress(processed / ids.length);
        }
      } catch (e) {
        print('Batch operation error (chunk $i-$end): $e');
        // Continue to next batch even if one fails
      }
    }
  }

  /// Soft Delete (Archive)
  Future<void> delete(String id) async {
    await _client.from('products').update({
      'deleted_at': DateTime.now().toIso8601String(),
    }).eq('id', id);
  }

  /// Bulk Soft Delete
  Future<void> bulkDelete(List<String> ids, {void Function(double)? onProgress}) async {
    await _chunkedOperation(ids, (chunk) async {
       await _client.from('products')
          .update({'deleted_at': DateTime.now().toIso8601String()})
          .filter('id', 'in', chunk);
    }, onProgress: onProgress);
  }

  /// Force Delete (Permanent)
  Future<void> forceDelete(String id) async {
    // 1. Delete Dependencies
    await _client.from('product_variants').delete().eq('product_id', id);
    await _client.from('product_categories').delete().eq('product_id', id);
    await _client.from('product_reviews').delete().eq('product_id', id);
    // 2. Delete Product
    await _client.from('products').delete().eq('id', id);
  }
  
  /// Bulk Force Delete (Permanent)
  Future<void> bulkForceDelete(List<String> ids, {void Function(double)? onProgress}) async {
     await _chunkedOperation(ids, (chunk) async {
        await _client.from('product_variants').delete().filter('product_id', 'in', chunk);
        await _client.from('product_categories').delete().filter('product_id', 'in', chunk);
        await _client.from('product_reviews').delete().filter('product_id', 'in', chunk);
        await _client.from('products').delete().filter('id', 'in', chunk);
     }, onProgress: onProgress);
  }

  /// Get Deleted Products (Trash Bin)
  Future<List<Product>> getDeletedProducts({String? storeId}) async {
    var query = _client.from('products').select().not('deleted_at', 'is', null);
    
    if (storeId != null) {
      query = query.eq('store_id', storeId);
    }
    
    final response = await query.order('deleted_at', ascending: false);
    return (response as List).map((e) => Product.fromJson(e)).toList();
  }

  /// Restore Product (Auto-Rename on Conflict)
  Future<void> restore(String id) async {
    // 1. Fetch the deleted product to get its Slug and StoreId
    final productRes = await _client.from('products').select('slug, store_id').eq('id', id).single();
    final String originalSlug = productRes['slug'];
    final String storeId = productRes['store_id'];

    // 2. Check if slug conflicts with an ACTIVE product
    final conflictRes = await _client.from('products')
        .select('id')
        .eq('store_id', storeId)
        .eq('slug', originalSlug)
        .filter('deleted_at', 'is', null) // Only check active products
        .maybeSingle();

    String targetSlug = originalSlug;

    // 3. Rename if conflict
    if (conflictRes != null) {
      // Conflict found! Rename: slug-restored-TIMESTAMP
      final timestamp = DateTime.now().millisecondsSinceEpoch.toString().substring(8);
      targetSlug = '$originalSlug-restored-$timestamp';
    }

    // 4. Restore (Set deleted_at = NULL and update Slug if changed)
    await _client.from('products').update({
      'deleted_at': null,
      'slug': targetSlug,
    }).eq('id', id);
  }

  /// Bulk Restore
  Future<void> bulkRestore(List<String> ids, {void Function(double)? onProgress}) async {
    await _chunkedOperation(ids, (chunk) async {
       await _client.from('products').update({
          'deleted_at': null,
          'is_active': false, // Restore as passive
       }).filter('id', 'in', chunk);
    }, onProgress: onProgress);
  }

  Future<List<ProductVariant>> getVariants(String productId) async {
    final response = await _client
        .from('product_variants')
        .select()
        .eq('product_id', productId)
        // Also filter deleted variants if we implement soft delete for variants individually
        // For now, variants are active if product is active.
        .filter('deleted_at', 'is', null)
        .order('created_at');
        
    return (response as List).map((e) => ProductVariant.fromJson(e)).toList();
  }

  /// Regenerate SKUs for all products (Batch Mode)
  /// Returns count of updated products
  Future<int> regenerateAllSkus(String storeId) async {
    // 1. Fetch all products with category names (need category for SKU prefix)
    final response = await _client
        .from('products')
        .select('id, sku, category_id, categories!products_category_id_fkey(name)')
        .eq('store_id', storeId)
        .filter('deleted_at', 'is', null);

    final products = response as List;
    if (products.isEmpty) return 0;

    // 2. Import SkuService (dynamic import not possible in Dart, assume it's available)
    // We'll generate SKUs directly here using same logic
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final random = Random.secure();
    String generateCode([int length = 4]) {
      return List.generate(length, (_) => chars[random.nextInt(chars.length)]).join();
    }

    // Category mapping (same as SkuService)
    const categoryCodeMap = {
      'tişört': 'TSH', 't-shirt': 'TSH', 'pantolon': 'PNT', 'elbise': 'ELB',
      'gömlek': 'GMK', 'ceket': 'CKT', 'mont': 'MNT', 'ayakkabı': 'AYK',
      'çanta': 'CNT', 'aksesuar': 'AKS', 'elektronik': 'ELK', 'spor': 'SPR',
    };

    String getCatCode(String? catName) {
      if (catName == null) return 'PRD';
      final norm = catName.toLowerCase().trim();
      for (var key in categoryCodeMap.keys) {
        if (norm.contains(key)) return categoryCodeMap[key]!;
      }
      return catName.length >= 3 ? catName.substring(0, 3).toUpperCase() : 'PRD';
    }

    // 3. Generate updates
    List<Map<String, dynamic>> updates = [];
    Map<String, String> oldToNewSku = {}; // For variant SKU updates

    for (var p in products) {
      final String id = p['id'];
      final String oldSku = p['sku'] ?? '';
      final catData = p['categories'];
      final String? catName = catData is Map ? catData['name'] : null;

      final catCode = getCatCode(catName);
      final String randomPart = generateCode(4); // Generate random part once
      final String newSku = '${getCatCode(catName)}-$randomPart'; // e.g. TSH-ABCD
      
      updates.add({
        'id': id,
        'sku': newSku,
        'updated_at': DateTime.now().toIso8601String(),
      });
      oldToNewSku[oldSku] = newSku;
    }

    // 4. Update Products (Sequential Update instead of Upsert to avoid partial insert errors)
    // Upsert with partial data fails if it attempts to insert (missing not-null fields like name)
    // Since we know these IDs exist, UPDATE is the correct operation.
    int successCount = 0;
    Map<String, String> productIdToNewSku = {};
    for (var updateData in updates) {
      try {
        await _client.from('products').update({
           'sku': updateData['sku'],
           'updated_at': updateData['updated_at']
        }).eq('id', updateData['id']);
        successCount++;
        productIdToNewSku[updateData['id']] = updateData['sku']; 
      } catch (e) {
        print('Error updating SKU for product ${updateData['id']}: $e');
      }
    }

    // 5. Update Variant SKUs sequentially as well
    // Fetch all variants for these products
    final variantRes = await _client
        .from('product_variants')
        .select('id, sku, product_id, options')
        .filter('product_id', 'in', products.map((p) => p['id']).toList());

    final variants = variantRes as List;
    
    for (var v in variants) {
      final productId = v['product_id'];
      final parentSku = productIdToNewSku[productId];
      if (parentSku == null) continue;

      // Extract options for suffix
      final options = v['options'] as Map<String, dynamic>? ?? {};
      List<String> suffixParts = [];
      
      // Try to get color and size from options
      for (var entry in options.entries) {
        final key = entry.key.toLowerCase();
        final val = entry.value?.toString() ?? '';
        if (key.contains('renk') || key.contains('color')) {
          suffixParts.insert(0, val.length >= 2 ? val.substring(0, 2).toUpperCase() : val.toUpperCase());
        } else if (key.contains('beden') || key.contains('size')) {
          suffixParts.add(val.toUpperCase());
        }
      }

      String newVariantSku = suffixParts.isEmpty 
          ? '$parentSku-${_generateRandomString(3)}' // Random suffix if no options
          : '$parentSku-${suffixParts.join("-")}';

      try {
        // Use UPDATE explicitly
        await _client.from('product_variants').update({
          'sku': newVariantSku
        }).eq('id', v['id']);
      } catch (e) {
         print('Error updating variant SKU ${v['id']}: $e');
      }
    }

    return successCount;
  }
}
