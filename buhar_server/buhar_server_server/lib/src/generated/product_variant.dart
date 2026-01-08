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
import 'product.dart' as _i3;
import 'package:buhar_server_server/src/generated/protocol.dart' as _i4;

abstract class ProductVariant
    implements _i1.TableRow<int?>, _i1.ProtocolSerialization {
  ProductVariant._({
    this.id,
    required this.productId,
    this.product,
    required this.name,
    required this.sku,
    this.price,
    int? stockQuantity,
    _i2.StockStatus? stockStatus,
    this.options,
    this.imageUrl,
    bool? isActive,
    int? sortOrder,
    DateTime? createdAt,
    DateTime? updatedAt,
    this.deletedAt,
  }) : stockQuantity = stockQuantity ?? 0,
       stockStatus = stockStatus ?? _i2.StockStatus.inStock,
       isActive = isActive ?? true,
       sortOrder = sortOrder ?? 0,
       createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now(),
       _productsVariantsProductsId = null;

  factory ProductVariant({
    int? id,
    required int productId,
    _i3.Product? product,
    required String name,
    required String sku,
    double? price,
    int? stockQuantity,
    _i2.StockStatus? stockStatus,
    String? options,
    String? imageUrl,
    bool? isActive,
    int? sortOrder,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
  }) = _ProductVariantImpl;

  factory ProductVariant.fromJson(Map<String, dynamic> jsonSerialization) {
    return ProductVariantImplicit._(
      id: jsonSerialization['id'] as int?,
      productId: jsonSerialization['productId'] as int,
      product: jsonSerialization['product'] == null
          ? null
          : _i4.Protocol().deserialize<_i3.Product>(
              jsonSerialization['product'],
            ),
      name: jsonSerialization['name'] as String,
      sku: jsonSerialization['sku'] as String,
      price: (jsonSerialization['price'] as num?)?.toDouble(),
      stockQuantity: jsonSerialization['stockQuantity'] as int,
      stockStatus: _i2.StockStatus.fromJson(
        (jsonSerialization['stockStatus'] as String),
      ),
      options: jsonSerialization['options'] as String?,
      imageUrl: jsonSerialization['imageUrl'] as String?,
      isActive: jsonSerialization['isActive'] as bool,
      sortOrder: jsonSerialization['sortOrder'] as int,
      createdAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
      updatedAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['updatedAt'],
      ),
      deletedAt: jsonSerialization['deletedAt'] == null
          ? null
          : _i1.DateTimeJsonExtension.fromJson(jsonSerialization['deletedAt']),
      $_productsVariantsProductsId:
          jsonSerialization['_productsVariantsProductsId'] as int?,
    );
  }

  static final t = ProductVariantTable();

  static const db = ProductVariantRepository._();

  @override
  int? id;

  int productId;

  _i3.Product? product;

  String name;

  String sku;

  double? price;

  int stockQuantity;

  _i2.StockStatus stockStatus;

  String? options;

  String? imageUrl;

  bool isActive;

  int sortOrder;

  DateTime createdAt;

  DateTime updatedAt;

  DateTime? deletedAt;

  final int? _productsVariantsProductsId;

  @override
  _i1.Table<int?> get table => t;

  /// Returns a shallow copy of this [ProductVariant]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  ProductVariant copyWith({
    int? id,
    int? productId,
    _i3.Product? product,
    String? name,
    String? sku,
    double? price,
    int? stockQuantity,
    _i2.StockStatus? stockStatus,
    String? options,
    String? imageUrl,
    bool? isActive,
    int? sortOrder,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ProductVariant',
      if (id != null) 'id': id,
      'productId': productId,
      if (product != null) 'product': product?.toJson(),
      'name': name,
      'sku': sku,
      if (price != null) 'price': price,
      'stockQuantity': stockQuantity,
      'stockStatus': stockStatus.toJson(),
      if (options != null) 'options': options,
      if (imageUrl != null) 'imageUrl': imageUrl,
      'isActive': isActive,
      'sortOrder': sortOrder,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
      if (deletedAt != null) 'deletedAt': deletedAt?.toJson(),
      if (_productsVariantsProductsId != null)
        '_productsVariantsProductsId': _productsVariantsProductsId,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ProductVariant',
      if (id != null) 'id': id,
      'productId': productId,
      if (product != null) 'product': product?.toJsonForProtocol(),
      'name': name,
      'sku': sku,
      if (price != null) 'price': price,
      'stockQuantity': stockQuantity,
      'stockStatus': stockStatus.toJson(),
      if (options != null) 'options': options,
      if (imageUrl != null) 'imageUrl': imageUrl,
      'isActive': isActive,
      'sortOrder': sortOrder,
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
      if (deletedAt != null) 'deletedAt': deletedAt?.toJson(),
    };
  }

  static ProductVariantInclude include({_i3.ProductInclude? product}) {
    return ProductVariantInclude._(product: product);
  }

  static ProductVariantIncludeList includeList({
    _i1.WhereExpressionBuilder<ProductVariantTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<ProductVariantTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<ProductVariantTable>? orderByList,
    ProductVariantInclude? include,
  }) {
    return ProductVariantIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(ProductVariant.t),
      orderDescending: orderDescending,
      orderByList: orderByList?.call(ProductVariant.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ProductVariantImpl extends ProductVariant {
  _ProductVariantImpl({
    int? id,
    required int productId,
    _i3.Product? product,
    required String name,
    required String sku,
    double? price,
    int? stockQuantity,
    _i2.StockStatus? stockStatus,
    String? options,
    String? imageUrl,
    bool? isActive,
    int? sortOrder,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
  }) : super._(
         id: id,
         productId: productId,
         product: product,
         name: name,
         sku: sku,
         price: price,
         stockQuantity: stockQuantity,
         stockStatus: stockStatus,
         options: options,
         imageUrl: imageUrl,
         isActive: isActive,
         sortOrder: sortOrder,
         createdAt: createdAt,
         updatedAt: updatedAt,
         deletedAt: deletedAt,
       );

  /// Returns a shallow copy of this [ProductVariant]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  ProductVariant copyWith({
    Object? id = _Undefined,
    int? productId,
    Object? product = _Undefined,
    String? name,
    String? sku,
    Object? price = _Undefined,
    int? stockQuantity,
    _i2.StockStatus? stockStatus,
    Object? options = _Undefined,
    Object? imageUrl = _Undefined,
    bool? isActive,
    int? sortOrder,
    DateTime? createdAt,
    DateTime? updatedAt,
    Object? deletedAt = _Undefined,
  }) {
    return ProductVariantImplicit._(
      id: id is int? ? id : this.id,
      productId: productId ?? this.productId,
      product: product is _i3.Product? ? product : this.product?.copyWith(),
      name: name ?? this.name,
      sku: sku ?? this.sku,
      price: price is double? ? price : this.price,
      stockQuantity: stockQuantity ?? this.stockQuantity,
      stockStatus: stockStatus ?? this.stockStatus,
      options: options is String? ? options : this.options,
      imageUrl: imageUrl is String? ? imageUrl : this.imageUrl,
      isActive: isActive ?? this.isActive,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt is DateTime? ? deletedAt : this.deletedAt,
      $_productsVariantsProductsId: this._productsVariantsProductsId,
    );
  }
}

class ProductVariantImplicit extends _ProductVariantImpl {
  ProductVariantImplicit._({
    int? id,
    required int productId,
    _i3.Product? product,
    required String name,
    required String sku,
    double? price,
    int? stockQuantity,
    _i2.StockStatus? stockStatus,
    String? options,
    String? imageUrl,
    bool? isActive,
    int? sortOrder,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
    int? $_productsVariantsProductsId,
  }) : _productsVariantsProductsId = $_productsVariantsProductsId,
       super(
         id: id,
         productId: productId,
         product: product,
         name: name,
         sku: sku,
         price: price,
         stockQuantity: stockQuantity,
         stockStatus: stockStatus,
         options: options,
         imageUrl: imageUrl,
         isActive: isActive,
         sortOrder: sortOrder,
         createdAt: createdAt,
         updatedAt: updatedAt,
         deletedAt: deletedAt,
       );

  factory ProductVariantImplicit(
    ProductVariant productVariant, {
    int? $_productsVariantsProductsId,
  }) {
    return ProductVariantImplicit._(
      id: productVariant.id,
      productId: productVariant.productId,
      product: productVariant.product,
      name: productVariant.name,
      sku: productVariant.sku,
      price: productVariant.price,
      stockQuantity: productVariant.stockQuantity,
      stockStatus: productVariant.stockStatus,
      options: productVariant.options,
      imageUrl: productVariant.imageUrl,
      isActive: productVariant.isActive,
      sortOrder: productVariant.sortOrder,
      createdAt: productVariant.createdAt,
      updatedAt: productVariant.updatedAt,
      deletedAt: productVariant.deletedAt,
      $_productsVariantsProductsId: $_productsVariantsProductsId,
    );
  }

  @override
  final int? _productsVariantsProductsId;
}

class ProductVariantUpdateTable extends _i1.UpdateTable<ProductVariantTable> {
  ProductVariantUpdateTable(super.table);

  _i1.ColumnValue<int, int> productId(int value) => _i1.ColumnValue(
    table.productId,
    value,
  );

  _i1.ColumnValue<String, String> name(String value) => _i1.ColumnValue(
    table.name,
    value,
  );

  _i1.ColumnValue<String, String> sku(String value) => _i1.ColumnValue(
    table.sku,
    value,
  );

  _i1.ColumnValue<double, double> price(double? value) => _i1.ColumnValue(
    table.price,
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

  _i1.ColumnValue<String, String> options(String? value) => _i1.ColumnValue(
    table.options,
    value,
  );

  _i1.ColumnValue<String, String> imageUrl(String? value) => _i1.ColumnValue(
    table.imageUrl,
    value,
  );

  _i1.ColumnValue<bool, bool> isActive(bool value) => _i1.ColumnValue(
    table.isActive,
    value,
  );

  _i1.ColumnValue<int, int> sortOrder(int value) => _i1.ColumnValue(
    table.sortOrder,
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

  _i1.ColumnValue<int, int> $_productsVariantsProductsId(int? value) =>
      _i1.ColumnValue(
        table.$_productsVariantsProductsId,
        value,
      );
}

class ProductVariantTable extends _i1.Table<int?> {
  ProductVariantTable({super.tableRelation})
    : super(tableName: 'product_variants') {
    updateTable = ProductVariantUpdateTable(this);
    productId = _i1.ColumnInt(
      'productId',
      this,
    );
    name = _i1.ColumnString(
      'name',
      this,
    );
    sku = _i1.ColumnString(
      'sku',
      this,
    );
    price = _i1.ColumnDouble(
      'price',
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
    options = _i1.ColumnString(
      'options',
      this,
    );
    imageUrl = _i1.ColumnString(
      'imageUrl',
      this,
    );
    isActive = _i1.ColumnBool(
      'isActive',
      this,
      hasDefault: true,
    );
    sortOrder = _i1.ColumnInt(
      'sortOrder',
      this,
      hasDefault: true,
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
    $_productsVariantsProductsId = _i1.ColumnInt(
      '_productsVariantsProductsId',
      this,
    );
  }

  late final ProductVariantUpdateTable updateTable;

  late final _i1.ColumnInt productId;

  _i3.ProductTable? _product;

  late final _i1.ColumnString name;

  late final _i1.ColumnString sku;

  late final _i1.ColumnDouble price;

  late final _i1.ColumnInt stockQuantity;

  late final _i1.ColumnEnum<_i2.StockStatus> stockStatus;

  late final _i1.ColumnString options;

  late final _i1.ColumnString imageUrl;

  late final _i1.ColumnBool isActive;

  late final _i1.ColumnInt sortOrder;

  late final _i1.ColumnDateTime createdAt;

  late final _i1.ColumnDateTime updatedAt;

  late final _i1.ColumnDateTime deletedAt;

  late final _i1.ColumnInt $_productsVariantsProductsId;

  _i3.ProductTable get product {
    if (_product != null) return _product!;
    _product = _i1.createRelationTable(
      relationFieldName: 'product',
      field: ProductVariant.t.productId,
      foreignField: _i3.Product.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _i3.ProductTable(tableRelation: foreignTableRelation),
    );
    return _product!;
  }

  @override
  List<_i1.Column> get columns => [
    id,
    productId,
    name,
    sku,
    price,
    stockQuantity,
    stockStatus,
    options,
    imageUrl,
    isActive,
    sortOrder,
    createdAt,
    updatedAt,
    deletedAt,
    $_productsVariantsProductsId,
  ];

  @override
  List<_i1.Column> get managedColumns => [
    id,
    productId,
    name,
    sku,
    price,
    stockQuantity,
    stockStatus,
    options,
    imageUrl,
    isActive,
    sortOrder,
    createdAt,
    updatedAt,
    deletedAt,
  ];

  @override
  _i1.Table? getRelationTable(String relationField) {
    if (relationField == 'product') {
      return product;
    }
    return null;
  }
}

class ProductVariantInclude extends _i1.IncludeObject {
  ProductVariantInclude._({_i3.ProductInclude? product}) {
    _product = product;
  }

  _i3.ProductInclude? _product;

  @override
  Map<String, _i1.Include?> get includes => {'product': _product};

  @override
  _i1.Table<int?> get table => ProductVariant.t;
}

class ProductVariantIncludeList extends _i1.IncludeList {
  ProductVariantIncludeList._({
    _i1.WhereExpressionBuilder<ProductVariantTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderDescending,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(ProductVariant.t);
  }

  @override
  Map<String, _i1.Include?> get includes => include?.includes ?? {};

  @override
  _i1.Table<int?> get table => ProductVariant.t;
}

class ProductVariantRepository {
  const ProductVariantRepository._();

  final attachRow = const ProductVariantAttachRowRepository._();

  /// Returns a list of [ProductVariant]s matching the given query parameters.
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
  Future<List<ProductVariant>> find(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<ProductVariantTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<ProductVariantTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<ProductVariantTable>? orderByList,
    _i1.Transaction? transaction,
    ProductVariantInclude? include,
  }) async {
    return session.db.find<ProductVariant>(
      where: where?.call(ProductVariant.t),
      orderBy: orderBy?.call(ProductVariant.t),
      orderByList: orderByList?.call(ProductVariant.t),
      orderDescending: orderDescending,
      limit: limit,
      offset: offset,
      transaction: transaction,
      include: include,
    );
  }

  /// Returns the first matching [ProductVariant] matching the given query parameters.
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
  Future<ProductVariant?> findFirstRow(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<ProductVariantTable>? where,
    int? offset,
    _i1.OrderByBuilder<ProductVariantTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<ProductVariantTable>? orderByList,
    _i1.Transaction? transaction,
    ProductVariantInclude? include,
  }) async {
    return session.db.findFirstRow<ProductVariant>(
      where: where?.call(ProductVariant.t),
      orderBy: orderBy?.call(ProductVariant.t),
      orderByList: orderByList?.call(ProductVariant.t),
      orderDescending: orderDescending,
      offset: offset,
      transaction: transaction,
      include: include,
    );
  }

  /// Finds a single [ProductVariant] by its [id] or null if no such row exists.
  Future<ProductVariant?> findById(
    _i1.Session session,
    int id, {
    _i1.Transaction? transaction,
    ProductVariantInclude? include,
  }) async {
    return session.db.findById<ProductVariant>(
      id,
      transaction: transaction,
      include: include,
    );
  }

  /// Inserts all [ProductVariant]s in the list and returns the inserted rows.
  ///
  /// The returned [ProductVariant]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  Future<List<ProductVariant>> insert(
    _i1.Session session,
    List<ProductVariant> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insert<ProductVariant>(
      rows,
      transaction: transaction,
    );
  }

  /// Inserts a single [ProductVariant] and returns the inserted row.
  ///
  /// The returned [ProductVariant] will have its `id` field set.
  Future<ProductVariant> insertRow(
    _i1.Session session,
    ProductVariant row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insertRow<ProductVariant>(
      row,
      transaction: transaction,
    );
  }

  /// Updates all [ProductVariant]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  Future<List<ProductVariant>> update(
    _i1.Session session,
    List<ProductVariant> rows, {
    _i1.ColumnSelections<ProductVariantTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.update<ProductVariant>(
      rows,
      columns: columns?.call(ProductVariant.t),
      transaction: transaction,
    );
  }

  /// Updates a single [ProductVariant]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<ProductVariant> updateRow(
    _i1.Session session,
    ProductVariant row, {
    _i1.ColumnSelections<ProductVariantTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateRow<ProductVariant>(
      row,
      columns: columns?.call(ProductVariant.t),
      transaction: transaction,
    );
  }

  /// Updates a single [ProductVariant] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<ProductVariant?> updateById(
    _i1.Session session,
    int id, {
    required _i1.ColumnValueListBuilder<ProductVariantUpdateTable> columnValues,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateById<ProductVariant>(
      id,
      columnValues: columnValues(ProductVariant.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [ProductVariant]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  Future<List<ProductVariant>> updateWhere(
    _i1.Session session, {
    required _i1.ColumnValueListBuilder<ProductVariantUpdateTable> columnValues,
    required _i1.WhereExpressionBuilder<ProductVariantTable> where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<ProductVariantTable>? orderBy,
    _i1.OrderByListBuilder<ProductVariantTable>? orderByList,
    bool orderDescending = false,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateWhere<ProductVariant>(
      columnValues: columnValues(ProductVariant.t.updateTable),
      where: where(ProductVariant.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(ProductVariant.t),
      orderByList: orderByList?.call(ProductVariant.t),
      orderDescending: orderDescending,
      transaction: transaction,
    );
  }

  /// Deletes all [ProductVariant]s in the list and returns the deleted rows.
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  Future<List<ProductVariant>> delete(
    _i1.Session session,
    List<ProductVariant> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.delete<ProductVariant>(
      rows,
      transaction: transaction,
    );
  }

  /// Deletes a single [ProductVariant].
  Future<ProductVariant> deleteRow(
    _i1.Session session,
    ProductVariant row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteRow<ProductVariant>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  Future<List<ProductVariant>> deleteWhere(
    _i1.Session session, {
    required _i1.WhereExpressionBuilder<ProductVariantTable> where,
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteWhere<ProductVariant>(
      where: where(ProductVariant.t),
      transaction: transaction,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<ProductVariantTable>? where,
    int? limit,
    _i1.Transaction? transaction,
  }) async {
    return session.db.count<ProductVariant>(
      where: where?.call(ProductVariant.t),
      limit: limit,
      transaction: transaction,
    );
  }
}

class ProductVariantAttachRowRepository {
  const ProductVariantAttachRowRepository._();

  /// Creates a relation between the given [ProductVariant] and [Product]
  /// by setting the [ProductVariant]'s foreign key `productId` to refer to the [Product].
  Future<void> product(
    _i1.Session session,
    ProductVariant productVariant,
    _i3.Product product, {
    _i1.Transaction? transaction,
  }) async {
    if (productVariant.id == null) {
      throw ArgumentError.notNull('productVariant.id');
    }
    if (product.id == null) {
      throw ArgumentError.notNull('product.id');
    }

    var $productVariant = productVariant.copyWith(productId: product.id);
    await session.db.updateRow<ProductVariant>(
      $productVariant,
      columns: [ProductVariant.t.productId],
      transaction: transaction,
    );
  }
}
