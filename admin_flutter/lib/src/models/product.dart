import 'product_variant.dart';

class Product {
  final String id;
  final String name;
  final String slug;
  final String sku;
  final String? description;
  final String? shortDescription;
  final double price;
  final double? comparePrice;
  final double? costPrice;
  final int stockQuantity;
  final String stockStatus;
  final int lowStockThreshold;
  final String? categoryId; // Legacy single category (Primary)
  final List<String> categoryIds; // New Multi-Category support
  final String? brandId;
  final String? imageUrl;
  final List<String>? galleryUrls;
  final List<ProductVariant>? variants;
  final double? weight;
  final Map<String, dynamic>? dimensions;
  final bool isActive;
  final bool isFeatured;
  final bool isNew;
  final bool isBestSeller;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? seoTitle;
  final String? seoDescription;
  final String productType; // 'standard', 'salt', 'disposable'

  Product({
    required this.id,
    required this.name,
    required this.slug,
    required this.sku,
    this.description,
    this.shortDescription,
    required this.price,
    this.comparePrice,
    this.costPrice,
    this.stockQuantity = 0,
    this.stockStatus = 'in_stock',
    this.lowStockThreshold = 5,
    this.categoryId,
    this.categoryIds = const [],
    this.brandId,
    this.imageUrl,
    this.galleryUrls,
    this.variants,
    this.weight,
    this.dimensions,
    this.isActive = true,
    this.isFeatured = false,
    this.isNew = false,
    this.isBestSeller = false,
    this.createdAt,
    this.updatedAt,
    this.seoTitle,
    this.seoDescription,
    this.productType = 'standard',
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    // Handle category_ids if returned by DB view or joined query
    // If not present, fallback to empty list or single category_id
    // Handle nested product_categories (Many-to-Many via pivot)
    List<String> validCategoryIds = [];
    if (json['product_categories'] != null) {
      final list = json['product_categories'] as List;
      validCategoryIds = list.map((e) => (e['category_id'] ?? '').toString()).where((s) => s.isNotEmpty).toList();
    } else if (json['category_ids'] != null) {
       // Fallback for View or other sources
      validCategoryIds = List<String>.from(json['category_ids']);
    }

    return Product(
      id: json['id'] as String,
      name: json['name'] as String,
      slug: json['slug'] as String,
      sku: json['sku'] as String,
      description: json['description'] as String?,
      shortDescription: json['short_description'] as String?,
      price: (json['price'] as num).toDouble(),
      comparePrice: json['compare_price'] != null ? (json['compare_price'] as num).toDouble() : null,
      costPrice: json['cost_price'] != null ? (json['cost_price'] as num).toDouble() : null,
      stockQuantity: json['stock_quantity'] as int? ?? 0,
      stockStatus: json['stock_status'] as String? ?? 'in_stock',
      lowStockThreshold: json['low_stock_threshold'] as int? ?? 5,
      categoryId: json['category_id'] as String?,
      categoryIds: validCategoryIds,
      brandId: json['brand_id'] as String?,
      imageUrl: json['image_url'] as String?,
      galleryUrls: json['gallery_urls'] != null 
          ? List<String>.from(json['gallery_urls']) 
          : null,
      variants: json['variants'] != null
          ? (json['variants'] as List).map((e) => ProductVariant.fromJson(e)).toList()
          : null,
      weight: json['weight'] != null ? (json['weight'] as num).toDouble() : null,
      dimensions: json['dimensions'] as Map<String, dynamic>?,
      isActive: json['is_active'] as bool? ?? true,
      isFeatured: json['is_featured'] as bool? ?? false,
      isNew: json['is_new'] as bool? ?? false,
      isBestSeller: json['is_bestseller'] as bool? ?? false,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : null,
      seoTitle: json['seo_title'] as String?,
      seoDescription: json['seo_description'] as String?,
      productType: json['product_type'] as String? ?? 'standard',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'slug': slug,
      'sku': sku,
      'description': description,
      'short_description': shortDescription,
      'price': price,
      'compare_price': comparePrice,
      'cost_price': costPrice,
      'stock_quantity': stockQuantity,
      'stock_status': stockStatus,
      'low_stock_threshold': lowStockThreshold,
      'category_id': categoryId,
      // Note: category_ids is not a column in products table usually, 
      // it should be handled via separate insert to product_categories table.
      // But we keep it in model for internal state.
      'brand_id': brandId,
      'image_url': imageUrl,
      'gallery_urls': galleryUrls,
      'variants': variants?.map((e) => e.toJson()).toList(),
      'weight': weight,
      'dimensions': dimensions,
      'is_active': isActive,
      'is_featured': isFeatured,
      'is_new': isNew,
      'is_bestseller': isBestSeller,
      'seo_title': seoTitle,
      'seo_description': seoDescription,
      'product_type': productType,
    };
  }

  // Helper getters
  bool get isLowStock => stockQuantity <= lowStockThreshold;
  bool get isOutOfStock => stockQuantity <= 0 || stockStatus == 'out_of_stock';
  double? get discountPercentage {
    if (comparePrice != null && comparePrice! > price) {
      return ((comparePrice! - price) / comparePrice! * 100);
    }
    return null;
  }
}
