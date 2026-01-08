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
import 'package:serverpod/serverpod.dart' as _i1;
import 'shop_order.dart' as _i2;
import 'package:buhar_server_server/src/generated/protocol.dart' as _i3;

abstract class OrderListResult
    implements _i1.SerializableModel, _i1.ProtocolSerialization {
  OrderListResult._({
    required this.orders,
    required this.totalCount,
    required this.totalPages,
  });

  factory OrderListResult({
    required List<_i2.ShopOrder> orders,
    required int totalCount,
    required int totalPages,
  }) = _OrderListResultImpl;

  factory OrderListResult.fromJson(Map<String, dynamic> jsonSerialization) {
    return OrderListResult(
      orders: _i3.Protocol().deserialize<List<_i2.ShopOrder>>(
        jsonSerialization['orders'],
      ),
      totalCount: jsonSerialization['totalCount'] as int,
      totalPages: jsonSerialization['totalPages'] as int,
    );
  }

  List<_i2.ShopOrder> orders;

  int totalCount;

  int totalPages;

  /// Returns a shallow copy of this [OrderListResult]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  OrderListResult copyWith({
    List<_i2.ShopOrder>? orders,
    int? totalCount,
    int? totalPages,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'OrderListResult',
      'orders': orders.toJson(valueToJson: (v) => v.toJson()),
      'totalCount': totalCount,
      'totalPages': totalPages,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'OrderListResult',
      'orders': orders.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'totalCount': totalCount,
      'totalPages': totalPages,
    };
  }

  @override
  String toString() {
    return _i1.SerializationManager.encode(this);
  }
}

class _OrderListResultImpl extends OrderListResult {
  _OrderListResultImpl({
    required List<_i2.ShopOrder> orders,
    required int totalCount,
    required int totalPages,
  }) : super._(
         orders: orders,
         totalCount: totalCount,
         totalPages: totalPages,
       );

  /// Returns a shallow copy of this [OrderListResult]
  /// with some or all fields replaced by the given arguments.
  @_i1.useResult
  @override
  OrderListResult copyWith({
    List<_i2.ShopOrder>? orders,
    int? totalCount,
    int? totalPages,
  }) {
    return OrderListResult(
      orders: orders ?? this.orders.map((e0) => e0.copyWith()).toList(),
      totalCount: totalCount ?? this.totalCount,
      totalPages: totalPages ?? this.totalPages,
    );
  }
}
