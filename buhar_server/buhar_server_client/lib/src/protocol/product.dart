/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:serverpod_client/serverpod_client.dart' as _i1;
import 'stock_status.dart' as _i2;
import 'category.dart' as _i3;
import 'brand.dart' as _i4;
import 'store.dart' as _i5;
import 'product_variant.dart' as _i6;
import 'package:buhar_server_client/src/protocol/protocol.dart' as _i7;

abstract class Product implements _i1.SerializableModel {
  Product._({
    this.id,
    required this.name,
    required this.slug,
    required this.sku,
    this.description,
    this.shortDescription,
    required this.price,
    this.comparePrice,
    this.costPrice,
    int? stockQuantity,
    _i2.StockStatus? stockStatus,
    int? lowStockThreshold,
    required this.categoryId,
    this.category,
    required this.brandId,
    this.brand,
    this.imageUrl,
    this.galleryUrls,
    this.weight,
    this.dimensions,
    bool? isActive,
    bool? isFeatured,
    this.metaTitle,
    this.metaDescription,
    this.seoTitle,
    this.seoDescription,
    required this.storeId,
    this.store,
    this.variants,
    DateTime? createdAt,
    DateTime? updatedAt,
    this.deletedAt,
  }) : stockQuantity = stockQuantity ?? 0,
       stockStatus = stockStatus ?? _i2.StockStatus.inStock,
       lowStockThreshold = lowStockThreshold ?? 5,
       isActive = isActive ?? true,
       isFeatured = isFeatured ?? false,
       createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  factory Product({
    int? id,
    required String name,
    required String slug,
    required String sku,
    String? description,
    String? shortDescription,
    required double price,
    double? comparePrice,
    double? costPrice,
    int? stockQuantity,
    _i2.StockStatus? stockStatus,
    int? lowStockThreshold,
    required int categoryId,
    _i3.Category? category,
    required int brandId,
    _i4.Brand? brand,
    String? imageUrl,
    List<String>? galleryUrls,
    double? weight,
    String? dimensions,
    bool? isActive,
    bool? isFeatured,
    String? metaTitle,
    String? metaDescription,
    String? seoTitle,
    String? seoDescription,
    required int storeId,
    _i5.Store? store,
    List<_i6.ProductVariant>? variants,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
  }) = _ProductImpl;

  factory Product.fromJson(Map<String, dynamic> jsonSerialization) {
    return Product(
      id: jsonSerialization['id'] as int?,
      name: jsonSerialization['name'] as String,
      slug: jsonSerialization['slug'] as String,
      sku: jsonSerialization['sku'] as String,
      description: jsonSerialization['description'] as String?,
      shortDescription: jsonSerialization['shortDescription'] as String?,
      price: (jsonSerialization['price'] as num).toDouble(),
      comparePrice: (jsonSerialization['comparePrice'] as num?)?.toDouble(),
      costPrice: (jsonSerialization['costPrice'] as num?)?.toDouble(),
      stockQuantity: jsonSerialization['stockQuantity'] as int,
      stockStatus: _i2.StockStatus.fromJson(
        (jsonSerialization['stockStatus'] as String),
      ),
      lowStockThreshold: jsonSerialization['lowStockThreshold'] as int,
      categoryId: jsonSerialization['categoryId'] as int,
      category: jsonSerialization['category'] == null
          ? null
          : _i7.Protocol().deserialize<_i3.Category>(
              jsonSerialization['category'],
            ),
      brandId: jsonSerialization['brandId'] as int,
      brand: jsonSerialization['brand'] == null
          ? null
          : _i7.Protocol().deserialize<_i4.Brand>(jsonSerialization['brand']),
      imageUrl: jsonSerialization['imageUrl'] as String?,
      galleryUrls: jsonSerialization['galleryUrls'] == null
          ? null
          : _i7.Protocol().deserialize<List<String>>(
              jsonSerialization['galleryUrls'],
            ),
      weight: (jsonSerialization['weight'] as num?)?.toDouble(),
      dimensions: jsonSerialization['dimensions'] as String?,
      isActive: jsonSerialization['isActive'] as bool,
      isFeatured: jsonSerialization['isFeatured'] as bool,
      metaTitle: jsonSerialization['metaTitle'] as String?,
      metaDescription: jsonSerialization['metaDescription'] as String?,
      seoTitle: jsonSerialization['seoTitle'] as String?,
      seoDescription: jsonSerialization['seoDescription'] as String?,
      storeId: jsonSerialization['storeId'] as int,
      store: jsonSerialization['store'] == null
          ? null
          : _i7.Protocol().deserialize<_i5.Store>(jsonSerialization['store']),
      variants: jsonSerialization['variants'] == null
          ? null
          : _i7.Protocol().deserialize<List<_i6.ProductVariant>>(
              jsonSerialization['variants'],
            ),
      createdAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
      updatedAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['updatedAt'],
      ),
      deletedAt: jsonSerialization['deletedAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(jsonSerialization['deletedAt']),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String name;

  String slug;

  String sku;

  String? description;

  String? shortDescription;

  double price;

  double? comparePrice;

  double? costPrice;

  int stockQuantity;

  _i2.StockStatus stockStatus;

  int lowStockThreshold;

  int categoryId;

  _i3.Category? category;

  int brandId;

  _i4.Brand? brand;

  String? imageUrl;

  List<String>? galleryUrls;

  double? weight;

  String? dimensions;

  bool isActive;

  bool isFeatured;

  String? metaTitle;

  String? metaDescription;

  String? seoTitle;

  String? seoDescription;

  int storeId;

  _i5.Store? store;

  List<_i6.ProductVariant>? variants;

  DateTime createdAt;

  DateTime updatedAt;

  DateTime? deletedAt;

  /// Returns a shallow copy of this [Product]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  Product copyWith({
    int? id,
    String? name,
    String? slug,
    String? sku,
    String? description,
    String? shortDescription,
    double? price,
    double? comparePrice,
    double? costPrice,
    int? stockQuantity,
    _i2.StockStatus? stockStatus,
    int? lowStockThreshold,
    int? categoryId,
    _i3.Category? category,
    int? brandId,
    _i4.Brand? brand,
    String? imageUrl,
    List<String>? galleryUrls,
    double? weight,
    String? dimensions,
    bool? isActive,
    bool? isFeatured,
    String? metaTitle,
    String? metaDescription,
    String? seoTitle,
    String? seoDescription,
    int? storeId,
    _i5.Store? store,
    List<_i6.ProductVariant>? variants,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'Product',
      if (id != null) 'id': id,
      'name': name,
      'slug': slug,
      'sku': sku,
      if (description != null) 'description': description,
      if (shortDescription != null) 'shortDescription': shortDescription,
      'price': price,
      if (comparePrice != null) 'comparePrice': comparePrice,
      if (costPrice != null) 'costPrice': costPrice,
      'stockQuantity': stockQuantity,
      'stockStatus': stockStatus.toJson(),
      'lowStockThreshold': lowStockThreshold,
      'categoryId': categoryId,
      if (category != null) 'category': category?.toJson(),
      'brandId': brandId,
      if (brand != null) 'brand': brand?.toJson(),
      if (imageUrl != null) 'imageUrl': imageUrl,
      if (galleryUrls != null) 'galleryUrls': galleryUrls?.toJson(),
      if (weight != null) 'weight': weight,
      if (dimensions != null) 'dimensions': dimensions,
      'isActive': isActive,
      'isFeatured': isFeatured,
      if (metaTitle != null) 'metaTitle': metaTitle,
      if (metaDescription != null) 'metaDescription': metaDescription,
      if (seoTitle != null) 'seoTitle': seoTitle,
      if (seoDescription != null) 'seoDescription': seoDescription,
      'storeId': storeId,
      if (store != null) 'store': store?.toJson(),
      if (variants != null)
        'variants': variants?.toJson(valueToJson: (v) => v.toJson()),
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
      if (deletedAt != null) 'deletedAt': deletedAt?.toJson(),
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ProductImpl extends Product {
  _ProductImpl({
    int? id,
    required String name,
    required String slug,
    required String sku,
    String? description,
    String? shortDescription,
    required double price,
    double? comparePrice,
    double? costPrice,
    int? stockQuantity,
    _i2.StockStatus? stockStatus,
    int? lowStockThreshold,
    required int categoryId,
    _i3.Category? category,
    required int brandId,
    _i4.Brand? brand,
    String? imageUrl,
    List<String>? galleryUrls,
    double? weight,
    String? dimensions,
    bool? isActive,
    bool? isFeatured,
    String? metaTitle,
    String? metaDescription,
    String? seoTitle,
    String? seoDescription,
    required int storeId,
    _i5.Store? store,
    List<_i6.ProductVariant>? variants,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
  }) : super._(
         id: id,
         name: name,
         slug: slug,
         sku: sku,
         description: description,
         shortDescription: shortDescription,
         price: price,
         comparePrice: comparePrice,
         costPrice: costPrice,
         stockQuantity: stockQuantity,
         stockStatus: stockStatus,
         lowStockThreshold: lowStockThreshold,
         categoryId: categoryId,
         category: category,
         brandId: brandId,
         brand: brand,
         imageUrl: imageUrl,
         galleryUrls: galleryUrls,
         weight: weight,
         dimensions: dimensions,
         isActive: isActive,
         isFeatured: isFeatured,
         metaTitle: metaTitle,
         metaDescription: metaDescription,
         seoTitle: seoTitle,
         seoDescription: seoDescription,
         storeId: storeId,
         store: store,
         variants: variants,
         createdAt: createdAt,
         updatedAt: updatedAt,
         deletedAt: deletedAt,
       );

  /// Returns a shallow copy of this [Product]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  Product copyWith({
    Object? id = _Undefined,
    String? name,
    String? slug,
    String? sku,
    Object? description = _Undefined,
    Object? shortDescription = _Undefined,
    double? price,
    Object? comparePrice = _Undefined,
    Object? costPrice = _Undefined,
    int? stockQuantity,
    _i2.StockStatus? stockStatus,
    int? lowStockThreshold,
    int? categoryId,
    Object? category = _Undefined,
    int? brandId,
    Object? brand = _Undefined,
    Object? imageUrl = _Undefined,
    Object? galleryUrls = _Undefined,
    Object? weight = _Undefined,
    Object? dimensions = _Undefined,
    bool? isActive,
    bool? isFeatured,
    Object? metaTitle = _Undefined,
    Object? metaDescription = _Undefined,
    Object? seoTitle = _Undefined,
    Object? seoDescription = _Undefined,
    int? storeId,
    Object? store = _Undefined,
    Object? variants = _Undefined,
    DateTime? createdAt,
    DateTime? updatedAt,
    Object? deletedAt = _Undefined,
  }) {
    return Product(
      id: id is int? ? id : this.id,
      name: name ?? this.name,
      slug: slug ?? this.slug,
      sku: sku ?? this.sku,
      description: description is String? ? description : this.description,
      shortDescription: shortDescription is String?
          ? shortDescription
          : this.shortDescription,
      price: price ?? this.price,
      comparePrice: comparePrice is double? ? comparePrice : this.comparePrice,
      costPrice: costPrice is double? ? costPrice : this.costPrice,
      stockQuantity: stockQuantity ?? this.stockQuantity,
      stockStatus: stockStatus ?? this.stockStatus,
      lowStockThreshold: lowStockThreshold ?? this.lowStockThreshold,
      categoryId: categoryId ?? this.categoryId,
      category: category is _i3.Category?
          ? category
          : this.category?.copyWith(),
      brandId: brandId ?? this.brandId,
      brand: brand is _i4.Brand? ? brand : this.brand?.copyWith(),
      imageUrl: imageUrl is String? ? imageUrl : this.imageUrl,
      galleryUrls: galleryUrls is List<String>?
          ? galleryUrls
          : this.galleryUrls?.map((e0) => e0).toList(),
      weight: weight is double? ? weight : this.weight,
      dimensions: dimensions is String? ? dimensions : this.dimensions,
      isActive: isActive ?? this.isActive,
      isFeatured: isFeatured ?? this.isFeatured,
      metaTitle: metaTitle is String? ? metaTitle : this.metaTitle,
      metaDescription: metaDescription is String?
          ? metaDescription
          : this.metaDescription,
      seoTitle: seoTitle is String? ? seoTitle : this.seoTitle,
      seoDescription: seoDescription is String?
          ? seoDescription
          : this.seoDescription,
      storeId: storeId ?? this.storeId,
      store: store is _i5.Store? ? store : this.store?.copyWith(),
      variants: variants is List<_i6.ProductVariant>?
          ? variants
          : this.variants?.map((e0) => e0.copyWith()).toList(),
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt is DateTime? ? deletedAt : this.deletedAt,
    );
  }
}
