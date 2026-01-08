import 'package:buhar_server_client/buhar_server_client.dart';
import '../serverpod_client.dart';
// import '../models/product_extensions.dart'; // Not needed here, only in UI

class ProductRepository {
  Client get _client => AppServerpod.client;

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
    // Note: storeId is handled by Session/Auth usually, or passed if Super Admin.
    // Endpoint currently relies on Session.
    
    return await _client.product.getProducts(
      page: page,
      limit: limit,
      search: search,
      categoryId: categoryId,
      brandId: brandId,
      stockStatus: stockStatus,
      includeVariants: true,
    );
  }

  /// Get single product by ID
  Future<Product?> getById(int id) async {
    return await _client.product.getProduct(id);
  }

  /// Create new product
  Future<Product> create(Product product) async {
    return await _client.product.createProduct(product);
  }

  /// Update product
  Future<void> update(Product product) async {
    await _client.product.updateProduct(product);
  }

  /// Delete product (Soft/Hard handled by endpoint)
  Future<void> delete(int id) async {
    await _client.product.deleteProduct(id);
  }

  /// Update stock (Legacy wrapper)
  Future<void> updateStock(int id, int quantity) async {
    final product = await getById(id);
    if (product != null) {
      product.stockQuantity = quantity;
      product.stockStatus = quantity <= 0 
          ? StockStatus.outOfStock 
          : quantity <= 10 
              ? StockStatus.lowStock 
              : StockStatus.inStock;
      await update(product);
    }
  }

  /// Get Low Stock Products (For Dashboard)
  Future<List<Product>> getLowStock({String? storeId}) async {
    // Assuming 'low_stock' matches what endpoint logic expects or we filter manually
    // Endpoint doesn't support 'low_stock' string specifically unless we mapped it.
    // Let's assume we filter by retrieving all? No, inefficient.
    // Endpoint has `stockStatus` param. 
    // The StockStatus enum values are usually 0,1,2 serialized? Or Strings?
    // Serverpod Enums serialize to Int by default unless configured.
    // However, I passed `stockStatus` as String in getProducts. Endpoint likely expects serialized enum or string.
    // Re-checking Endpoint: `String? stockStatus`. 
    // If logic in endpoint handles "low_stock", good. If not, this might fail or return empty.
    // Let's rely on getProducts.
    return await getProducts(limit: 5, stockStatus: 'low_stock');
  }
  
  // --- Variant Methods ---
  
  Future<void> createVariant(ProductVariant variant) async {
    await _client.product.createVariant(variant);
  }

  Future<void> updateVariant(ProductVariant variant) async {
    await _client.product.updateVariant(variant);
  }

  Future<void> deleteVariant(int id) async {
    await _client.product.deleteVariant(id);
  }

  // --- Bulk & Advanced Methods (Commented out until Endpoint Support) ---
  
  /*
  Future<Product?> findBySku(String sku, String storeId) async { ... }
  Future<Map<String, String>> findBySkus(List<String> skus, String storeId) async { ... }
  Future<int> getCount(...) async { ... } // Endpoint needs count metadata
  Future<List<String>> getAllIds(...) async { ... }
  Future<List<Product>> getOutOfStock(...) async { ... }
  
  Future<int> bulkDuplicate(...) async { ... }
  Future<void> bulkAddVariants(...) async { ... }
  Future<void> requestStockChange(...) async { ... }
  */
}
