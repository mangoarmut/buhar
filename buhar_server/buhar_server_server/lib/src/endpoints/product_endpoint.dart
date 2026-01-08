import 'package:serverpod/serverpod.dart';
import '../generated/protocol.dart';

class ProductEndpoint extends Endpoint {
  
  @override
  bool get requireLogin => true;

  /// Get paginated products with filtering
  Future<List<Product>> getProducts(Session session, {
    int page = 1,
    int limit = 10,
    String? search,
    int? categoryId,
    int? brandId,
    String? stockStatus,
    bool includeVariants = false,
  }) async {
    final offset = (page - 1) * limit;

    // Build Where Clause
    Expression where = Constant.bool(true);

    // 1. Soft Delete check
    where = where & Product.t.deletedAt.equals(null);

    // 2. Text Search
    if (search != null && search.isNotEmpty) {
      where = where & (Product.t.name.ilike('%$search%') | Product.t.sku.ilike('%$search%'));
    }

    // 3. Filters
    if (categoryId != null) {
      where = where & Product.t.categoryId.equals(categoryId);
    }
    
    if (brandId != null) {
      where = where & Product.t.brandId.equals(brandId); 
    }

    if (stockStatus != null) {
      if (stockStatus == 'low_stock') {
        where = where & Product.t.stockStatus.equals(StockStatus.lowStock);
      } else if (stockStatus == 'out_of_stock') {
        where = where & Product.t.stockStatus.equals(StockStatus.outOfStock);
      } else if (stockStatus == 'in_stock') {
        where = where & Product.t.stockStatus.equals(StockStatus.inStock);
      }
      // If enum values match string directly, we could use enumFromString, but manual is safer here
    }

    // Execute Query
    return await Product.db.find(
      session,
      where: (t) => where,
      offset: offset,
      limit: limit,
      orderBy: (t) => t.createdAt,
      orderDescending: true,
      include: includeVariants 
        ? Product.include(variants: ProductVariant.includeList(where: (v) => v.deletedAt.equals(null))) 
        : null,
    );
  }

  /// Get Single Product by ID
  Future<Product?> getProduct(Session session, int id) async {
    return await Product.db.findById(
      session, 
      id,
      include: Product.include(variants: ProductVariant.includeList(where: (v) => v.deletedAt.equals(null))),
    );
  }

  /// Create Product
  Future<Product> createProduct(Session session, Product product) async {
    // 1. Set Defaults
    product.createdAt = DateTime.now();
    product.updatedAt = DateTime.now();

    // 2. Insert (Transaction?)
    // Basic Insert:
    final inserted = await Product.db.insertRow(session, product);
    
    // 3. Insert Variants if present (Serverpod might not auto-insert children on parent insertRow?)
    // Usually need manual insert for relations unless cascade is set in specific ways or using Transaction.
    // For now, assume User sends Product, then Variants.
    
    return inserted;
  }

  /// Update Product
  Future<Product> updateProduct(Session session, Product product) async {
    product.updatedAt = DateTime.now();
    return await Product.db.updateRow(session, product);
  }

  /// Soft Delete Product
  Future<void> deleteProduct(Session session, int id) async {
    final product = await Product.db.findById(session, id);
    if (product != null) {
      product.deletedAt = DateTime.now();
      await Product.db.updateRow(session, product);
    }
  }

  // --- Variant Methods ---

  Future<void> createVariant(Session session, ProductVariant variant) async {
    variant.createdAt = DateTime.now();
    variant.updatedAt = DateTime.now();
    await ProductVariant.db.insertRow(session, variant);
  }

  Future<void> updateVariant(Session session, ProductVariant variant) async {
    variant.updatedAt = DateTime.now();
    await ProductVariant.db.updateRow(session, variant);
  }

  Future<void> deleteVariant(Session session, int id) async {
    final variant = await ProductVariant.db.findById(session, id);
    if (variant != null) {
      variant.deletedAt = DateTime.now();
      await ProductVariant.db.updateRow(session, variant);
    }
  }
}
