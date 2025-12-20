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
  final String? categoryId;
  final String? brandId;
  final String? imageUrl;
  final List<String>? galleryUrls;
  final List<ProductVariant>? variants;
  final double? weight;
  final Map<String, dynamic>? dimensions;
  final bool isActive;
  final bool isFeatured;
  final DateTime? createdAt;
  final DateTime? updatedAt;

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
    this.brandId,
    this.imageUrl,
    this.galleryUrls,
    this.variants,
    this.weight,
    this.dimensions,
    this.isActive = true,
    this.isFeatured = false,
    this.createdAt,
    this.updatedAt,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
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
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : null,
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
      'brand_id': brandId,
      'image_url': imageUrl,
      'gallery_urls': galleryUrls,
      // Variants not usually sent back in single product update, but good for completeness generally?
      // Actually, we usually update variants separately. But let's include it if present.
      'variants': variants?.map((e) => e.toJson()).toList(),
      'weight': weight,
      'dimensions': dimensions,
      'is_active': isActive,
      'is_featured': isFeatured,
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
