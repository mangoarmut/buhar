
import '../models/models.dart';
import '../repositories/promotion_repository.dart';

class CartItem {
  final Product product;
  int quantity;

  CartItem({required this.product, this.quantity = 1});

  double get subtotal => (product.price ?? 0) * quantity;
}

class PromotionResult {
  final double originalTotal;
  final double discountAmount;
  final double finalTotal;
  final List<String> appliedPromotions;

  PromotionResult({
    required this.originalTotal,
    required this.discountAmount,
    required this.finalTotal,
    required this.appliedPromotions,
  });
}

class PromotionEngine {
  final PromotionRepository _repo = PromotionRepository();

  Future<PromotionResult> calculate(List<CartItem> items) async {
    double subtotal = 0;
    for (var item in items) {
      subtotal += item.subtotal;
    }

    double totalDiscount = 0;
    List<String> discounts = [];

    // Fetch active promotions
    final allPromos = await _repo.getPromotions();
    final activePromos = allPromos.where((p) => p.isActive).toList();

    for (var promo in activePromos) {
      if (promo.type == 'buy_x_get_y') {
        final buyQty = promo.config['buy_qty'] as int? ?? 0;
        final getQty = promo.config['get_qty'] as int? ?? 0;

        if (buyQty > 0 && getQty > 0) {
          // Flatten items to find eligible ones (simple logic: all products eligible)
          // In complex apps, we might check categories. 
          // Here, we check global cart item count? 
          // Rule: "Buy X items, get Y cheapest items free" across the WHOLE cart? 
          // Usually applied per product or category. 
          // Let's assume GLOBAL match for now for simplicity or Per Product if simpler.
          
          // Let's go with: Check EACH item line. If qty >= buyQty, deduct Y * price.
          // BUT usually "Buy 3 T-shirts get 1 free" applies to a mix. 
          // Let's stick to Simple: Per Cart Item Line.
          
          for (var item in items) {
             if (item.quantity >= buyQty) {
                // How many sets of X?
                // Example: Buy 5 Get 1. Qty 10 => Get 2 free.
                // Formula: free_count = (qty / buyQty).floor() * getQty
                // Wait, "Buy 5 Get 1" usually means "Total 6 items, pay for 5".
                // Let's assume config means: "If you have X items in cart, Y are free".
                
                // Let's assume standard retail: "Buy X, Pay for X-Y". Total X items involved.
                // Or "Buy X, Get Y EXTRA". 
                // Let's stick to what I wrote in UI: "5 Al 1 Öde" -> 5 items total, 1 is free.
                
                final freeSets = (item.quantity / buyQty).floor();
                final freeQty = freeSets * getQty;
                
                if (freeQty > 0) {
                  final discount = freeQty * (item.product.price ?? 0);
                  totalDiscount += discount;
                  discounts.add('${promo.name}: -${discount.toStringAsFixed(2)} TL');
                }
             }
          }
        }
      } else if (promo.type == 'spending_goal') {
        final amount = (promo.config['amount'] as num?)?.toDouble() ?? 0;
        final disc = (promo.config['discount_amount'] as num?)?.toDouble() ?? 0;
        
        if (subtotal >= amount) {
          totalDiscount += disc;
          discounts.add('${promo.name}: -${disc.toStringAsFixed(2)} TL');
        }
      }
    }

    return PromotionResult(
      originalTotal: subtotal,
      discountAmount: totalDiscount,
      finalTotal: subtotal - totalDiscount,
      appliedPromotions: discounts,
    );
  }
}
