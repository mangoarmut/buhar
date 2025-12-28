class ProductVariant {
  final String id;
  final String productId;
  final String name;
  final String sku;
  final double? price;
  int stockQuantity;
  final String stockStatus;
  final Map<String, dynamic>? options;
  final String? imageUrl;
  final bool isActive;
  final int sortOrder;

  ProductVariant({
    required this.id,
    required this.productId,
    required this.name,
    required this.sku,
    this.price,
    this.stockQuantity = 0,
    this.stockStatus = 'in_stock',
    this.options,
    this.imageUrl,
    this.isActive = true,
    this.sortOrder = 0,
  });

  factory ProductVariant.fromJson(Map<String, dynamic> json) {
    return ProductVariant(
      id: json['id']?.toString() ?? '',
      productId: json['product_id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Variant',
      sku: json['sku']?.toString() ?? '',
      price: json['price'] != null ? (json['price'] as num).toDouble() : null,
      stockQuantity: int.tryParse(json['stock_quantity']?.toString() ?? '0') ?? 0,
      stockStatus: json['stock_status']?.toString() ?? 'in_stock',
      options: json['options'] is Map ? json['options'] as Map<String, dynamic> : null,
      imageUrl: json['image_url']?.toString(),
      isActive: json['is_active'] == true,
      sortOrder: int.tryParse(json['sort_order']?.toString() ?? '0') ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'product_id': productId,
      'name': name,
      'sku': sku,
      'price': price,
      'stock_quantity': stockQuantity,
      'stock_status': stockStatus,
      'options': options,
      'image_url': imageUrl,
      'is_active': isActive,
      'sort_order': sortOrder,
    };
  }

  // NEW: copyWith for inline editing
  ProductVariant copyWith({
    String? id,
    String? productId,
    String? name,
    String? sku,
    double? price,
    int? stockQuantity,
    String? stockStatus,
    Map<String, dynamic>? options,
    String? imageUrl,
    bool? isActive,
    int? sortOrder,
  }) {
    return ProductVariant(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      name: name ?? this.name,
      sku: sku ?? this.sku,
      price: price ?? this.price,
      stockQuantity: stockQuantity ?? this.stockQuantity,
      stockStatus: stockStatus ?? this.stockStatus,
      options: options ?? this.options,
      imageUrl: imageUrl ?? this.imageUrl,
      isActive: isActive ?? this.isActive,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }
}
