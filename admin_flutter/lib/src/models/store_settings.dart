class StoreSettings {
  final int id;
  final double minOrderAmount;
  final int maxItemsPerOrder;
  final bool maintenanceMode;
  final bool reviewsRequirePurchase;

  StoreSettings({
    required this.id,
    required this.minOrderAmount,
    required this.maxItemsPerOrder,
    required this.maintenanceMode,
    required this.reviewsRequirePurchase,
  });

  factory StoreSettings.fromJson(Map<String, dynamic> json) {
    return StoreSettings(
      id: json['id'] as int,
      minOrderAmount: (json['min_order_amount'] as num?)?.toDouble() ?? 0.0,
      maxItemsPerOrder: json['max_items_per_order'] as int? ?? 100,
      maintenanceMode: json['maintenance_mode'] as bool? ?? false,
      reviewsRequirePurchase: json['reviews_require_purchase'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'min_order_amount': minOrderAmount,
      'max_items_per_order': maxItemsPerOrder,
      'maintenance_mode': maintenanceMode,
      'reviews_require_purchase': reviewsRequirePurchase,
    };
  }
}
