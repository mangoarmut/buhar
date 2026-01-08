/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: unnecessary_null_comparison

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:serverpod/serverpod.dart' as _i1;
import 'stock_status.dart' as _i2;
import 'category.dart' as _i3;
import 'brand.dart' as _i4;
import 'store.dart' as _i5;
import 'product_variant.dart' as _i6;
import 'package:buhar_server_server/src/generated/protocol.dart' as _i7;

abstract class Product
    implements _i1.TableRow<int?>, _i1.ProtocolSerialization {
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

  static final t = ProductTable();

  static const db = ProductRepository._();

  @override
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

  @override
  _i1.Table<int?> get table => t;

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
  Map<String, dynamic> toJsonForProtocol() {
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
      if (category != null) 'category': category?.toJsonForProtocol(),
      'brandId': brandId,
      if (brand != null) 'brand': brand?.toJsonForProtocol(),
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
      if (store != null) 'store': store?.toJsonForProtocol(),
      if (variants != null)
        'variants': variants?.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
      if (deletedAt != null) 'deletedAt': deletedAt?.toJson(),
    };
  }

  static ProductInclude include({
    _i3.CategoryInclude? category,
    _i4.BrandInclude? brand,
    _i5.StoreInclude? store,
    _i6.ProductVariantIncludeList? variants,
  }) {
    return ProductInclude._(
      category: category,
      brand: brand,
      store: store,
      variants: variants,
    );
  }

  static ProductIncludeList includeList({
    _i1.WhereExpressionBuilder<ProductTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<ProductTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<ProductTable>? orderByList,
    ProductInclude? include,
  }) {
    return ProductIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Product.t),
      orderDescending: orderDescending,
      orderByList: orderByList?.call(Product.t),
      include: include,
    );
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

class ProductUpdateTable extends _i1.UpdateTable<ProductTable> {
  ProductUpdateTable(super.table);

  _i1.ColumnValue<String, String> name(String value) => _i1.ColumnValue(
    table.name,
    value,
  );

  _i1.ColumnValue<String, String> slug(String value) => _i1.ColumnValue(
    table.slug,
    value,
  );

  _i1.ColumnValue<String, String> sku(String value) => _i1.ColumnValue(
    table.sku,
    value,
  );

  _i1.ColumnValue<String, String> description(String? value) => _i1.ColumnValue(
    table.description,
    value,
  );

  _i1.ColumnValue<String, String> shortDescription(String? value) =>
      _i1.ColumnValue(
        table.shortDescription,
        value,
      );

  _i1.ColumnValue<double, double> price(double value) => _i1.ColumnValue(
    table.price,
    value,
  );

  _i1.ColumnValue<double, double> comparePrice(double? value) =>
      _i1.ColumnValue(
        table.comparePrice,
        value,
      );

  _i1.ColumnValue<double, double> costPrice(double? value) => _i1.ColumnValue(
    table.costPrice,
    value,
  );

  _i1.ColumnValue<int, int> stockQuantity(int value) => _i1.ColumnValue(
    table.stockQuantity,
    value,
  );

  _i1.ColumnValue<_i2.StockStatus, _i2.StockStatus> stockStatus(
    _i2.StockStatus value,
  ) => _i1.ColumnValue(
    table.stockStatus,
    value,
  );

  _i1.ColumnValue<int, int> lowStockThreshold(int value) => _i1.ColumnValue(
    table.lowStockThreshold,
    value,
  );

  _i1.ColumnValue<int, int> categoryId(int value) => _i1.ColumnValue(
    table.categoryId,
    value,
  );

  _i1.ColumnValue<int, int> brandId(int value) => _i1.ColumnValue(
    table.brandId,
    value,
  );

  _i1.ColumnValue<String, String> imageUrl(String? value) => _i1.ColumnValue(
    table.imageUrl,
    value,
  );

  _i1.ColumnValue<List<String>, List<String>> galleryUrls(
    List<String>? value,
  ) => _i1.ColumnValue(
    table.galleryUrls,
    value,
  );

  _i1.ColumnValue<double, double> weight(double? value) => _i1.ColumnValue(
    table.weight,
    value,
  );

  _i1.ColumnValue<String, String> dimensions(String? value) => _i1.ColumnValue(
    table.dimensions,
    value,
  );

  _i1.ColumnValue<bool, bool> isActive(bool value) => _i1.ColumnValue(
    table.isActive,
    value,
  );

  _i1.ColumnValue<bool, bool> isFeatured(bool value) => _i1.ColumnValue(
    table.isFeatured,
    value,
  );

  _i1.ColumnValue<String, String> metaTitle(String? value) => _i1.ColumnValue(
    table.metaTitle,
    value,
  );

  _i1.ColumnValue<String, String> metaDescription(String? value) =>
      _i1.ColumnValue(
        table.metaDescription,
        value,
      );

  _i1.ColumnValue<String, String> seoTitle(String? value) => _i1.ColumnValue(
    table.seoTitle,
    value,
  );

  _i1.ColumnValue<String, String> seoDescription(String? value) =>
      _i1.ColumnValue(
        table.seoDescription,
        value,
      );

  _i1.ColumnValue<int, int> storeId(int value) => _i1.ColumnValue(
    table.storeId,
    value,
  );

  _i1.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _i1.ColumnValue(
        table.createdAt,
        value,
      );

  _i1.ColumnValue<DateTime, DateTime> updatedAt(DateTime value) =>
      _i1.ColumnValue(
        table.updatedAt,
        value,
      );

  _i1.ColumnValue<DateTime, DateTime> deletedAt(DateTime? value) =>
      _i1.ColumnValue(
        table.deletedAt,
        value,
      );
}

class ProductTable extends _i1.Table<int?> {
  ProductTable({super.tableRelation}) : super(tableName: 'products') {
    updateTable = ProductUpdateTable(this);
    name = _i1.ColumnString(
      'name',
      this,
    );
    slug = _i1.ColumnString(
      'slug',
      this,
    );
    sku = _i1.ColumnString(
      'sku',
      this,
    );
    description = _i1.ColumnString(
      'description',
      this,
    );
    shortDescription = _i1.ColumnString(
      'shortDescription',
      this,
    );
    price = _i1.ColumnDouble(
      'price',
      this,
    );
    comparePrice = _i1.ColumnDouble(
      'comparePrice',
      this,
    );
    costPrice = _i1.ColumnDouble(
      'costPrice',
      this,
    );
    stockQuantity = _i1.ColumnInt(
      'stockQuantity',
      this,
      hasDefault: true,
    );
    stockStatus = _i1.ColumnEnum(
      'stockStatus',
      this,
      _i1.EnumSerialization.byName,
      hasDefault: true,
    );
    lowStockThreshold = _i1.ColumnInt(
      'lowStockThreshold',
      this,
      hasDefault: true,
    );
    categoryId = _i1.ColumnInt(
      'categoryId',
      this,
    );
    brandId = _i1.ColumnInt(
      'brandId',
      this,
    );
    imageUrl = _i1.ColumnString(
      'imageUrl',
      this,
    );
    galleryUrls = _i1.ColumnSerializable<List<String>>(
      'galleryUrls',
      this,
    );
    weight = _i1.ColumnDouble(
      'weight',
      this,
    );
    dimensions = _i1.ColumnString(
      'dimensions',
      this,
    );
    isActive = _i1.ColumnBool(
      'isActive',
      this,
      hasDefault: true,
    );
    isFeatured = _i1.ColumnBool(
      'isFeatured',
      this,
      hasDefault: true,
    );
    metaTitle = _i1.ColumnString(
      'metaTitle',
      this,
    );
    metaDescription = _i1.ColumnString(
      'metaDescription',
      this,
    );
    seoTitle = _i1.ColumnString(
      'seoTitle',
      this,
    );
    seoDescription = _i1.ColumnString(
      'seoDescription',
      this,
    );
    storeId = _i1.ColumnInt(
      'storeId',
      this,
    );
    createdAt = _i1.ColumnDateTime(
      'createdAt',
      this,
      hasDefault: true,
    );
    updatedAt = _i1.ColumnDateTime(
      'updatedAt',
      this,
      hasDefault: true,
    );
    deletedAt = _i1.ColumnDateTime(
      'deletedAt',
      this,
    );
  }

  late final ProductUpdateTable updateTable;

  late final _i1.ColumnString name;

  late final _i1.ColumnString slug;

  late final _i1.ColumnString sku;

  late final _i1.ColumnString description;

  late final _i1.ColumnString shortDescription;

  late final _i1.ColumnDouble price;

  late final _i1.ColumnDouble comparePrice;

  late final _i1.ColumnDouble costPrice;

  late final _i1.ColumnInt stockQuantity;

  late final _i1.ColumnEnum<_i2.StockStatus> stockStatus;

  late final _i1.ColumnInt lowStockThreshold;

  late final _i1.ColumnInt categoryId;

  _i3.CategoryTable? _category;

  late final _i1.ColumnInt brandId;

  _i4.BrandTable? _brand;

  late final _i1.ColumnString imageUrl;

  late final _i1.ColumnSerializable<List<String>> galleryUrls;

  late final _i1.ColumnDouble weight;

  late final _i1.ColumnString dimensions;

  late final _i1.ColumnBool isActive;

  late final _i1.ColumnBool isFeatured;

  late final _i1.ColumnString metaTitle;

  late final _i1.ColumnString metaDescription;

  late final _i1.ColumnString seoTitle;

  late final _i1.ColumnString seoDescription;

  late final _i1.ColumnInt storeId;

  _i5.StoreTable? _store;

  _i6.ProductVariantTable? ___variants;

  _i1.ManyRelation<_i6.ProductVariantTable>? _variants;

  late final _i1.ColumnDateTime createdAt;

  late final _i1.ColumnDateTime updatedAt;

  late final _i1.ColumnDateTime deletedAt;

  _i3.CategoryTable get category {
    if (_category != null) return _category!;
    _category = _i1.createRelationTable(
      relationFieldName: 'category',
      field: Product.t.categoryId,
      foreignField: _i3.Category.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _i3.CategoryTable(tableRelation: foreignTableRelation),
    );
    return _category!;
  }

  _i4.BrandTable get brand {
    if (_brand != null) return _brand!;
    _brand = _i1.createRelationTable(
      relationFieldName: 'brand',
      field: Product.t.brandId,
      foreignField: _i4.Brand.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _i4.BrandTable(tableRelation: foreignTableRelation),
    );
    return _brand!;
  }

  _i5.StoreTable get store {
    if (_store != null) return _store!;
    _store = _i1.createRelationTable(
      relationFieldName: 'store',
      field: Product.t.storeId,
      foreignField: _i5.Store.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _i5.StoreTable(tableRelation: foreignTableRelation),
    );
    return _store!;
  }

  _i6.ProductVariantTable get __variants {
    if (___variants != null) return ___variants!;
    ___variants = _i1.createRelationTable(
      relationFieldName: '__variants',
      field: Product.t.id,
      foreignField: _i6.ProductVariant.t.$_productsVariantsProductsId,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _i6.ProductVariantTable(tableRelation: foreignTableRelation),
    );
    return ___variants!;
  }

  _i1.ManyRelation<_i6.ProductVariantTable> get variants {
    if (_variants != null) return _variants!;
    var relationTable = _i1.createRelationTable(
      relationFieldName: 'variants',
      field: Product.t.id,
      foreignField: _i6.ProductVariant.t.$_productsVariantsProductsId,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _i6.ProductVariantTable(tableRelation: foreignTableRelation),
    );
    _variants = _i1.ManyRelation<_i6.ProductVariantTable>(
      tableWithRelations: relationTable,
      table: _i6.ProductVariantTable(
        tableRelation: relationTable.tableRelation!.lastRelation,
      ),
    );
    return _variants!;
  }

  @override
  List<_i1.Column> get columns => [
    id,
    name,
    slug,
    sku,
    description,
    shortDescription,
    price,
    comparePrice,
    costPrice,
    stockQuantity,
    stockStatus,
    lowStockThreshold,
    categoryId,
    brandId,
    imageUrl,
    galleryUrls,
    weight,
    dimensions,
    isActive,
    isFeatured,
    metaTitle,
    metaDescription,
    seoTitle,
    seoDescription,
    storeId,
    createdAt,
    updatedAt,
    deletedAt,
  ];

  @override
  _i1.Table? getRelationTable(String relationField) {
    if (relationField == 'category') {
      return category;
    }
    if (relationField == 'brand') {
      return brand;
    }
    if (relationField == 'store') {
      return store;
    }
    if (relationField == 'variants') {
      return __variants;
    }
    return null;
  }
}

class ProductInclude extends _i1.IncludeObject {
  ProductInclude._({
    _i3.CategoryInclude? category,
    _i4.BrandInclude? brand,
    _i5.StoreInclude? store,
    _i6.ProductVariantIncludeList? variants,
  }) {
    _category = category;
    _brand = brand;
    _store = store;
    _variants = variants;
  }

  _i3.CategoryInclude? _category;

  _i4.BrandInclude? _brand;

  _i5.StoreInclude? _store;

  _i6.ProductVariantIncludeList? _variants;

  @override
  Map<String, _i1.Include?> get includes => {
    'category': _category,
    'brand': _brand,
    'store': _store,
    'variants': _variants,
  };

  @override
  _i1.Table<int?> get table => Product.t;
}

class ProductIncludeList extends _i1.IncludeList {
  ProductIncludeList._({
    _i1.WhereExpressionBuilder<ProductTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderDescending,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(Product.t);
  }

  @override
  Map<String, _i1.Include?> get includes => include?.includes ?? {};

  @override
  _i1.Table<int?> get table => Product.t;
}

class ProductRepository {
  const ProductRepository._();

  final attach = const ProductAttachRepository._();

  final attachRow = const ProductAttachRowRepository._();

  final detach = const ProductDetachRepository._();

  final detachRow = const ProductDetachRowRepository._();

  /// Returns a list of [Product]s matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// ```dart
  /// var persons = await Persons.db.find(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// );
  /// ```
  Future<List<Product>> find(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<ProductTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<ProductTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<ProductTable>? orderByList,
    _i1.Transaction? transaction,
    ProductInclude? include,
  }) async {
    return session.db.find<Product>(
      where: where?.call(Product.t),
      orderBy: orderBy?.call(Product.t),
      orderByList: orderByList?.call(Product.t),
      orderDescending: orderDescending,
      limit: limit,
      offset: offset,
      transaction: transaction,
      include: include,
    );
  }

  /// Returns the first matching [Product] matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// [offset] defines how many items to skip, after which the next one will be picked.
  ///
  /// ```dart
  /// var youngestPerson = await Persons.db.findFirstRow(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.age,
  /// );
  /// ```
  Future<Product?> findFirstRow(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<ProductTable>? where,
    int? offset,
    _i1.OrderByBuilder<ProductTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<ProductTable>? orderByList,
    _i1.Transaction? transaction,
    ProductInclude? include,
  }) async {
    return session.db.findFirstRow<Product>(
      where: where?.call(Product.t),
      orderBy: orderBy?.call(Product.t),
      orderByList: orderByList?.call(Product.t),
      orderDescending: orderDescending,
      offset: offset,
      transaction: transaction,
      include: include,
    );
  }

  /// Finds a single [Product] by its [id] or null if no such row exists.
  Future<Product?> findById(
    _i1.Session session,
    int id, {
    _i1.Transaction? transaction,
    ProductInclude? include,
  }) async {
    return session.db.findById<Product>(
      id,
      transaction: transaction,
      include: include,
    );
  }

  /// Inserts all [Product]s in the list and returns the inserted rows.
  ///
  /// The returned [Product]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  Future<List<Product>> insert(
    _i1.Session session,
    List<Product> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insert<Product>(
      rows,
      transaction: transaction,
    );
  }

  /// Inserts a single [Product] and returns the inserted row.
  ///
  /// The returned [Product] will have its `id` field set.
  Future<Product> insertRow(
    _i1.Session session,
    Product row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insertRow<Product>(
      row,
      transaction: transaction,
    );
  }

  /// Updates all [Product]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  Future<List<Product>> update(
    _i1.Session session,
    List<Product> rows, {
    _i1.ColumnSelections<ProductTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.update<Product>(
      rows,
      columns: columns?.call(Product.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Product]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<Product> updateRow(
    _i1.Session session,
    Product row, {
    _i1.ColumnSelections<ProductTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateRow<Product>(
      row,
      columns: columns?.call(Product.t),
      transaction: transaction,
    );
  }

  /// Updates a single [Product] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<Product?> updateById(
    _i1.Session session,
    int id, {
    required _i1.ColumnValueListBuilder<ProductUpdateTable> columnValues,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateById<Product>(
      id,
      columnValues: columnValues(Product.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [Product]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  Future<List<Product>> updateWhere(
    _i1.Session session, {
    required _i1.ColumnValueListBuilder<ProductUpdateTable> columnValues,
    required _i1.WhereExpressionBuilder<ProductTable> where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<ProductTable>? orderBy,
    _i1.OrderByListBuilder<ProductTable>? orderByList,
    bool orderDescending = false,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateWhere<Product>(
      columnValues: columnValues(Product.t.updateTable),
      where: where(Product.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(Product.t),
      orderByList: orderByList?.call(Product.t),
      orderDescending: orderDescending,
      transaction: transaction,
    );
  }

  /// Deletes all [Product]s in the list and returns the deleted rows.
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  Future<List<Product>> delete(
    _i1.Session session,
    List<Product> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.delete<Product>(
      rows,
      transaction: transaction,
    );
  }

  /// Deletes a single [Product].
  Future<Product> deleteRow(
    _i1.Session session,
    Product row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteRow<Product>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  Future<List<Product>> deleteWhere(
    _i1.Session session, {
    required _i1.WhereExpressionBuilder<ProductTable> where,
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteWhere<Product>(
      where: where(Product.t),
      transaction: transaction,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<ProductTable>? where,
    int? limit,
    _i1.Transaction? transaction,
  }) async {
    return session.db.count<Product>(
      where: where?.call(Product.t),
      limit: limit,
      transaction: transaction,
    );
  }
}

class ProductAttachRepository {
  const ProductAttachRepository._();

  /// Creates a relation between this [Product] and the given [ProductVariant]s
  /// by setting each [ProductVariant]'s foreign key `_productsVariantsProductsId` to refer to this [Product].
  Future<void> variants(
    _i1.Session session,
    Product product,
    List<_i6.ProductVariant> productVariant, {
    _i1.Transaction? transaction,
  }) async {
    if (productVariant.any((e) => e.id == null)) {
      throw ArgumentError.notNull('productVariant.id');
    }
    if (product.id == null) {
      throw ArgumentError.notNull('product.id');
    }

    var $productVariant = productVariant
        .map(
          (e) => _i6.ProductVariantImplicit(
            e,
            $_productsVariantsProductsId: product.id,
          ),
        )
        .toList();
    await session.db.update<_i6.ProductVariant>(
      $productVariant,
      columns: [_i6.ProductVariant.t.$_productsVariantsProductsId],
      transaction: transaction,
    );
  }
}

class ProductAttachRowRepository {
  const ProductAttachRowRepository._();

  /// Creates a relation between the given [Product] and [Category]
  /// by setting the [Product]'s foreign key `categoryId` to refer to the [Category].
  Future<void> category(
    _i1.Session session,
    Product product,
    _i3.Category category, {
    _i1.Transaction? transaction,
  }) async {
    if (product.id == null) {
      throw ArgumentError.notNull('product.id');
    }
    if (category.id == null) {
      throw ArgumentError.notNull('category.id');
    }

    var $product = product.copyWith(categoryId: category.id);
    await session.db.updateRow<Product>(
      $product,
      columns: [Product.t.categoryId],
      transaction: transaction,
    );
  }

  /// Creates a relation between the given [Product] and [Brand]
  /// by setting the [Product]'s foreign key `brandId` to refer to the [Brand].
  Future<void> brand(
    _i1.Session session,
    Product product,
    _i4.Brand brand, {
    _i1.Transaction? transaction,
  }) async {
    if (product.id == null) {
      throw ArgumentError.notNull('product.id');
    }
    if (brand.id == null) {
      throw ArgumentError.notNull('brand.id');
    }

    var $product = product.copyWith(brandId: brand.id);
    await session.db.updateRow<Product>(
      $product,
      columns: [Product.t.brandId],
      transaction: transaction,
    );
  }

  /// Creates a relation between the given [Product] and [Store]
  /// by setting the [Product]'s foreign key `storeId` to refer to the [Store].
  Future<void> store(
    _i1.Session session,
    Product product,
    _i5.Store store, {
    _i1.Transaction? transaction,
  }) async {
    if (product.id == null) {
      throw ArgumentError.notNull('product.id');
    }
    if (store.id == null) {
      throw ArgumentError.notNull('store.id');
    }

    var $product = product.copyWith(storeId: store.id);
    await session.db.updateRow<Product>(
      $product,
      columns: [Product.t.storeId],
      transaction: transaction,
    );
  }

  /// Creates a relation between this [Product] and the given [ProductVariant]
  /// by setting the [ProductVariant]'s foreign key `_productsVariantsProductsId` to refer to this [Product].
  Future<void> variants(
    _i1.Session session,
    Product product,
    _i6.ProductVariant productVariant, {
    _i1.Transaction? transaction,
  }) async {
    if (productVariant.id == null) {
      throw ArgumentError.notNull('productVariant.id');
    }
    if (product.id == null) {
      throw ArgumentError.notNull('product.id');
    }

    var $productVariant = _i6.ProductVariantImplicit(
      productVariant,
      $_productsVariantsProductsId: product.id,
    );
    await session.db.updateRow<_i6.ProductVariant>(
      $productVariant,
      columns: [_i6.ProductVariant.t.$_productsVariantsProductsId],
      transaction: transaction,
    );
  }
}

class ProductDetachRepository {
  const ProductDetachRepository._();

  /// Detaches the relation between this [Product] and the given [ProductVariant]
  /// by setting the [ProductVariant]'s foreign key `_productsVariantsProductsId` to `null`.
  ///
  /// This removes the association between the two models without deleting
  /// the related record.
  Future<void> variants(
    _i1.Session session,
    List<_i6.ProductVariant> productVariant, {
    _i1.Transaction? transaction,
  }) async {
    if (productVariant.any((e) => e.id == null)) {
      throw ArgumentError.notNull('productVariant.id');
    }

    var $productVariant = productVariant
        .map(
          (e) => _i6.ProductVariantImplicit(
            e,
            $_productsVariantsProductsId: null,
          ),
        )
        .toList();
    await session.db.update<_i6.ProductVariant>(
      $productVariant,
      columns: [_i6.ProductVariant.t.$_productsVariantsProductsId],
      transaction: transaction,
    );
  }
}

class ProductDetachRowRepository {
  const ProductDetachRowRepository._();

  /// Detaches the relation between this [Product] and the given [ProductVariant]
  /// by setting the [ProductVariant]'s foreign key `_productsVariantsProductsId` to `null`.
  ///
  /// This removes the association between the two models without deleting
  /// the related record.
  Future<void> variants(
    _i1.Session session,
    _i6.ProductVariant productVariant, {
    _i1.Transaction? transaction,
  }) async {
    if (productVariant.id == null) {
      throw ArgumentError.notNull('productVariant.id');
    }

    var $productVariant = _i6.ProductVariantImplicit(
      productVariant,
      $_productsVariantsProductsId: null,
    );
    await session.db.updateRow<_i6.ProductVariant>(
      $productVariant,
      columns: [_i6.ProductVariant.t.$_productsVariantsProductsId],
      transaction: transaction,
    );
  }
}
