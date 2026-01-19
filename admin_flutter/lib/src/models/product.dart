class Product {
  int? id; // Mutable
  String name;
  String? description;
  double price;
  double? costPrice;
  double? comparePrice;
  int stockQuantity;
  String stockStatus;
  int? brandId;
  int? categoryId;
  String? imageUrl;
  List<String>? images;
  String? sku;
  String? slug;
  bool isActive; 
  String? seoTitle;
  String? seoDescription;
  List<String>? galleryUrls; 
  int? storeId;

  List<ProductVariant>? variants;

  Product({
    this.id,
    required this.name,
    this.description,
    required this.price,
    this.costPrice,
    this.comparePrice,
    this.stockQuantity = 0,
    this.stockStatus = 'out_of_stock',
    this.brandId,
    this.categoryId,
    this.imageUrl,
    this.images,
    this.sku,
    this.slug,
    this.isActive = true,
    this.seoTitle,
    this.seoDescription,
    this.galleryUrls,
    this.storeId,
    this.variants,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] as int?,
      name: json['name'] as String,
      description: json['description'] as String?,
      price: (json['price'] as num).toDouble(),
      costPrice: (json['cost_price'] as num?)?.toDouble(),
      comparePrice: (json['compare_price'] as num?)?.toDouble(),
      stockQuantity: json['stock_quantity'] as int? ?? 0,
      stockStatus: json['stock_status'] as String? ?? 'out_of_stock',
      brandId: json['brand_id'] as int?,
      categoryId: json['category_id'] as int?,
      sku: json['sku'] as String?,
      slug: json['slug'] as String?,
      isActive: json['is_active'] as bool? ?? true,
      seoTitle: json['seo_title'] as String?,
      seoDescription: json['seo_description'] as String?,
      galleryUrls: (json['gallery_urls'] as List?)?.map((e) => e as String).toList() ?? (json['images'] as List?)?.map((e) => e as String).toList(),
      storeId: json['store_id'] as int?,
      imageUrl: json['image_url'] as String?,
      images: (json['images'] as List?)?.map((e) => e as String).toList(),
      variants: json['variants'] != null
          ? (json['variants'] as List)
              .map((e) => ProductVariant.fromJson(e))
              .toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'description': description,
      'price': price,
      'cost_price': costPrice,
      'stock_quantity': stockQuantity,
      'stock_status': stockStatus,
      'brand_id': brandId,
      'category_id': categoryId,
      'sku': sku,
      'slug': slug,
      'is_active': isActive,
      'seo_title': seoTitle,
      'seo_description': seoDescription,
      'gallery_urls': galleryUrls,
      'store_id': storeId,
      'image_url': imageUrl,
      'images': images,
      // variants are usually separate table, but for API create/update sometimes nested
    };
  }
}

class ProductVariant {
  int? id;
  int? productId;
  String name;
  double price;
  int stockQuantity;
  String? sku;
  bool isActive;

  ProductVariant({
    this.id,
    this.productId,
    required this.name,
    required this.price,
    this.stockQuantity = 0,
    this.sku,
    this.isActive = true,
  });

  factory ProductVariant.fromJson(Map<String, dynamic> json) {
    return ProductVariant(
      id: json['id'] as int?,
      productId: json['product_id'] as int?,
      name: json['name'] as String,
      price: (json['price'] as num).toDouble(),
      stockQuantity: json['stock_quantity'] as int? ?? 0,
      sku: json['sku'] as String?,
      isActive: json['is_active'] as bool? ?? true,
    );
  }
  
  Map<String, dynamic> toJson() {
     return {
       if (id != null) 'id': id,
       if (productId != null) 'product_id': productId,
       'name': name,
       'price': price,
       'stock_quantity': stockQuantity,
       'sku': sku,
       'is_active': isActive,
     };
  }
}

class StockStatus {
   static const String inStock = 'in_stock';
   static const String lowStock = 'low_stock';
   static const String outOfStock = 'out_of_stock';
}
