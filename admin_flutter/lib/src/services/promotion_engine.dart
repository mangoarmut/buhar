import 'package:collection/collection.dart';
import '../models/models.dart';
import '../repositories/promotion_repository.dart';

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

  Future<PromotionResult> calculate(List<CartItem> items, {String? couponCode}) async {
    double subtotal = 0;
    for (var item in items) {
      subtotal += item.subtotal;
    }

    double totalDiscount = 0;
    List<String> discounts = [];

    // Fetch active promotions
    final allPromos = await _repo.getPromotions();
    final activePromos = allPromos.where((p) => p.isActive).toList();

    // 1. Buy X Get Y Logic (Cheapest Item Free)
    for (var promo in activePromos.where((p) => p.type == 'buy_x_get_y')) {
      final buyQty = promo.config['buy_qty'] as int? ?? 0;
      final getQty = promo.config['get_qty'] as int? ?? 0;

      if (buyQty > 0 && getQty > 0) {
        int totalItemsInCart = items.fold(0, (sum, item) => sum + item.quantity);
        int setSize = buyQty + getQty;
        
        if (totalItemsInCart >= setSize) {
          int eligibleSets = totalItemsInCart ~/ setSize;
          int itemsToDiscount = eligibleSets * getQty;

          if (itemsToDiscount > 0) {
             // Expand all items to find the cheapest ones
             List<double> allPrices = [];
             for (var item in items) {
               for(int i=0; i<item.quantity; i++) allPrices.add(item.product.price ?? 0);
             }
             allPrices.sort(); // Cheapest first

             double currentPromoDiscount = 0;
             for(int i=0; i<itemsToDiscount; i++) {
               currentPromoDiscount += allPrices[i];
             }

             if (currentPromoDiscount > 0) {
               totalDiscount += currentPromoDiscount;
               discounts.add('${promo.name}: -${currentPromoDiscount.toStringAsFixed(2)} TL');
             }
          }
        }
      }
    }

    // Calculate intermediate total for Spending Goal
    double intermediateTotal = subtotal - totalDiscount;

    // 2. Spending Goal Logic
    for (var promo in activePromos.where((p) => p.type == 'spending_goal')) {
      final amount = (promo.config['amount'] as num?)?.toDouble() ?? 0;
      final disc = (promo.config['discount_amount'] as num?)?.toDouble() ?? 0;
      
      if (intermediateTotal >= amount) {
        totalDiscount += disc;
        intermediateTotal -= disc;
        discounts.add('${promo.name}: -${disc.toStringAsFixed(2)} TL');
      }
    }

    // 3. App Download / Coupon Logic
    if (couponCode != null && couponCode.isNotEmpty) {
       final promo = activePromos.firstWhereOrNull(
         (p) => p.type == 'app_download_bonus' && p.config['coupon_code'] == couponCode
       );
       
       if (promo != null) {
          final percent = (promo.config['discount_percent'] as num?)?.toDouble() ?? 0;
          final discount = intermediateTotal * (percent / 100);
          totalDiscount += discount;
          discounts.add('${promo.name}: -${discount.toStringAsFixed(2)} TL');
       }
    }

    // 4. Percentage Discount (Bayram/Special Day)
    // Applies to the REMAINING total (after spending goal/coupons? Or before? 
    // Usually Coupons are last. Let's apply this BEFORE coupons, or concurrently with Spending Goal?
    // Let's apply it last for "Stacking". Or apply it to intermediate.
    for (var promo in activePromos.where((p) => p.type == 'percentage_discount')) {
       final percent = (promo.config['discount_percent'] as num?)?.toDouble() ?? 0;
       
       // Calc discount on CURRENT intermediate total
       final discount = intermediateTotal * (percent / 100);
       totalDiscount += discount;
       intermediateTotal -= discount;
       discounts.add('${promo.name}: -${discount.toStringAsFixed(2)} TL');
    }

    return PromotionResult(
      originalTotal: subtotal,
      discountAmount: totalDiscount,
      finalTotal: subtotal - totalDiscount,
      appliedPromotions: discounts,
    );
  }
}
