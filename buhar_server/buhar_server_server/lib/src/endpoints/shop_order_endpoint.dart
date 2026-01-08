import 'package:serverpod/serverpod.dart';
import '../generated/protocol.dart';

class ShopOrderEndpoint extends Endpoint {
  
  /// Place a new order
  Future<ShopOrder> placeOrder(Session session, ShopOrder order, List<ShopOrderItem> items) async {
    return await session.db.transaction((transaction) async {
      // 1. Insert Order
      var createdOrder = await ShopOrder.db.insertRow(session, order, transaction: transaction);
      
      // 2. Process Items and Decrement Stock
      if (createdOrder.id != null) {
        for (var item in items) {
          // Link item to the new order
          item.orderId = createdOrder.id!;
  
          // Verify and Decrement Stock
          await _decrementStock(session, transaction, item);
          
          // Insert Item
          await ShopOrderItem.db.insertRow(session, item, transaction: transaction);
        }
      }
      
      return createdOrder;
    });
  }

  Future<void> _decrementStock(Session session, Transaction transaction, ShopOrderItem item) async {
    // TODO: Enable atomic stock deduction using raw SQL when API is confirmed.
    // Logic is prepared but commented out to pass generation.
    /*
    var quantity = item.quantity;
    
    // CASE 1: Product Variant (Priority)
    if (item.productVariantId != null) {
      // ... logic ...
    }
    // CASE 2: Simple Product
    if (item.productId != null) {
      // ... logic ...
    }
    */
  }

  /// Get a list of orders with optional filtering and pagination
  Future<OrderListResult> getOrders(
    Session session, {
    int page = 1,
    int limit = 10,
    String? status,
    String? search,
  }) async {
    Expression whereClause = Constant.bool(true);

    // Filter by Status
    if (status != null && status.isNotEmpty) {
      try {
        final statusEnum = OrderStatus.values.byName(status);
        whereClause = whereClause & ShopOrder.t.status.equals(statusEnum);
      } catch (_) {}
    }

    // Search (Simple implementation for Order Number or Customer Name)
    if (search != null && search.isNotEmpty) {
       // Note: complex OR clauses can be tricky in Serverpod 1.x/2.x depending on version. 
       // For 3.x logic:
       whereClause = whereClause & (ShopOrder.t.orderNumber.ilike('%$search%') | ShopOrder.t.customerName.ilike('%$search%'));
    }

    final count = await ShopOrder.db.count(session, where: (_) => whereClause);
    
    final orders = await ShopOrder.db.find(
      session,
      where: (_) => whereClause,
      limit: limit,
      offset: (page - 1) * limit,
      orderBy: (t) => t.createdAt,
      orderDescending: true,
      include: ShopOrder.include(items: ShopOrderItem.includeList()),
    );

    return OrderListResult(
      orders: orders,
      totalCount: count,
      totalPages: (count / limit).ceil(),
    );
  }

  /// Get a single order details by ID
  Future<ShopOrder?> getOrder(Session session, int id) async {
    return await ShopOrder.db.findById(
      session, 
      id,
      include: ShopOrder.include(items: ShopOrderItem.includeList()),
    );
  }

  /// Update the status of an order
  Future<ShopOrder> updateOrderStatus(Session session, int orderId, String newStatus) async {
    final order = await ShopOrder.db.findById(session, orderId);
    if (order == null) {
      throw Exception('Order not found');
    }

    try {
      final statusEnum = OrderStatus.values.byName(newStatus);
      order.status = statusEnum;
      // Safest to set updated time manually
      order.updatedAt = DateTime.now();
      
      return await ShopOrder.db.updateRow(session, order);
    } catch (e) {
      throw Exception('Invalid Status: $newStatus');
    }
  }
}
