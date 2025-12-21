
class Coupon {
  final String id;
  final String code;
  final String discountType; // 'percentage' or 'fixed_amount'
  final double discountValue;
  final double minPurchaseAmount;
  final DateTime? startDate;
  final DateTime? endDate;
  final int? usageLimit;
  final int usageCount;
  final bool isActive;
  final DateTime? createdAt;
  final String? storeId;

  Coupon({
    required this.id,
    required this.code,
    required this.discountType,
    required this.discountValue,
    this.minPurchaseAmount = 0,
    this.startDate,
    this.endDate,
    this.usageLimit,
    this.usageCount = 0,
    this.isActive = true,
    this.createdAt,
    this.storeId,
  });

  factory Coupon.fromJson(Map<String, dynamic> json) {
    return Coupon(
      id: json['id'],
      code: json['code'],
      discountType: json['discount_type'],
      discountValue: (json['discount_value'] as num).toDouble(),
      minPurchaseAmount: (json['min_purchase_amount'] as num?)?.toDouble() ?? 0,
      startDate: json['start_date'] != null ? DateTime.parse(json['start_date']) : null,
      endDate: json['end_date'] != null ? DateTime.parse(json['end_date']) : null,
      usageLimit: json['usage_limit'],
      usageCount: json['usage_count'] ?? 0,
      isActive: json['is_active'] ?? true,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
      storeId: json['store_id'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'discount_type': discountType,
      'discount_value': discountValue,
      'min_purchase_amount': minPurchaseAmount,
      'start_date': startDate?.toIso8601String(),
      'end_date': endDate?.toIso8601String(),
      'usage_limit': usageLimit,
      'is_active': isActive,
      'store_id': storeId,
    };
  }

  Coupon copyWith({
    String? code,
    String? discountType,
    double? discountValue,
    double? minPurchaseAmount,
    DateTime? startDate,
    DateTime? endDate,
    int? usageLimit,
    bool? isActive,
    String? storeId,
  }) {
    return Coupon(
      id: id,
      code: code ?? this.code,
      discountType: discountType ?? this.discountType,
      discountValue: discountValue ?? this.discountValue,
      minPurchaseAmount: minPurchaseAmount ?? this.minPurchaseAmount,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      usageLimit: usageLimit ?? this.usageLimit,
      usageCount: usageCount,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt,
      storeId: storeId ?? this.storeId,
    );
  }
}
