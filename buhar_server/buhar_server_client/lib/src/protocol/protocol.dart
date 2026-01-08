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
import 'app_notification.dart' as _i2;
import 'brand.dart' as _i3;
import 'category.dart' as _i4;
import 'device_token.dart' as _i5;
import 'greetings/greeting.dart' as _i6;
import 'order_list_result.dart' as _i7;
import 'order_status.dart' as _i8;
import 'product.dart' as _i9;
import 'product_variant.dart' as _i10;
import 'profile.dart' as _i11;
import 'shop_order.dart' as _i12;
import 'shop_order_item.dart' as _i13;
import 'stock_status.dart' as _i14;
import 'store.dart' as _i15;
import 'store_settings.dart' as _i16;
import 'package:buhar_server_client/src/protocol/brand.dart' as _i17;
import 'package:buhar_server_client/src/protocol/category.dart' as _i18;
import 'package:buhar_server_client/src/protocol/app_notification.dart' as _i19;
import 'package:buhar_server_client/src/protocol/product.dart' as _i20;
import 'package:buhar_server_client/src/protocol/shop_order_item.dart' as _i21;
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    as _i22;
import 'package:serverpod_auth_client/serverpod_auth_client.dart' as _i23;
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _i24;
export 'app_notification.dart';
export 'brand.dart';
export 'category.dart';
export 'device_token.dart';
export 'greetings/greeting.dart';
export 'order_list_result.dart';
export 'order_status.dart';
export 'product.dart';
export 'product_variant.dart';
export 'profile.dart';
export 'shop_order.dart';
export 'shop_order_item.dart';
export 'stock_status.dart';
export 'store.dart';
export 'store_settings.dart';
export 'client.dart';

class Protocol extends _i1.SerializationManager {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._();

  static String? getClassNameFromObjectJson(dynamic data) {
    if (data is! Map) return null;
    final className = data['__className__'] as String?;
    return className;
  }

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;

    final dataClassName = getClassNameFromObjectJson(data);
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on FormatException catch (_) {
        // If the className is not recognized (e.g., older client receiving
        // data with a new subtype), fall back to deserializing without the
        // className, using the expected type T.
      }
    }

    if (t == _i2.AppNotification) {
      return _i2.AppNotification.fromJson(data) as T;
    }
    if (t == _i3.Brand) {
      return _i3.Brand.fromJson(data) as T;
    }
    if (t == _i4.Category) {
      return _i4.Category.fromJson(data) as T;
    }
    if (t == _i5.DeviceToken) {
      return _i5.DeviceToken.fromJson(data) as T;
    }
    if (t == _i6.Greeting) {
      return _i6.Greeting.fromJson(data) as T;
    }
    if (t == _i7.OrderListResult) {
      return _i7.OrderListResult.fromJson(data) as T;
    }
    if (t == _i8.OrderStatus) {
      return _i8.OrderStatus.fromJson(data) as T;
    }
    if (t == _i9.Product) {
      return _i9.Product.fromJson(data) as T;
    }
    if (t == _i10.ProductVariant) {
      return _i10.ProductVariant.fromJson(data) as T;
    }
    if (t == _i11.Profile) {
      return _i11.Profile.fromJson(data) as T;
    }
    if (t == _i12.ShopOrder) {
      return _i12.ShopOrder.fromJson(data) as T;
    }
    if (t == _i13.ShopOrderItem) {
      return _i13.ShopOrderItem.fromJson(data) as T;
    }
    if (t == _i14.StockStatus) {
      return _i14.StockStatus.fromJson(data) as T;
    }
    if (t == _i15.Store) {
      return _i15.Store.fromJson(data) as T;
    }
    if (t == _i16.StoreSettings) {
      return _i16.StoreSettings.fromJson(data) as T;
    }
    if (t == _i1.getType<_i2.AppNotification?>()) {
      return (data != null ? _i2.AppNotification.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i3.Brand?>()) {
      return (data != null ? _i3.Brand.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i4.Category?>()) {
      return (data != null ? _i4.Category.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i5.DeviceToken?>()) {
      return (data != null ? _i5.DeviceToken.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i6.Greeting?>()) {
      return (data != null ? _i6.Greeting.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i7.OrderListResult?>()) {
      return (data != null ? _i7.OrderListResult.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i8.OrderStatus?>()) {
      return (data != null ? _i8.OrderStatus.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i9.Product?>()) {
      return (data != null ? _i9.Product.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i10.ProductVariant?>()) {
      return (data != null ? _i10.ProductVariant.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i11.Profile?>()) {
      return (data != null ? _i11.Profile.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i12.ShopOrder?>()) {
      return (data != null ? _i12.ShopOrder.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i13.ShopOrderItem?>()) {
      return (data != null ? _i13.ShopOrderItem.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i14.StockStatus?>()) {
      return (data != null ? _i14.StockStatus.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i15.Store?>()) {
      return (data != null ? _i15.Store.fromJson(data) : null) as T;
    }
    if (t == _i1.getType<_i16.StoreSettings?>()) {
      return (data != null ? _i16.StoreSettings.fromJson(data) : null) as T;
    }
    if (t == List<_i12.ShopOrder>) {
      return (data as List).map((e) => deserialize<_i12.ShopOrder>(e)).toList()
          as T;
    }
    if (t == List<String>) {
      return (data as List).map((e) => deserialize<String>(e)).toList() as T;
    }
    if (t == _i1.getType<List<String>?>()) {
      return (data != null
              ? (data as List).map((e) => deserialize<String>(e)).toList()
              : null)
          as T;
    }
    if (t == List<_i10.ProductVariant>) {
      return (data as List)
              .map((e) => deserialize<_i10.ProductVariant>(e))
              .toList()
          as T;
    }
    if (t == _i1.getType<List<_i10.ProductVariant>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_i10.ProductVariant>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<_i13.ShopOrderItem>) {
      return (data as List)
              .map((e) => deserialize<_i13.ShopOrderItem>(e))
              .toList()
          as T;
    }
    if (t == _i1.getType<List<_i13.ShopOrderItem>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_i13.ShopOrderItem>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == List<_i17.Brand>) {
      return (data as List).map((e) => deserialize<_i17.Brand>(e)).toList()
          as T;
    }
    if (t == List<_i18.Category>) {
      return (data as List).map((e) => deserialize<_i18.Category>(e)).toList()
          as T;
    }
    if (t == List<_i19.AppNotification>) {
      return (data as List)
              .map((e) => deserialize<_i19.AppNotification>(e))
              .toList()
          as T;
    }
    if (t == List<_i20.Product>) {
      return (data as List).map((e) => deserialize<_i20.Product>(e)).toList()
          as T;
    }
    if (t == List<_i21.ShopOrderItem>) {
      return (data as List)
              .map((e) => deserialize<_i21.ShopOrderItem>(e))
              .toList()
          as T;
    }
    try {
      return _i22.Protocol().deserialize<T>(data, t);
    } on _i1.DeserializationTypeNotFoundException catch (_) {}
    try {
      return _i23.Protocol().deserialize<T>(data, t);
    } on _i1.DeserializationTypeNotFoundException catch (_) {}
    try {
      return _i24.Protocol().deserialize<T>(data, t);
    } on _i1.DeserializationTypeNotFoundException catch (_) {}
    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _i2.AppNotification => 'AppNotification',
      _i3.Brand => 'Brand',
      _i4.Category => 'Category',
      _i5.DeviceToken => 'DeviceToken',
      _i6.Greeting => 'Greeting',
      _i7.OrderListResult => 'OrderListResult',
      _i8.OrderStatus => 'OrderStatus',
      _i9.Product => 'Product',
      _i10.ProductVariant => 'ProductVariant',
      _i11.Profile => 'Profile',
      _i12.ShopOrder => 'ShopOrder',
      _i13.ShopOrderItem => 'ShopOrderItem',
      _i14.StockStatus => 'StockStatus',
      _i15.Store => 'Store',
      _i16.StoreSettings => 'StoreSettings',
      _ => null,
    };
  }

  @override
  String? getClassNameForObject(Object? data) {
    String? className = super.getClassNameForObject(data);
    if (className != null) return className;

    if (data is Map<String, dynamic> && data['__className__'] is String) {
      return (data['__className__'] as String).replaceFirst(
        'buhar_server.',
        '',
      );
    }

    switch (data) {
      case _i2.AppNotification():
        return 'AppNotification';
      case _i3.Brand():
        return 'Brand';
      case _i4.Category():
        return 'Category';
      case _i5.DeviceToken():
        return 'DeviceToken';
      case _i6.Greeting():
        return 'Greeting';
      case _i7.OrderListResult():
        return 'OrderListResult';
      case _i8.OrderStatus():
        return 'OrderStatus';
      case _i9.Product():
        return 'Product';
      case _i10.ProductVariant():
        return 'ProductVariant';
      case _i11.Profile():
        return 'Profile';
      case _i12.ShopOrder():
        return 'ShopOrder';
      case _i13.ShopOrderItem():
        return 'ShopOrderItem';
      case _i14.StockStatus():
        return 'StockStatus';
      case _i15.Store():
        return 'Store';
      case _i16.StoreSettings():
        return 'StoreSettings';
    }
    className = _i22.Protocol().getClassNameForObject(data);
    if (className != null) {
      return 'serverpod_auth_idp.$className';
    }
    className = _i23.Protocol().getClassNameForObject(data);
    if (className != null) {
      return 'serverpod_auth.$className';
    }
    className = _i24.Protocol().getClassNameForObject(data);
    if (className != null) {
      return 'serverpod_auth_core.$className';
    }
    return null;
  }

  @override
  dynamic deserializeByClassName(Map<String, dynamic> data) {
    var dataClassName = data['className'];
    if (dataClassName is! String) {
      return super.deserializeByClassName(data);
    }
    if (dataClassName == 'AppNotification') {
      return deserialize<_i2.AppNotification>(data['data']);
    }
    if (dataClassName == 'Brand') {
      return deserialize<_i3.Brand>(data['data']);
    }
    if (dataClassName == 'Category') {
      return deserialize<_i4.Category>(data['data']);
    }
    if (dataClassName == 'DeviceToken') {
      return deserialize<_i5.DeviceToken>(data['data']);
    }
    if (dataClassName == 'Greeting') {
      return deserialize<_i6.Greeting>(data['data']);
    }
    if (dataClassName == 'OrderListResult') {
      return deserialize<_i7.OrderListResult>(data['data']);
    }
    if (dataClassName == 'OrderStatus') {
      return deserialize<_i8.OrderStatus>(data['data']);
    }
    if (dataClassName == 'Product') {
      return deserialize<_i9.Product>(data['data']);
    }
    if (dataClassName == 'ProductVariant') {
      return deserialize<_i10.ProductVariant>(data['data']);
    }
    if (dataClassName == 'Profile') {
      return deserialize<_i11.Profile>(data['data']);
    }
    if (dataClassName == 'ShopOrder') {
      return deserialize<_i12.ShopOrder>(data['data']);
    }
    if (dataClassName == 'ShopOrderItem') {
      return deserialize<_i13.ShopOrderItem>(data['data']);
    }
    if (dataClassName == 'StockStatus') {
      return deserialize<_i14.StockStatus>(data['data']);
    }
    if (dataClassName == 'Store') {
      return deserialize<_i15.Store>(data['data']);
    }
    if (dataClassName == 'StoreSettings') {
      return deserialize<_i16.StoreSettings>(data['data']);
    }
    if (dataClassName.startsWith('serverpod_auth_idp.')) {
      data['className'] = dataClassName.substring(19);
      return _i22.Protocol().deserializeByClassName(data);
    }
    if (dataClassName.startsWith('serverpod_auth.')) {
      data['className'] = dataClassName.substring(15);
      return _i23.Protocol().deserializeByClassName(data);
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      data['className'] = dataClassName.substring(20);
      return _i24.Protocol().deserializeByClassName(data);
    }
    return super.deserializeByClassName(data);
  }
}
