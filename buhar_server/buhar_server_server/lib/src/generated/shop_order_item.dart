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
import 'shop_order.dart' as _i2;
import 'product.dart' as _i3;
import 'product_variant.dart' as _i4;
import 'package:buhar_server_server/src/generated/protocol.dart' as _i5;

abstract class ShopOrderItem
    implements _i1.TableRow<int?>, _i1.ProtocolSerialization {
  ShopOrderItem._({
    this.id,
    required this.orderId,
    this.order,
    required this.productId,
    this.product,
    required this.productVariantId,
    this.productVariant,
    required this.productName,
    this.variantName,
    int? quantity,
    required this.unitPrice,
    required this.totalPrice,
    DateTime? createdAt,
  }) : quantity = quantity ?? 1,
       createdAt = createdAt ?? DateTime.now(),
       _shopOrdersItemsShopOrdersId = null;

  factory ShopOrderItem({
    int? id,
    required int orderId,
    _i2.ShopOrder? order,
    required int productId,
    _i3.Product? product,
    required int productVariantId,
    _i4.ProductVariant? productVariant,
    required String productName,
    String? variantName,
    int? quantity,
    required double unitPrice,
    required double totalPrice,
    DateTime? createdAt,
  }) = _ShopOrderItemImpl;

  factory ShopOrderItem.fromJson(Map<String, dynamic> jsonSerialization) {
    return ShopOrderItemImplicit._(
      id: jsonSerialization['id'] as int?,
      orderId: jsonSerialization['orderId'] as int,
      order: jsonSerialization['order'] == null
          ? null
          : _i5.Protocol().deserialize<_i2.ShopOrder>(
              jsonSerialization['order'],
            ),
      productId: jsonSerialization['productId'] as int,
      product: jsonSerialization['product'] == null
          ? null
          : _i5.Protocol().deserialize<_i3.Product>(
              jsonSerialization['product'],
            ),
      productVariantId: jsonSerialization['productVariantId'] as int,
      productVariant: jsonSerialization['productVariant'] == null
          ? null
          : _i5.Protocol().deserialize<_i4.ProductVariant>(
              jsonSerialization['productVariant'],
            ),
      productName: jsonSerialization['productName'] as String,
      variantName: jsonSerialization['variantName'] as String?,
      quantity: jsonSerialization['quantity'] as int,
      unitPrice: (jsonSerialization['unitPrice'] as num).toDouble(),
      totalPrice: (jsonSerialization['totalPrice'] as num).toDouble(),
      createdAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
      $_shopOrdersItemsShopOrdersId:
          jsonSerialization['_shopOrdersItemsShopOrdersId'] as int?,
    );
  }

  static final t = ShopOrderItemTable();

  static const db = ShopOrderItemRepository._();

  @override
  int? id;

  int orderId;

  _i2.ShopOrder? order;

  int productId;

  _i3.Product? product;

  int productVariantId;

  _i4.ProductVariant? productVariant;

  String productName;

  String? variantName;

  int quantity;

  double unitPrice;

  double totalPrice;

  DateTime createdAt;

  final int? _shopOrdersItemsShopOrdersId;

  @override
  _i1.Table<int?> get table => t;

  /// Returns a shallow copy of this [ShopOrderItem]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  ShopOrderItem copyWith({
    int? id,
    int? orderId,
    _i2.ShopOrder? order,
    int? productId,
    _i3.Product? product,
    int? productVariantId,
    _i4.ProductVariant? productVariant,
    String? productName,
    String? variantName,
    int? quantity,
    double? unitPrice,
    double? totalPrice,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ShopOrderItem',
      if (id != null) 'id': id,
      'orderId': orderId,
      if (order != null) 'order': order?.toJson(),
      'productId': productId,
      if (product != null) 'product': product?.toJson(),
      'productVariantId': productVariantId,
      if (productVariant != null) 'productVariant': productVariant?.toJson(),
      'productName': productName,
      if (variantName != null) 'variantName': variantName,
      'quantity': quantity,
      'unitPrice': unitPrice,
      'totalPrice': totalPrice,
      'createdAt': createdAt.toJson(),
      if (_shopOrdersItemsShopOrdersId != null)
        '_shopOrdersItemsShopOrdersId': _shopOrdersItemsShopOrdersId,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ShopOrderItem',
      if (id != null) 'id': id,
      'orderId': orderId,
      if (order != null) 'order': order?.toJsonForProtocol(),
      'productId': productId,
      if (product != null) 'product': product?.toJsonForProtocol(),
      'productVariantId': productVariantId,
      if (productVariant != null)
        'productVariant': productVariant?.toJsonForProtocol(),
      'productName': productName,
      if (variantName != null) 'variantName': variantName,
      'quantity': quantity,
      'unitPrice': unitPrice,
      'totalPrice': totalPrice,
      'createdAt': createdAt.toJson(),
    };
  }

  static ShopOrderItemInclude include({
    _i2.ShopOrderInclude? order,
    _i3.ProductInclude? product,
    _i4.ProductVariantInclude? productVariant,
  }) {
    return ShopOrderItemInclude._(
      order: order,
      product: product,
      productVariant: productVariant,
    );
  }

  static ShopOrderItemIncludeList includeList({
    _i1.WhereExpressionBuilder<ShopOrderItemTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<ShopOrderItemTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<ShopOrderItemTable>? orderByList,
    ShopOrderItemInclude? include,
  }) {
    return ShopOrderItemIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(ShopOrderItem.t),
      orderDescending: orderDescending,
      orderByList: orderByList?.call(ShopOrderItem.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ShopOrderItemImpl extends ShopOrderItem {
  _ShopOrderItemImpl({
    int? id,
    required int orderId,
    _i2.ShopOrder? order,
    required int productId,
    _i3.Product? product,
    required int productVariantId,
    _i4.ProductVariant? productVariant,
    required String productName,
    String? variantName,
    int? quantity,
    required double unitPrice,
    required double totalPrice,
    DateTime? createdAt,
  }) : super._(
         id: id,
         orderId: orderId,
         order: order,
         productId: productId,
         product: product,
         productVariantId: productVariantId,
         productVariant: productVariant,
         productName: productName,
         variantName: variantName,
         quantity: quantity,
         unitPrice: unitPrice,
         totalPrice: totalPrice,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [ShopOrderItem]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  ShopOrderItem copyWith({
    Object? id = _Undefined,
    int? orderId,
    Object? order = _Undefined,
    int? productId,
    Object? product = _Undefined,
    int? productVariantId,
    Object? productVariant = _Undefined,
    String? productName,
    Object? variantName = _Undefined,
    int? quantity,
    double? unitPrice,
    double? totalPrice,
    DateTime? createdAt,
  }) {
    return ShopOrderItemImplicit._(
      id: id is int? ? id : this.id,
      orderId: orderId ?? this.orderId,
      order: order is _i2.ShopOrder? ? order : this.order?.copyWith(),
      productId: productId ?? this.productId,
      product: product is _i3.Product? ? product : this.product?.copyWith(),
      productVariantId: productVariantId ?? this.productVariantId,
      productVariant: productVariant is _i4.ProductVariant?
          ? productVariant
          : this.productVariant?.copyWith(),
      productName: productName ?? this.productName,
      variantName: variantName is String? ? variantName : this.variantName,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
      totalPrice: totalPrice ?? this.totalPrice,
      createdAt: createdAt ?? this.createdAt,
      $_shopOrdersItemsShopOrdersId: this._shopOrdersItemsShopOrdersId,
    );
  }
}

class ShopOrderItemImplicit extends _ShopOrderItemImpl {
  ShopOrderItemImplicit._({
    int? id,
    required int orderId,
    _i2.ShopOrder? order,
    required int productId,
    _i3.Product? product,
    required int productVariantId,
    _i4.ProductVariant? productVariant,
    required String productName,
    String? variantName,
    int? quantity,
    required double unitPrice,
    required double totalPrice,
    DateTime? createdAt,
    int? $_shopOrdersItemsShopOrdersId,
  }) : _shopOrdersItemsShopOrdersId = $_shopOrdersItemsShopOrdersId,
       super(
         id: id,
         orderId: orderId,
         order: order,
         productId: productId,
         product: product,
         productVariantId: productVariantId,
         productVariant: productVariant,
         productName: productName,
         variantName: variantName,
         quantity: quantity,
         unitPrice: unitPrice,
         totalPrice: totalPrice,
         createdAt: createdAt,
       );

  factory ShopOrderItemImplicit(
    ShopOrderItem shopOrderItem, {
    int? $_shopOrdersItemsShopOrdersId,
  }) {
    return ShopOrderItemImplicit._(
      id: shopOrderItem.id,
      orderId: shopOrderItem.orderId,
      order: shopOrderItem.order,
      productId: shopOrderItem.productId,
      product: shopOrderItem.product,
      productVariantId: shopOrderItem.productVariantId,
      productVariant: shopOrderItem.productVariant,
      productName: shopOrderItem.productName,
      variantName: shopOrderItem.variantName,
      quantity: shopOrderItem.quantity,
      unitPrice: shopOrderItem.unitPrice,
      totalPrice: shopOrderItem.totalPrice,
      createdAt: shopOrderItem.createdAt,
      $_shopOrdersItemsShopOrdersId: $_shopOrdersItemsShopOrdersId,
    );
  }

  @override
  final int? _shopOrdersItemsShopOrdersId;
}

class ShopOrderItemUpdateTable extends _i1.UpdateTable<ShopOrderItemTable> {
  ShopOrderItemUpdateTable(super.table);

  _i1.ColumnValue<int, int> orderId(int value) => _i1.ColumnValue(
    table.orderId,
    value,
  );

  _i1.ColumnValue<int, int> productId(int value) => _i1.ColumnValue(
    table.productId,
    value,
  );

  _i1.ColumnValue<int, int> productVariantId(int value) => _i1.ColumnValue(
    table.productVariantId,
    value,
  );

  _i1.ColumnValue<String, String> productName(String value) => _i1.ColumnValue(
    table.productName,
    value,
  );

  _i1.ColumnValue<String, String> variantName(String? value) => _i1.ColumnValue(
    table.variantName,
    value,
  );

  _i1.ColumnValue<int, int> quantity(int value) => _i1.ColumnValue(
    table.quantity,
    value,
  );

  _i1.ColumnValue<double, double> unitPrice(double value) => _i1.ColumnValue(
    table.unitPrice,
    value,
  );

  _i1.ColumnValue<double, double> totalPrice(double value) => _i1.ColumnValue(
    table.totalPrice,
    value,
  );

  _i1.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _i1.ColumnValue(
        table.createdAt,
        value,
      );

  _i1.ColumnValue<int, int> $_shopOrdersItemsShopOrdersId(int? value) =>
      _i1.ColumnValue(
        table.$_shopOrdersItemsShopOrdersId,
        value,
      );
}

class ShopOrderItemTable extends _i1.Table<int?> {
  ShopOrderItemTable({super.tableRelation})
    : super(tableName: 'shop_order_items') {
    updateTable = ShopOrderItemUpdateTable(this);
    orderId = _i1.ColumnInt(
      'orderId',
      this,
    );
    productId = _i1.ColumnInt(
      'productId',
      this,
    );
    productVariantId = _i1.ColumnInt(
      'productVariantId',
      this,
    );
    productName = _i1.ColumnString(
      'productName',
      this,
    );
    variantName = _i1.ColumnString(
      'variantName',
      this,
    );
    quantity = _i1.ColumnInt(
      'quantity',
      this,
      hasDefault: true,
    );
    unitPrice = _i1.ColumnDouble(
      'unitPrice',
      this,
    );
    totalPrice = _i1.ColumnDouble(
      'totalPrice',
      this,
    );
    createdAt = _i1.ColumnDateTime(
      'createdAt',
      this,
      hasDefault: true,
    );
    $_shopOrdersItemsShopOrdersId = _i1.ColumnInt(
      '_shopOrdersItemsShopOrdersId',
      this,
    );
  }

  late final ShopOrderItemUpdateTable updateTable;

  late final _i1.ColumnInt orderId;

  _i2.ShopOrderTable? _order;

  late final _i1.ColumnInt productId;

  _i3.ProductTable? _product;

  late final _i1.ColumnInt productVariantId;

  _i4.ProductVariantTable? _productVariant;

  late final _i1.ColumnString productName;

  late final _i1.ColumnString variantName;

  late final _i1.ColumnInt quantity;

  late final _i1.ColumnDouble unitPrice;

  late final _i1.ColumnDouble totalPrice;

  late final _i1.ColumnDateTime createdAt;

  late final _i1.ColumnInt $_shopOrdersItemsShopOrdersId;

  _i2.ShopOrderTable get order {
    if (_order != null) return _order!;
    _order = _i1.createRelationTable(
      relationFieldName: 'order',
      field: ShopOrderItem.t.orderId,
      foreignField: _i2.ShopOrder.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _i2.ShopOrderTable(tableRelation: foreignTableRelation),
    );
    return _order!;
  }

  _i3.ProductTable get product {
    if (_product != null) return _product!;
    _product = _i1.createRelationTable(
      relationFieldName: 'product',
      field: ShopOrderItem.t.productId,
      foreignField: _i3.Product.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _i3.ProductTable(tableRelation: foreignTableRelation),
    );
    return _product!;
  }

  _i4.ProductVariantTable get productVariant {
    if (_productVariant != null) return _productVariant!;
    _productVariant = _i1.createRelationTable(
      relationFieldName: 'productVariant',
      field: ShopOrderItem.t.productVariantId,
      foreignField: _i4.ProductVariant.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _i4.ProductVariantTable(tableRelation: foreignTableRelation),
    );
    return _productVariant!;
  }

  @override
  List<_i1.Column> get columns => [
    id,
    orderId,
    productId,
    productVariantId,
    productName,
    variantName,
    quantity,
    unitPrice,
    totalPrice,
    createdAt,
    $_shopOrdersItemsShopOrdersId,
  ];

  @override
  List<_i1.Column> get managedColumns => [
    id,
    orderId,
    productId,
    productVariantId,
    productName,
    variantName,
    quantity,
    unitPrice,
    totalPrice,
    createdAt,
  ];

  @override
  _i1.Table? getRelationTable(String relationField) {
    if (relationField == 'order') {
      return order;
    }
    if (relationField == 'product') {
      return product;
    }
    if (relationField == 'productVariant') {
      return productVariant;
    }
    return null;
  }
}

class ShopOrderItemInclude extends _i1.IncludeObject {
  ShopOrderItemInclude._({
    _i2.ShopOrderInclude? order,
    _i3.ProductInclude? product,
    _i4.ProductVariantInclude? productVariant,
  }) {
    _order = order;
    _product = product;
    _productVariant = productVariant;
  }

  _i2.ShopOrderInclude? _order;

  _i3.ProductInclude? _product;

  _i4.ProductVariantInclude? _productVariant;

  @override
  Map<String, _i1.Include?> get includes => {
    'order': _order,
    'product': _product,
    'productVariant': _productVariant,
  };

  @override
  _i1.Table<int?> get table => ShopOrderItem.t;
}

class ShopOrderItemIncludeList extends _i1.IncludeList {
  ShopOrderItemIncludeList._({
    _i1.WhereExpressionBuilder<ShopOrderItemTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderDescending,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(ShopOrderItem.t);
  }

  @override
  Map<String, _i1.Include?> get includes => include?.includes ?? {};

  @override
  _i1.Table<int?> get table => ShopOrderItem.t;
}

class ShopOrderItemRepository {
  const ShopOrderItemRepository._();

  final attachRow = const ShopOrderItemAttachRowRepository._();

  /// Returns a list of [ShopOrderItem]s matching the given query parameters.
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
  Future<List<ShopOrderItem>> find(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<ShopOrderItemTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<ShopOrderItemTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<ShopOrderItemTable>? orderByList,
    _i1.Transaction? transaction,
    ShopOrderItemInclude? include,
  }) async {
    return session.db.find<ShopOrderItem>(
      where: where?.call(ShopOrderItem.t),
      orderBy: orderBy?.call(ShopOrderItem.t),
      orderByList: orderByList?.call(ShopOrderItem.t),
      orderDescending: orderDescending,
      limit: limit,
      offset: offset,
      transaction: transaction,
      include: include,
    );
  }

  /// Returns the first matching [ShopOrderItem] matching the given query parameters.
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
  Future<ShopOrderItem?> findFirstRow(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<ShopOrderItemTable>? where,
    int? offset,
    _i1.OrderByBuilder<ShopOrderItemTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<ShopOrderItemTable>? orderByList,
    _i1.Transaction? transaction,
    ShopOrderItemInclude? include,
  }) async {
    return session.db.findFirstRow<ShopOrderItem>(
      where: where?.call(ShopOrderItem.t),
      orderBy: orderBy?.call(ShopOrderItem.t),
      orderByList: orderByList?.call(ShopOrderItem.t),
      orderDescending: orderDescending,
      offset: offset,
      transaction: transaction,
      include: include,
    );
  }

  /// Finds a single [ShopOrderItem] by its [id] or null if no such row exists.
  Future<ShopOrderItem?> findById(
    _i1.Session session,
    int id, {
    _i1.Transaction? transaction,
    ShopOrderItemInclude? include,
  }) async {
    return session.db.findById<ShopOrderItem>(
      id,
      transaction: transaction,
      include: include,
    );
  }

  /// Inserts all [ShopOrderItem]s in the list and returns the inserted rows.
  ///
  /// The returned [ShopOrderItem]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  Future<List<ShopOrderItem>> insert(
    _i1.Session session,
    List<ShopOrderItem> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insert<ShopOrderItem>(
      rows,
      transaction: transaction,
    );
  }

  /// Inserts a single [ShopOrderItem] and returns the inserted row.
  ///
  /// The returned [ShopOrderItem] will have its `id` field set.
  Future<ShopOrderItem> insertRow(
    _i1.Session session,
    ShopOrderItem row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insertRow<ShopOrderItem>(
      row,
      transaction: transaction,
    );
  }

  /// Updates all [ShopOrderItem]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  Future<List<ShopOrderItem>> update(
    _i1.Session session,
    List<ShopOrderItem> rows, {
    _i1.ColumnSelections<ShopOrderItemTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.update<ShopOrderItem>(
      rows,
      columns: columns?.call(ShopOrderItem.t),
      transaction: transaction,
    );
  }

  /// Updates a single [ShopOrderItem]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<ShopOrderItem> updateRow(
    _i1.Session session,
    ShopOrderItem row, {
    _i1.ColumnSelections<ShopOrderItemTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateRow<ShopOrderItem>(
      row,
      columns: columns?.call(ShopOrderItem.t),
      transaction: transaction,
    );
  }

  /// Updates a single [ShopOrderItem] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<ShopOrderItem?> updateById(
    _i1.Session session,
    int id, {
    required _i1.ColumnValueListBuilder<ShopOrderItemUpdateTable> columnValues,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateById<ShopOrderItem>(
      id,
      columnValues: columnValues(ShopOrderItem.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [ShopOrderItem]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  Future<List<ShopOrderItem>> updateWhere(
    _i1.Session session, {
    required _i1.ColumnValueListBuilder<ShopOrderItemUpdateTable> columnValues,
    required _i1.WhereExpressionBuilder<ShopOrderItemTable> where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<ShopOrderItemTable>? orderBy,
    _i1.OrderByListBuilder<ShopOrderItemTable>? orderByList,
    bool orderDescending = false,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateWhere<ShopOrderItem>(
      columnValues: columnValues(ShopOrderItem.t.updateTable),
      where: where(ShopOrderItem.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(ShopOrderItem.t),
      orderByList: orderByList?.call(ShopOrderItem.t),
      orderDescending: orderDescending,
      transaction: transaction,
    );
  }

  /// Deletes all [ShopOrderItem]s in the list and returns the deleted rows.
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  Future<List<ShopOrderItem>> delete(
    _i1.Session session,
    List<ShopOrderItem> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.delete<ShopOrderItem>(
      rows,
      transaction: transaction,
    );
  }

  /// Deletes a single [ShopOrderItem].
  Future<ShopOrderItem> deleteRow(
    _i1.Session session,
    ShopOrderItem row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteRow<ShopOrderItem>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  Future<List<ShopOrderItem>> deleteWhere(
    _i1.Session session, {
    required _i1.WhereExpressionBuilder<ShopOrderItemTable> where,
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteWhere<ShopOrderItem>(
      where: where(ShopOrderItem.t),
      transaction: transaction,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<ShopOrderItemTable>? where,
    int? limit,
    _i1.Transaction? transaction,
  }) async {
    return session.db.count<ShopOrderItem>(
      where: where?.call(ShopOrderItem.t),
      limit: limit,
      transaction: transaction,
    );
  }
}

class ShopOrderItemAttachRowRepository {
  const ShopOrderItemAttachRowRepository._();

  /// Creates a relation between the given [ShopOrderItem] and [ShopOrder]
  /// by setting the [ShopOrderItem]'s foreign key `orderId` to refer to the [ShopOrder].
  Future<void> order(
    _i1.Session session,
    ShopOrderItem shopOrderItem,
    _i2.ShopOrder order, {
    _i1.Transaction? transaction,
  }) async {
    if (shopOrderItem.id == null) {
      throw ArgumentError.notNull('shopOrderItem.id');
    }
    if (order.id == null) {
      throw ArgumentError.notNull('order.id');
    }

    var $shopOrderItem = shopOrderItem.copyWith(orderId: order.id);
    await session.db.updateRow<ShopOrderItem>(
      $shopOrderItem,
      columns: [ShopOrderItem.t.orderId],
      transaction: transaction,
    );
  }

  /// Creates a relation between the given [ShopOrderItem] and [Product]
  /// by setting the [ShopOrderItem]'s foreign key `productId` to refer to the [Product].
  Future<void> product(
    _i1.Session session,
    ShopOrderItem shopOrderItem,
    _i3.Product product, {
    _i1.Transaction? transaction,
  }) async {
    if (shopOrderItem.id == null) {
      throw ArgumentError.notNull('shopOrderItem.id');
    }
    if (product.id == null) {
      throw ArgumentError.notNull('product.id');
    }

    var $shopOrderItem = shopOrderItem.copyWith(productId: product.id);
    await session.db.updateRow<ShopOrderItem>(
      $shopOrderItem,
      columns: [ShopOrderItem.t.productId],
      transaction: transaction,
    );
  }

  /// Creates a relation between the given [ShopOrderItem] and [ProductVariant]
  /// by setting the [ShopOrderItem]'s foreign key `productVariantId` to refer to the [ProductVariant].
  Future<void> productVariant(
    _i1.Session session,
    ShopOrderItem shopOrderItem,
    _i4.ProductVariant productVariant, {
    _i1.Transaction? transaction,
  }) async {
    if (shopOrderItem.id == null) {
      throw ArgumentError.notNull('shopOrderItem.id');
    }
    if (productVariant.id == null) {
      throw ArgumentError.notNull('productVariant.id');
    }

    var $shopOrderItem = shopOrderItem.copyWith(
      productVariantId: productVariant.id,
    );
    await session.db.updateRow<ShopOrderItem>(
      $shopOrderItem,
      columns: [ShopOrderItem.t.productVariantId],
      transaction: transaction,
    );
  }
}
