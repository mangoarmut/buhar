import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/order.dart';

class OrderRepository {
  final SupabaseClient _client = Supabase.instance.client;

  /// Get paginated orders with items
  Future<List<Order>> getOrders({
    int page = 1,
    int limit = 20,
    String? status,
    String? search,
    String orderBy = 'created_at',
    bool ascending = false,
  }) async {
    var query = _client.from('orders').select('*, order_items(*)');

    // Apply filters
    if (status != null && status.isNotEmpty) {
      query = query.eq('status', status);
    }
    if (search != null && search.isNotEmpty) {
      query = query.or('order_number.ilike.%$search%,customer_name.ilike.%$search%');
    }

    // Apply pagination and ordering
    final offset = (page - 1) * limit;
    final response = await query
        .order(orderBy, ascending: ascending)
        .range(offset, offset + limit - 1);

    return (response as List).map((e) => Order.fromJson(e)).toList();
  }

  /// Get recent orders (for dashboard)
  Future<List<Order>> getRecent({int limit = 5}) async {
    final response = await _client
        .from('orders')
        .select('*, order_items(*)')
        .order('created_at', ascending: false)
        .limit(limit);

    return (response as List).map((e) => Order.fromJson(e)).toList();
  }

  /// Get single order by ID
  Future<Order?> getById(String id) async {
    final response = await _client
        .from('orders')
        .select('*, order_items(*)')
        .eq('id', id)
        .maybeSingle();

    return response != null ? Order.fromJson(response) : null;
  }

  /// Get order counts by status
  Future<Map<String, int>> getStatusCounts() async {
    final response = await _client.from('orders').select('status');
    
    final Map<String, int> counts = {
      'pending': 0,
      'processing': 0,
      'shipped': 0,
      'delivered': 0,
      'completed': 0,
      'cancelled': 0,
    };
    
    for (final row in response as List) {
      final status = row['status'] as String;
      counts[status] = (counts[status] ?? 0) + 1;
    }
    
    return counts;
  }

  /// Get active orders count
  Future<int> getActiveCount() async {
    final response = await _client
        .from('orders')
        .select('id')
        .inFilter('status', ['pending', 'confirmed', 'processing', 'shipped']);

    return (response as List).length;
  }

  /// Update order status
  Future<void> updateStatus(String id, String status) async {
    await _client.from('orders').update({
      'status': status,
      'updated_at': DateTime.now().toIso8601String(),
    }).eq('id', id);
  }

  /// Get total revenue
  Future<double> getTotalRevenue() async {
    final response = await _client
        .from('orders')
        .select('total')
        .neq('status', 'cancelled')
        .neq('status', 'refunded');

    double total = 0;
    for (final row in response as List) {
      total += (row['total'] as num).toDouble();
    }
    return total;
  }
}
