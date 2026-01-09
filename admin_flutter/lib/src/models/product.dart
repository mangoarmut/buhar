class Product {
  final int? id;
  final String name;
  final String? description;
  final double price;
  final double? costPrice;
  final double? comparePrice;
  final int stockQuantity;
  String stockStatus;
  final int? brandId;
  final int? categoryId;
  final String? imageUrl;
  final List<String>? images;
  final List<ProductVariant>? variants;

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
      'image_url': imageUrl,
      'images': images,
      // variants are usually separate table, but for API create/update sometimes nested
    };
  }
}

class ProductVariant {
  final int? id;
  final int? productId;
  final String name;
  final double price;
  final int stockQuantity;
  final String? sku;

  ProductVariant({
    this.id,
    this.productId,
    required this.name,
    required this.price,
    this.stockQuantity = 0,
    this.sku,
  });

  factory ProductVariant.fromJson(Map<String, dynamic> json) {
    return ProductVariant(
      id: json['id'] as int?,
      productId: json['product_id'] as int?,
      name: json['name'] as String,
      price: (json['price'] as num).toDouble(),
      stockQuantity: json['stock_quantity'] as int? ?? 0,
      sku: json['sku'] as String?,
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
     };
  }
}

class StockStatus {
   static const String inStock = 'in_stock';
   static const String lowStock = 'low_stock';
   static const String outOfStock = 'out_of_stock';
}
