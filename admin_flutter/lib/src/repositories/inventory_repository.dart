import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/inventory_item.dart';

class InventoryRepository {
  final SupabaseClient _client = Supabase.instance.client;

  /// Get inventory for a specific product across all warehouses
  Future<List<InventoryItem>> getByProduct(int productId, {int? storeId}) async { // Changed to int
    var query = _client
        .from('inventory')
        .select('*, warehouse:warehouses!inner(name, store_id)')
        .eq('product_id', productId);
        
    if (storeId != null) {
      query = query.eq('warehouse.store_id', storeId);
    }
        
    final response = await query.order('warehouse_id'); 
    return (response as List).map((e) => InventoryItem.fromJson(e)).toList();
  }

  /// Get inventory for a specific variant
  Future<List<InventoryItem>> getByVariant(int variantId, {int? storeId}) async { // Changed to int
    var query = _client
        .from('inventory')
        .select('*, warehouse:warehouses!inner(name, store_id)')
        .eq('product_variant_id', variantId);
        
    if (storeId != null) {
       query = query.eq('warehouse.store_id', storeId);
    }
        
    final response = await query;
    return (response as List).map((e) => InventoryItem.fromJson(e)).toList();
  }

  /// Update inventory quantity
  Future<void> updateStock({
    required int warehouseId, // Changed to int
    required int productId, // Changed to int
    int? variantId, // Changed to int
    required int quantity,
  }) async {
    final data = {
      'warehouse_id': warehouseId,
      'product_id': productId,
      'product_variant_id': variantId,
      'quantity': quantity,
      'updated_at': DateTime.now().toIso8601String(),
    };

    // Use simplified upsert. The unique index in DB will handle conflict.
    await _client.from('inventory').upsert(data, onConflict: 'warehouse_id,product_id,product_variant_id'); 
  }

  // --- Reports & warehouse-specific lists ---

  /// Get low stock items for a warehouse
  Future<List<InventoryItem>> getLowStock({
    required int warehouseId, // Changed to int
    int limit = 10,
    int threshold = 10,
  }) async {
    final response = await _client
        .from('inventory')
        .select('*, product:products(*), variant:product_variants(*)') 
        .eq('warehouse_id', warehouseId)
        .gt('quantity', 0)
        .lte('quantity', threshold)
        .order('quantity', ascending: true)
        .limit(limit);

    return (response as List).map((e) => InventoryItem.fromJson(e)).toList();
  }

  /// Get out of stock items for a warehouse
  Future<List<InventoryItem>> getOutOfStock({
    required String warehouseId,
    int limit = 10,
  }) async {
    final response = await _client
        .from('inventory')
        .select('*, product:products!inner(*), variant:product_variants(*)')
        .eq('warehouse_id', warehouseId)
        .lte('quantity', 0)
        .limit(limit);

    return (response as List).map((e) => InventoryItem.fromJson(e)).toList();
  }

  /// Get sufficient stock items for a warehouse
  Future<List<InventoryItem>> getSufficientStock({
    required String warehouseId,
    int limit = 10,
    int threshold = 10,
  }) async {
    final response = await _client
        .from('inventory')
        .select('*, product:products!inner(*), variant:product_variants(*)')
        .eq('warehouse_id', warehouseId)
        .gt('quantity', threshold)
        .order('quantity', ascending: false)
        .limit(limit);

    return (response as List).map((e) => InventoryItem.fromJson(e)).toList();
  }
}
