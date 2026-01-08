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
import 'order_status.dart' as _i2;
import 'store.dart' as _i3;
import 'shop_order_item.dart' as _i4;
import 'package:buhar_server_server/src/generated/protocol.dart' as _i5;

abstract class ShopOrder
    implements _i1.TableRow<int?>, _i1.ProtocolSerialization {
  ShopOrder._({
    this.id,
    required this.orderNumber,
    required this.customerName,
    required this.customerEmail,
    required this.customerPhone,
    required this.shippingAddress,
    String? paymentMethod,
    required this.subtotal,
    double? shippingCost,
    double? doorFee,
    double? discountAmount,
    this.couponCode,
    required this.total,
    _i2.OrderStatus? status,
    this.notes,
    this.shippingCompany,
    this.trackingNumber,
    this.userId,
    required this.storeId,
    this.store,
    this.items,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : paymentMethod = paymentMethod ?? 'transfer',
       shippingCost = shippingCost ?? 0.0,
       doorFee = doorFee ?? 0.0,
       discountAmount = discountAmount ?? 0.0,
       status = status ?? _i2.OrderStatus.pending,
       createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  factory ShopOrder({
    int? id,
    required String orderNumber,
    required String customerName,
    required String customerEmail,
    required String customerPhone,
    required String shippingAddress,
    String? paymentMethod,
    required double subtotal,
    double? shippingCost,
    double? doorFee,
    double? discountAmount,
    String? couponCode,
    required double total,
    _i2.OrderStatus? status,
    String? notes,
    String? shippingCompany,
    String? trackingNumber,
    int? userId,
    required int storeId,
    _i3.Store? store,
    List<_i4.ShopOrderItem>? items,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _ShopOrderImpl;

  factory ShopOrder.fromJson(Map<String, dynamic> jsonSerialization) {
    return ShopOrder(
      id: jsonSerialization['id'] as int?,
      orderNumber: jsonSerialization['orderNumber'] as String,
      customerName: jsonSerialization['customerName'] as String,
      customerEmail: jsonSerialization['customerEmail'] as String,
      customerPhone: jsonSerialization['customerPhone'] as String,
      shippingAddress: jsonSerialization['shippingAddress'] as String,
      paymentMethod: jsonSerialization['paymentMethod'] as String,
      subtotal: (jsonSerialization['subtotal'] as num).toDouble(),
      shippingCost: (jsonSerialization['shippingCost'] as num).toDouble(),
      doorFee: (jsonSerialization['doorFee'] as num).toDouble(),
      discountAmount: (jsonSerialization['discountAmount'] as num).toDouble(),
      couponCode: jsonSerialization['couponCode'] as String?,
      total: (jsonSerialization['total'] as num).toDouble(),
      status: _i2.OrderStatus.fromJson((jsonSerialization['status'] as String)),
      notes: jsonSerialization['notes'] as String?,
      shippingCompany: jsonSerialization['shippingCompany'] as String?,
      trackingNumber: jsonSerialization['trackingNumber'] as String?,
      userId: jsonSerialization['userId'] as int?,
      storeId: jsonSerialization['storeId'] as int,
      store: jsonSerialization['store'] == null
          ? null
          : _i5.Protocol().deserialize<_i3.Store>(jsonSerialization['store']),
      items: jsonSerialization['items'] == null
          ? null
          : _i5.Protocol().deserialize<List<_i4.ShopOrderItem>>(
              jsonSerialization['items'],
            ),
      createdAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
      updatedAt: _i1.DateTimeJsonExtension.fromJson(
        jsonSerialization['updatedAt'],
      ),
    );
  }

  static final t = ShopOrderTable();

  static const db = ShopOrderRepository._();

  @override
  int? id;

  String orderNumber;

  String customerName;

  String customerEmail;

  String customerPhone;

  String shippingAddress;

  String paymentMethod;

  double subtotal;

  double shippingCost;

  double doorFee;

  double discountAmount;

  String? couponCode;

  double total;

  _i2.OrderStatus status;

  String? notes;

  String? shippingCompany;

  String? trackingNumber;

  int? userId;

  int storeId;

  _i3.Store? store;

  List<_i4.ShopOrderItem>? items;

  DateTime createdAt;

  DateTime updatedAt;

  @override
  _i1.Table<int?> get table => t;

  /// Returns a shallow copy of this [ShopOrder]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  ShopOrder copyWith({
    int? id,
    String? orderNumber,
    String? customerName,
    String? customerEmail,
    String? customerPhone,
    String? shippingAddress,
    String? paymentMethod,
    double? subtotal,
    double? shippingCost,
    double? doorFee,
    double? discountAmount,
    String? couponCode,
    double? total,
    _i2.OrderStatus? status,
    String? notes,
    String? shippingCompany,
    String? trackingNumber,
    int? userId,
    int? storeId,
    _i3.Store? store,
    List<_i4.ShopOrderItem>? items,
    DateTime? createdAt,
    DateTime? updatedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ShopOrder',
      if (id != null) 'id': id,
      'orderNumber': orderNumber,
      'customerName': customerName,
      'customerEmail': customerEmail,
      'customerPhone': customerPhone,
      'shippingAddress': shippingAddress,
      'paymentMethod': paymentMethod,
      'subtotal': subtotal,
      'shippingCost': shippingCost,
      'doorFee': doorFee,
      'discountAmount': discountAmount,
      if (couponCode != null) 'couponCode': couponCode,
      'total': total,
      'status': status.toJson(),
      if (notes != null) 'notes': notes,
      if (shippingCompany != null) 'shippingCompany': shippingCompany,
      if (trackingNumber != null) 'trackingNumber': trackingNumber,
      if (userId != null) 'userId': userId,
      'storeId': storeId,
      if (store != null) 'store': store?.toJson(),
      if (items != null) 'items': items?.toJson(valueToJson: (v) => v.toJson()),
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ShopOrder',
      if (id != null) 'id': id,
      'orderNumber': orderNumber,
      'customerName': customerName,
      'customerEmail': customerEmail,
      'customerPhone': customerPhone,
      'shippingAddress': shippingAddress,
      'paymentMethod': paymentMethod,
      'subtotal': subtotal,
      'shippingCost': shippingCost,
      'doorFee': doorFee,
      'discountAmount': discountAmount,
      if (couponCode != null) 'couponCode': couponCode,
      'total': total,
      'status': status.toJson(),
      if (notes != null) 'notes': notes,
      if (shippingCompany != null) 'shippingCompany': shippingCompany,
      if (trackingNumber != null) 'trackingNumber': trackingNumber,
      if (userId != null) 'userId': userId,
      'storeId': storeId,
      if (store != null) 'store': store?.toJsonForProtocol(),
      if (items != null)
        'items': items?.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'createdAt': createdAt.toJson(),
      'updatedAt': updatedAt.toJson(),
    };
  }

  static ShopOrderInclude include({
    _i3.StoreInclude? store,
    _i4.ShopOrderItemIncludeList? items,
  }) {
    return ShopOrderInclude._(
      store: store,
      items: items,
    );
  }

  static ShopOrderIncludeList includeList({
    _i1.WhereExpressionBuilder<ShopOrderTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<ShopOrderTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<ShopOrderTable>? orderByList,
    ShopOrderInclude? include,
  }) {
    return ShopOrderIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(ShopOrder.t),
      orderDescending: orderDescending,
      orderByList: orderByList?.call(ShopOrder.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ShopOrderImpl extends ShopOrder {
  _ShopOrderImpl({
    int? id,
    required String orderNumber,
    required String customerName,
    required String customerEmail,
    required String customerPhone,
    required String shippingAddress,
    String? paymentMethod,
    required double subtotal,
    double? shippingCost,
    double? doorFee,
    double? discountAmount,
    String? couponCode,
    required double total,
    _i2.OrderStatus? status,
    String? notes,
    String? shippingCompany,
    String? trackingNumber,
    int? userId,
    required int storeId,
    _i3.Store? store,
    List<_i4.ShopOrderItem>? items,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : super._(
         id: id,
         orderNumber: orderNumber,
         customerName: customerName,
         customerEmail: customerEmail,
         customerPhone: customerPhone,
         shippingAddress: shippingAddress,
         paymentMethod: paymentMethod,
         subtotal: subtotal,
         shippingCost: shippingCost,
         doorFee: doorFee,
         discountAmount: discountAmount,
         couponCode: couponCode,
         total: total,
         status: status,
         notes: notes,
         shippingCompany: shippingCompany,
         trackingNumber: trackingNumber,
         userId: userId,
         storeId: storeId,
         store: store,
         items: items,
         createdAt: createdAt,
         updatedAt: updatedAt,
       );

  /// Returns a shallow copy of this [ShopOrder]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  ShopOrder copyWith({
    Object? id = _Undefined,
    String? orderNumber,
    String? customerName,
    String? customerEmail,
    String? customerPhone,
    String? shippingAddress,
    String? paymentMethod,
    double? subtotal,
    double? shippingCost,
    double? doorFee,
    double? discountAmount,
    Object? couponCode = _Undefined,
    double? total,
    _i2.OrderStatus? status,
    Object? notes = _Undefined,
    Object? shippingCompany = _Undefined,
    Object? trackingNumber = _Undefined,
    Object? userId = _Undefined,
    int? storeId,
    Object? store = _Undefined,
    Object? items = _Undefined,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ShopOrder(
      id: id is int? ? id : this.id,
      orderNumber: orderNumber ?? this.orderNumber,
      customerName: customerName ?? this.customerName,
      customerEmail: customerEmail ?? this.customerEmail,
      customerPhone: customerPhone ?? this.customerPhone,
      shippingAddress: shippingAddress ?? this.shippingAddress,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      subtotal: subtotal ?? this.subtotal,
      shippingCost: shippingCost ?? this.shippingCost,
      doorFee: doorFee ?? this.doorFee,
      discountAmount: discountAmount ?? this.discountAmount,
      couponCode: couponCode is String? ? couponCode : this.couponCode,
      total: total ?? this.total,
      status: status ?? this.status,
      notes: notes is String? ? notes : this.notes,
      shippingCompany: shippingCompany is String?
          ? shippingCompany
          : this.shippingCompany,
      trackingNumber: trackingNumber is String?
          ? trackingNumber
          : this.trackingNumber,
      userId: userId is int? ? userId : this.userId,
      storeId: storeId ?? this.storeId,
      store: store is _i3.Store? ? store : this.store?.copyWith(),
      items: items is List<_i4.ShopOrderItem>?
          ? items
          : this.items?.map((e0) => e0.copyWith()).toList(),
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class ShopOrderUpdateTable extends _i1.UpdateTable<ShopOrderTable> {
  ShopOrderUpdateTable(super.table);

  _i1.ColumnValue<String, String> orderNumber(String value) => _i1.ColumnValue(
    table.orderNumber,
    value,
  );

  _i1.ColumnValue<String, String> customerName(String value) => _i1.ColumnValue(
    table.customerName,
    value,
  );

  _i1.ColumnValue<String, String> customerEmail(String value) =>
      _i1.ColumnValue(
        table.customerEmail,
        value,
      );

  _i1.ColumnValue<String, String> customerPhone(String value) =>
      _i1.ColumnValue(
        table.customerPhone,
        value,
      );

  _i1.ColumnValue<String, String> shippingAddress(String value) =>
      _i1.ColumnValue(
        table.shippingAddress,
        value,
      );

  _i1.ColumnValue<String, String> paymentMethod(String value) =>
      _i1.ColumnValue(
        table.paymentMethod,
        value,
      );

  _i1.ColumnValue<double, double> subtotal(double value) => _i1.ColumnValue(
    table.subtotal,
    value,
  );

  _i1.ColumnValue<double, double> shippingCost(double value) => _i1.ColumnValue(
    table.shippingCost,
    value,
  );

  _i1.ColumnValue<double, double> doorFee(double value) => _i1.ColumnValue(
    table.doorFee,
    value,
  );

  _i1.ColumnValue<double, double> discountAmount(double value) =>
      _i1.ColumnValue(
        table.discountAmount,
        value,
      );

  _i1.ColumnValue<String, String> couponCode(String? value) => _i1.ColumnValue(
    table.couponCode,
    value,
  );

  _i1.ColumnValue<double, double> total(double value) => _i1.ColumnValue(
    table.total,
    value,
  );

  _i1.ColumnValue<_i2.OrderStatus, _i2.OrderStatus> status(
    _i2.OrderStatus value,
  ) => _i1.ColumnValue(
    table.status,
    value,
  );

  _i1.ColumnValue<String, String> notes(String? value) => _i1.ColumnValue(
    table.notes,
    value,
  );

  _i1.ColumnValue<String, String> shippingCompany(String? value) =>
      _i1.ColumnValue(
        table.shippingCompany,
        value,
      );

  _i1.ColumnValue<String, String> trackingNumber(String? value) =>
      _i1.ColumnValue(
        table.trackingNumber,
        value,
      );

  _i1.ColumnValue<int, int> userId(int? value) => _i1.ColumnValue(
    table.userId,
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
}

class ShopOrderTable extends _i1.Table<int?> {
  ShopOrderTable({super.tableRelation}) : super(tableName: 'shop_orders') {
    updateTable = ShopOrderUpdateTable(this);
    orderNumber = _i1.ColumnString(
      'orderNumber',
      this,
    );
    customerName = _i1.ColumnString(
      'customerName',
      this,
    );
    customerEmail = _i1.ColumnString(
      'customerEmail',
      this,
    );
    customerPhone = _i1.ColumnString(
      'customerPhone',
      this,
    );
    shippingAddress = _i1.ColumnString(
      'shippingAddress',
      this,
    );
    paymentMethod = _i1.ColumnString(
      'paymentMethod',
      this,
      hasDefault: true,
    );
    subtotal = _i1.ColumnDouble(
      'subtotal',
      this,
    );
    shippingCost = _i1.ColumnDouble(
      'shippingCost',
      this,
      hasDefault: true,
    );
    doorFee = _i1.ColumnDouble(
      'doorFee',
      this,
      hasDefault: true,
    );
    discountAmount = _i1.ColumnDouble(
      'discountAmount',
      this,
      hasDefault: true,
    );
    couponCode = _i1.ColumnString(
      'couponCode',
      this,
    );
    total = _i1.ColumnDouble(
      'total',
      this,
    );
    status = _i1.ColumnEnum(
      'status',
      this,
      _i1.EnumSerialization.byName,
      hasDefault: true,
    );
    notes = _i1.ColumnString(
      'notes',
      this,
    );
    shippingCompany = _i1.ColumnString(
      'shippingCompany',
      this,
    );
    trackingNumber = _i1.ColumnString(
      'trackingNumber',
      this,
    );
    userId = _i1.ColumnInt(
      'userId',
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
  }

  late final ShopOrderUpdateTable updateTable;

  late final _i1.ColumnString orderNumber;

  late final _i1.ColumnString customerName;

  late final _i1.ColumnString customerEmail;

  late final _i1.ColumnString customerPhone;

  late final _i1.ColumnString shippingAddress;

  late final _i1.ColumnString paymentMethod;

  late final _i1.ColumnDouble subtotal;

  late final _i1.ColumnDouble shippingCost;

  late final _i1.ColumnDouble doorFee;

  late final _i1.ColumnDouble discountAmount;

  late final _i1.ColumnString couponCode;

  late final _i1.ColumnDouble total;

  late final _i1.ColumnEnum<_i2.OrderStatus> status;

  late final _i1.ColumnString notes;

  late final _i1.ColumnString shippingCompany;

  late final _i1.ColumnString trackingNumber;

  late final _i1.ColumnInt userId;

  late final _i1.ColumnInt storeId;

  _i3.StoreTable? _store;

  _i4.ShopOrderItemTable? ___items;

  _i1.ManyRelation<_i4.ShopOrderItemTable>? _items;

  late final _i1.ColumnDateTime createdAt;

  late final _i1.ColumnDateTime updatedAt;

  _i3.StoreTable get store {
    if (_store != null) return _store!;
    _store = _i1.createRelationTable(
      relationFieldName: 'store',
      field: ShopOrder.t.storeId,
      foreignField: _i3.Store.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _i3.StoreTable(tableRelation: foreignTableRelation),
    );
    return _store!;
  }

  _i4.ShopOrderItemTable get __items {
    if (___items != null) return ___items!;
    ___items = _i1.createRelationTable(
      relationFieldName: '__items',
      field: ShopOrder.t.id,
      foreignField: _i4.ShopOrderItem.t.$_shopOrdersItemsShopOrdersId,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _i4.ShopOrderItemTable(tableRelation: foreignTableRelation),
    );
    return ___items!;
  }

  _i1.ManyRelation<_i4.ShopOrderItemTable> get items {
    if (_items != null) return _items!;
    var relationTable = _i1.createRelationTable(
      relationFieldName: 'items',
      field: ShopOrder.t.id,
      foreignField: _i4.ShopOrderItem.t.$_shopOrdersItemsShopOrdersId,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _i4.ShopOrderItemTable(tableRelation: foreignTableRelation),
    );
    _items = _i1.ManyRelation<_i4.ShopOrderItemTable>(
      tableWithRelations: relationTable,
      table: _i4.ShopOrderItemTable(
        tableRelation: relationTable.tableRelation!.lastRelation,
      ),
    );
    return _items!;
  }

  @override
  List<_i1.Column> get columns => [
    id,
    orderNumber,
    customerName,
    customerEmail,
    customerPhone,
    shippingAddress,
    paymentMethod,
    subtotal,
    shippingCost,
    doorFee,
    discountAmount,
    couponCode,
    total,
    status,
    notes,
    shippingCompany,
    trackingNumber,
    userId,
    storeId,
    createdAt,
    updatedAt,
  ];

  @override
  _i1.Table? getRelationTable(String relationField) {
    if (relationField == 'store') {
      return store;
    }
    if (relationField == 'items') {
      return __items;
    }
    return null;
  }
}

class ShopOrderInclude extends _i1.IncludeObject {
  ShopOrderInclude._({
    _i3.StoreInclude? store,
    _i4.ShopOrderItemIncludeList? items,
  }) {
    _store = store;
    _items = items;
  }

  _i3.StoreInclude? _store;

  _i4.ShopOrderItemIncludeList? _items;

  @override
  Map<String, _i1.Include?> get includes => {
    'store': _store,
    'items': _items,
  };

  @override
  _i1.Table<int?> get table => ShopOrder.t;
}

class ShopOrderIncludeList extends _i1.IncludeList {
  ShopOrderIncludeList._({
    _i1.WhereExpressionBuilder<ShopOrderTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderDescending,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(ShopOrder.t);
  }

  @override
  Map<String, _i1.Include?> get includes => include?.includes ?? {};

  @override
  _i1.Table<int?> get table => ShopOrder.t;
}

class ShopOrderRepository {
  const ShopOrderRepository._();

  final attach = const ShopOrderAttachRepository._();

  final attachRow = const ShopOrderAttachRowRepository._();

  final detach = const ShopOrderDetachRepository._();

  final detachRow = const ShopOrderDetachRowRepository._();

  /// Returns a list of [ShopOrder]s matching the given query parameters.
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
  Future<List<ShopOrder>> find(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<ShopOrderTable>? where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<ShopOrderTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<ShopOrderTable>? orderByList,
    _i1.Transaction? transaction,
    ShopOrderInclude? include,
  }) async {
    return session.db.find<ShopOrder>(
      where: where?.call(ShopOrder.t),
      orderBy: orderBy?.call(ShopOrder.t),
      orderByList: orderByList?.call(ShopOrder.t),
      orderDescending: orderDescending,
      limit: limit,
      offset: offset,
      transaction: transaction,
      include: include,
    );
  }

  /// Returns the first matching [ShopOrder] matching the given query parameters.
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
  Future<ShopOrder?> findFirstRow(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<ShopOrderTable>? where,
    int? offset,
    _i1.OrderByBuilder<ShopOrderTable>? orderBy,
    bool orderDescending = false,
    _i1.OrderByListBuilder<ShopOrderTable>? orderByList,
    _i1.Transaction? transaction,
    ShopOrderInclude? include,
  }) async {
    return session.db.findFirstRow<ShopOrder>(
      where: where?.call(ShopOrder.t),
      orderBy: orderBy?.call(ShopOrder.t),
      orderByList: orderByList?.call(ShopOrder.t),
      orderDescending: orderDescending,
      offset: offset,
      transaction: transaction,
      include: include,
    );
  }

  /// Finds a single [ShopOrder] by its [id] or null if no such row exists.
  Future<ShopOrder?> findById(
    _i1.Session session,
    int id, {
    _i1.Transaction? transaction,
    ShopOrderInclude? include,
  }) async {
    return session.db.findById<ShopOrder>(
      id,
      transaction: transaction,
      include: include,
    );
  }

  /// Inserts all [ShopOrder]s in the list and returns the inserted rows.
  ///
  /// The returned [ShopOrder]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  Future<List<ShopOrder>> insert(
    _i1.Session session,
    List<ShopOrder> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insert<ShopOrder>(
      rows,
      transaction: transaction,
    );
  }

  /// Inserts a single [ShopOrder] and returns the inserted row.
  ///
  /// The returned [ShopOrder] will have its `id` field set.
  Future<ShopOrder> insertRow(
    _i1.Session session,
    ShopOrder row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.insertRow<ShopOrder>(
      row,
      transaction: transaction,
    );
  }

  /// Updates all [ShopOrder]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  Future<List<ShopOrder>> update(
    _i1.Session session,
    List<ShopOrder> rows, {
    _i1.ColumnSelections<ShopOrderTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.update<ShopOrder>(
      rows,
      columns: columns?.call(ShopOrder.t),
      transaction: transaction,
    );
  }

  /// Updates a single [ShopOrder]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<ShopOrder> updateRow(
    _i1.Session session,
    ShopOrder row, {
    _i1.ColumnSelections<ShopOrderTable>? columns,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateRow<ShopOrder>(
      row,
      columns: columns?.call(ShopOrder.t),
      transaction: transaction,
    );
  }

  /// Updates a single [ShopOrder] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<ShopOrder?> updateById(
    _i1.Session session,
    int id, {
    required _i1.ColumnValueListBuilder<ShopOrderUpdateTable> columnValues,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateById<ShopOrder>(
      id,
      columnValues: columnValues(ShopOrder.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [ShopOrder]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  Future<List<ShopOrder>> updateWhere(
    _i1.Session session, {
    required _i1.ColumnValueListBuilder<ShopOrderUpdateTable> columnValues,
    required _i1.WhereExpressionBuilder<ShopOrderTable> where,
    int? limit,
    int? offset,
    _i1.OrderByBuilder<ShopOrderTable>? orderBy,
    _i1.OrderByListBuilder<ShopOrderTable>? orderByList,
    bool orderDescending = false,
    _i1.Transaction? transaction,
  }) async {
    return session.db.updateWhere<ShopOrder>(
      columnValues: columnValues(ShopOrder.t.updateTable),
      where: where(ShopOrder.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(ShopOrder.t),
      orderByList: orderByList?.call(ShopOrder.t),
      orderDescending: orderDescending,
      transaction: transaction,
    );
  }

  /// Deletes all [ShopOrder]s in the list and returns the deleted rows.
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  Future<List<ShopOrder>> delete(
    _i1.Session session,
    List<ShopOrder> rows, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.delete<ShopOrder>(
      rows,
      transaction: transaction,
    );
  }

  /// Deletes a single [ShopOrder].
  Future<ShopOrder> deleteRow(
    _i1.Session session,
    ShopOrder row, {
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteRow<ShopOrder>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  Future<List<ShopOrder>> deleteWhere(
    _i1.Session session, {
    required _i1.WhereExpressionBuilder<ShopOrderTable> where,
    _i1.Transaction? transaction,
  }) async {
    return session.db.deleteWhere<ShopOrder>(
      where: where(ShopOrder.t),
      transaction: transaction,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _i1.Session session, {
    _i1.WhereExpressionBuilder<ShopOrderTable>? where,
    int? limit,
    _i1.Transaction? transaction,
  }) async {
    return session.db.count<ShopOrder>(
      where: where?.call(ShopOrder.t),
      limit: limit,
      transaction: transaction,
    );
  }
}

class ShopOrderAttachRepository {
  const ShopOrderAttachRepository._();

  /// Creates a relation between this [ShopOrder] and the given [ShopOrderItem]s
  /// by setting each [ShopOrderItem]'s foreign key `_shopOrdersItemsShopOrdersId` to refer to this [ShopOrder].
  Future<void> items(
    _i1.Session session,
    ShopOrder shopOrder,
    List<_i4.ShopOrderItem> shopOrderItem, {
    _i1.Transaction? transaction,
  }) async {
    if (shopOrderItem.any((e) => e.id == null)) {
      throw ArgumentError.notNull('shopOrderItem.id');
    }
    if (shopOrder.id == null) {
      throw ArgumentError.notNull('shopOrder.id');
    }

    var $shopOrderItem = shopOrderItem
        .map(
          (e) => _i4.ShopOrderItemImplicit(
            e,
            $_shopOrdersItemsShopOrdersId: shopOrder.id,
          ),
        )
        .toList();
    await session.db.update<_i4.ShopOrderItem>(
      $shopOrderItem,
      columns: [_i4.ShopOrderItem.t.$_shopOrdersItemsShopOrdersId],
      transaction: transaction,
    );
  }
}

class ShopOrderAttachRowRepository {
  const ShopOrderAttachRowRepository._();

  /// Creates a relation between the given [ShopOrder] and [Store]
  /// by setting the [ShopOrder]'s foreign key `storeId` to refer to the [Store].
  Future<void> store(
    _i1.Session session,
    ShopOrder shopOrder,
    _i3.Store store, {
    _i1.Transaction? transaction,
  }) async {
    if (shopOrder.id == null) {
      throw ArgumentError.notNull('shopOrder.id');
    }
    if (store.id == null) {
      throw ArgumentError.notNull('store.id');
    }

    var $shopOrder = shopOrder.copyWith(storeId: store.id);
    await session.db.updateRow<ShopOrder>(
      $shopOrder,
      columns: [ShopOrder.t.storeId],
      transaction: transaction,
    );
  }

  /// Creates a relation between this [ShopOrder] and the given [ShopOrderItem]
  /// by setting the [ShopOrderItem]'s foreign key `_shopOrdersItemsShopOrdersId` to refer to this [ShopOrder].
  Future<void> items(
    _i1.Session session,
    ShopOrder shopOrder,
    _i4.ShopOrderItem shopOrderItem, {
    _i1.Transaction? transaction,
  }) async {
    if (shopOrderItem.id == null) {
      throw ArgumentError.notNull('shopOrderItem.id');
    }
    if (shopOrder.id == null) {
      throw ArgumentError.notNull('shopOrder.id');
    }

    var $shopOrderItem = _i4.ShopOrderItemImplicit(
      shopOrderItem,
      $_shopOrdersItemsShopOrdersId: shopOrder.id,
    );
    await session.db.updateRow<_i4.ShopOrderItem>(
      $shopOrderItem,
      columns: [_i4.ShopOrderItem.t.$_shopOrdersItemsShopOrdersId],
      transaction: transaction,
    );
  }
}

class ShopOrderDetachRepository {
  const ShopOrderDetachRepository._();

  /// Detaches the relation between this [ShopOrder] and the given [ShopOrderItem]
  /// by setting the [ShopOrderItem]'s foreign key `_shopOrdersItemsShopOrdersId` to `null`.
  ///
  /// This removes the association between the two models without deleting
  /// the related record.
  Future<void> items(
    _i1.Session session,
    List<_i4.ShopOrderItem> shopOrderItem, {
    _i1.Transaction? transaction,
  }) async {
    if (shopOrderItem.any((e) => e.id == null)) {
      throw ArgumentError.notNull('shopOrderItem.id');
    }

    var $shopOrderItem = shopOrderItem
        .map(
          (e) => _i4.ShopOrderItemImplicit(
            e,
            $_shopOrdersItemsShopOrdersId: null,
          ),
        )
        .toList();
    await session.db.update<_i4.ShopOrderItem>(
      $shopOrderItem,
      columns: [_i4.ShopOrderItem.t.$_shopOrdersItemsShopOrdersId],
      transaction: transaction,
    );
  }
}

class ShopOrderDetachRowRepository {
  const ShopOrderDetachRowRepository._();

  /// Detaches the relation between this [ShopOrder] and the given [ShopOrderItem]
  /// by setting the [ShopOrderItem]'s foreign key `_shopOrdersItemsShopOrdersId` to `null`.
  ///
  /// This removes the association between the two models without deleting
  /// the related record.
  Future<void> items(
    _i1.Session session,
    _i4.ShopOrderItem shopOrderItem, {
    _i1.Transaction? transaction,
  }) async {
    if (shopOrderItem.id == null) {
      throw ArgumentError.notNull('shopOrderItem.id');
    }

    var $shopOrderItem = _i4.ShopOrderItemImplicit(
      shopOrderItem,
      $_shopOrdersItemsShopOrdersId: null,
    );
    await session.db.updateRow<_i4.ShopOrderItem>(
      $shopOrderItem,
      columns: [_i4.ShopOrderItem.t.$_shopOrdersItemsShopOrdersId],
      transaction: transaction,
    );
  }
}
