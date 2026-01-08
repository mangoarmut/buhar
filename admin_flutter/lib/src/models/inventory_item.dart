import 'package:buhar_server_client/buhar_server_client.dart';


class InventoryItem {
  final String id;
  final String warehouseId;
  final String productId;
  final String? productVariantId;
  final int quantity;
  final DateTime? updatedAt;
  
  // Expanded data
  final String? warehouseName;
  final Product? product;
  final ProductVariant? variant;

  InventoryItem({
    required this.id,
    required this.warehouseId,
    required this.productId,
    this.productVariantId,
    required this.quantity,
    this.updatedAt,
    this.warehouseName,
    this.product,
    this.variant,
  });

  factory InventoryItem.fromJson(Map<String, dynamic> json) {
    return InventoryItem(
      id: json['id'] as String,
      warehouseId: json['warehouse_id'] as String,
      productId: json['product_id'] as String,
      productVariantId: json['product_variant_id'] as String?,
      quantity: json['quantity'] as int? ?? 0,
      updatedAt: json['updated_at'] != null 
          ? DateTime.parse(json['updated_at']) 
          : null,
      warehouseName: json['warehouse'] != null 
          ? (json['warehouse'] as Map<String, dynamic>)['name'] 
          : null,
      product: json['product'] != null 
          ? Product.fromJson(json['product'] as Map<String, dynamic>) 
          : null,
      variant: json['variant'] != null 
          ? ProductVariant.fromJson(json['variant'] as Map<String, dynamic>) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'warehouse_id': warehouseId,
      'product_id': productId,
      'product_variant_id': productVariantId,
      'quantity': quantity,
    };
  }
}
