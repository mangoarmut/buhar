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
  final Map<String, String>? specifications; // NEW: Product specs key-value pairs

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
    this.specifications,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    // Handle category_ids if returned by DB view or joined query
    List<String> validCategoryIds = [];
    if (json['product_categories'] != null && json['product_categories'] is List) {
      validCategoryIds = (json['product_categories'] as List)
          .map((e) => (e['category_id'] ?? '').toString())
          .where((s) => s.isNotEmpty)
          .toList();
    } else if (json['category_ids'] != null && json['category_ids'] is List) {
      validCategoryIds = List<String>.from(json['category_ids']);
    }

    double toDouble(dynamic val) {
      if (val == null) return 0.0;
      if (val is num) return val.toDouble();
      return double.tryParse(val.toString()) ?? 0.0;
    }

    return Product(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Unknown Product',
      slug: json['slug']?.toString() ?? '',
      sku: json['sku']?.toString() ?? '',
      description: json['description']?.toString(),
      shortDescription: json['short_description']?.toString(),
      price: toDouble(json['price']),
      comparePrice: json['compare_price'] != null ? toDouble(json['compare_price']) : null,
      costPrice: json['cost_price'] != null ? toDouble(json['cost_price']) : null,
      stockQuantity: int.tryParse(json['stock_quantity']?.toString() ?? '0') ?? 0,
      stockStatus: json['stock_status']?.toString() ?? 'in_stock',
      lowStockThreshold: int.tryParse(json['low_stock_threshold']?.toString() ?? '5') ?? 5,
      categoryId: json['category_id']?.toString(),
      categoryIds: validCategoryIds,
      brandId: json['brand_id']?.toString(),
      imageUrl: (json['image_url']?.toString() ?? '').split(',').first.trim(),
      galleryUrls: json['gallery_urls'] != null && json['gallery_urls'] is List
          ? (json['gallery_urls'] as List).map((e) => e.toString()).toList() 
          : null,
      variants: json['variants'] != null && json['variants'] is List
          ? (json['variants'] as List).map((e) => ProductVariant.fromJson(e)).toList()
          : null,
      weight: json['weight'] != null ? toDouble(json['weight']) : null,
      dimensions: json['dimensions'] is Map ? json['dimensions'] as Map<String, dynamic> : null,
      isActive: json['is_active'] == true,
      isFeatured: json['is_featured'] == true,
      isNew: json['is_new'] == true,
      isBestSeller: json['is_bestseller'] == true,
      createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at'].toString()) : null,
      updatedAt: json['updated_at'] != null ? DateTime.tryParse(json['updated_at'].toString()) : null,
      seoTitle: json['seo_title']?.toString(),
      seoDescription: json['seo_description']?.toString(),
      productType: json['product_type']?.toString() ?? 'standard',
      specifications: json['specifications'] is Map 
          ? Map<String, String>.from(json['specifications'])
          : null,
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
      'specifications': specifications,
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

  Product copyWith({
    String? id,
    String? name,
    String? slug,
    String? sku,
    String? description,
    String? shortDescription,
    double? price,
    double? comparePrice,
    double? costPrice,
    int? stockQuantity,
    String? stockStatus,
    int? lowStockThreshold,
    String? categoryId,
    List<String>? categoryIds,
    String? brandId,
    String? imageUrl,
    List<String>? galleryUrls,
    List<ProductVariant>? variants,
    double? weight,
    Map<String, dynamic>? dimensions,
    bool? isActive,
    bool? isFeatured,
    bool? isNew,
    bool? isBestSeller,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? seoTitle,
    String? seoDescription,
    String? productType,
    Map<String, String>? specifications,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      slug: slug ?? this.slug,
      sku: sku ?? this.sku,
      description: description ?? this.description,
      shortDescription: shortDescription ?? this.shortDescription,
      price: price ?? this.price,
      comparePrice: comparePrice ?? this.comparePrice,
      costPrice: costPrice ?? this.costPrice,
      stockQuantity: stockQuantity ?? this.stockQuantity,
      stockStatus: stockStatus ?? this.stockStatus,
      lowStockThreshold: lowStockThreshold ?? this.lowStockThreshold,
      categoryId: categoryId ?? this.categoryId,
      categoryIds: categoryIds ?? this.categoryIds,
      brandId: brandId ?? this.brandId,
      imageUrl: imageUrl ?? this.imageUrl,
      galleryUrls: galleryUrls ?? this.galleryUrls,
      variants: variants ?? this.variants,
      weight: weight ?? this.weight,
      dimensions: dimensions ?? this.dimensions,
      isActive: isActive ?? this.isActive,
      isFeatured: isFeatured ?? this.isFeatured,
      isNew: isNew ?? this.isNew,
      isBestSeller: isBestSeller ?? this.isBestSeller,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      seoTitle: seoTitle ?? this.seoTitle,
      seoDescription: seoDescription ?? this.seoDescription,
      productType: productType ?? this.productType,
      specifications: specifications ?? this.specifications,
    );
  }
}
