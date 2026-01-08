import 'package:buhar_server_client/buhar_server_client.dart';

extension ProductX on Product {
  int get lowStockThreshold => 10; // Default threshold

  bool get isLowStock => stockQuantity <= lowStockThreshold;
  
  bool get isOutOfStock => stockQuantity <= 0 || stockStatus == StockStatus.outOfStock;
  
  double? get discountPercentage {
    if (comparePrice != null && comparePrice! > price) {
      return ((comparePrice! - price) / comparePrice! * 100);
    }
    return null;
  }

  // Helper to handle specifications until added to model if missing, or just alias
  // Map<String, String>? get specs => specifications; 
}
