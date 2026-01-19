
import 'order_item.dart';

enum OrderStatus {
  pending,
  confirmed,
  processing,
  shipped,
  delivered,
  completed,
  cancelled,
  refunded;

  String get label {
    switch (this) {
      case OrderStatus.pending: return 'Beklemede';
      case OrderStatus.confirmed: return 'Onaylandı';
      case OrderStatus.processing: return 'Hazırlanıyor';
      case OrderStatus.shipped: return 'Kargoda';
      case OrderStatus.delivered: return 'Teslim Edildi';
      case OrderStatus.completed: return 'Tamamlandı';
      case OrderStatus.cancelled: return 'İptal';
      case OrderStatus.refunded: return 'İade';
    }
  }
}

class ShopOrder {

  final String id;
  final String orderNumber;
  final String customerName;
  final String customerEmail;
  final String customerPhone;
  final Map<String, dynamic> shippingAddress;
  final String paymentMethod;
  final double subtotal;
  final double shippingCost;
  final double doorFee;
  final double discountAmount;
  final String? couponCode;
  final double total;
  String status;
  final String? notes;
  final String? shippingCompany;
  final String? trackingNumber;
  final String? userId;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final List<OrderItem>? items;

  ShopOrder({
    required this.id,
    required this.orderNumber,
    required this.customerName,
    required this.customerEmail,
    required this.customerPhone,
    required this.shippingAddress,
    this.paymentMethod = 'transfer',
    required this.subtotal,
    this.shippingCost = 0,
    this.doorFee = 0,
    this.discountAmount = 0,
    this.couponCode,
    required this.total,
    this.status = 'pending',
    this.notes,
    this.shippingCompany,
    this.trackingNumber,
    this.userId,
    this.createdAt,
    this.updatedAt,
    this.items,
  });

  factory ShopOrder.fromJson(Map<String, dynamic> json) {
    return ShopOrder(
      id: json['id'] as String,
      orderNumber: json['order_number'] as String,
      customerName: json['customer_name'] as String,
      customerEmail: json['customer_email'] as String,
      customerPhone: json['customer_phone'] as String,
      shippingAddress: json['shipping_address'] as Map<String, dynamic>,
      paymentMethod: json['payment_method'] as String? ?? 'transfer',
      subtotal: (json['subtotal'] as num).toDouble(),
      shippingCost: (json['shipping_cost'] as num?)?.toDouble() ?? 0,
      doorFee: (json['door_fee'] as num?)?.toDouble() ?? 0,
      discountAmount: (json['discount_amount'] as num?)?.toDouble() ?? 0,
      couponCode: json['coupon_code'] as String?,
      total: (json['total'] as num).toDouble(),
      status: json['status'] as String? ?? 'pending',
      notes: json['notes'] as String?,
      shippingCompany: json['shipping_company'] as String?,
      trackingNumber: json['tracking_number'] as String?,
      userId: json['user_id'] as String?,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : null,
      items: json['order_items'] != null
          ? (json['order_items'] as List).map((e) => OrderItem.fromJson(e)).toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'order_number': orderNumber,
      'customer_name': customerName,
      'customer_email': customerEmail,
      'customer_phone': customerPhone,
      'shipping_address': shippingAddress,
      'payment_method': paymentMethod,
      'subtotal': subtotal,
      'shipping_cost': shippingCost,
      'door_fee': doorFee,
      'discount_amount': discountAmount,
      'coupon_code': couponCode,
      'total': total,
      'status': status,
      'notes': notes,
      'shipping_company': shippingCompany,
      'tracking_number': trackingNumber,
      'user_id': userId,
    };
  }

  // Status helpers
  OrderStatus get statusEnum {
     try {
       return OrderStatus.values.byName(status);
     } catch (_) {
       return OrderStatus.pending;
     }
  }

  set statusEnum(OrderStatus s) {
    status = s.name;
  }

  String get statusLabel => statusEnum.label;

  bool get isActive => !['cancelled', 'refunded', 'completed', 'delivered'].contains(status);
}

