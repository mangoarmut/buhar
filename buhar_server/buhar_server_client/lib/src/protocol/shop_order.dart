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
import 'order_status.dart' as _i2;
import 'store.dart' as _i3;
import 'shop_order_item.dart' as _i4;
import 'package:buhar_server_client/src/protocol/protocol.dart' as _i5;

abstract class ShopOrder implements _i1.SerializableModel {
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

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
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
