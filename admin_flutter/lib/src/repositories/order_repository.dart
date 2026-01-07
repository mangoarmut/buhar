import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/order.dart';

class OrderRepository {
  final SupabaseClient _client = Supabase.instance.client;
  
  // Debounce map: "orderId:status" -> DateTime
  static final Map<String, DateTime> _lastNotification = {};

  // ... (existing methods)

  /// Update order status and send notification
  Future<void> updateStatus(String id, String status) async {
    // 1. Update Database
    await _client.from('orders').update({
      'status': status,
      'updated_at': DateTime.now().toIso8601String(),
    }).eq('id', id);

    // 2. Trigger Notification (Fire & Forget)
    _sendOrderNotification(id, status).catchError((e) {
      print('Notification Error: $e');
    });
  }

  Future<void> _sendOrderNotification(String orderId, String status) async {
    // Debounce check
    final debounceKey = '$orderId:$status';
    final lastTime = _lastNotification[debounceKey];
    if (lastTime != null && DateTime.now().difference(lastTime).inSeconds < 10) {
      print('Notification Skipped (Debounce): Duplicate call for $debounceKey');
      return;
    }
    _lastNotification[debounceKey] = DateTime.now();

    try {
      // Fetch Order to get user_id and store_id
      final orderData = await _client.from('orders').select('user_id, store_id, order_number').eq('id', orderId).single();
      final userId = orderData['user_id'] as String?;
      final storeId = orderData['store_id'] as String?;
      final orderNumber = orderData['order_number'] as String;

      if (userId == null) {
        print('Notification Skipped: Order $orderNumber has no User ID (Guest?)');
        return;
      }
      if (storeId == null) {
        print('Notification Skipped: Order $orderNumber has no Store ID');
        return;
      }

      // Fetch Store Settings (Not strictly needed for VAPID if we use the default secret, but good for future)
      // For VAPID, we don't need OneSignal keys.
      
      // Prepare Message
      String title = 'Sipariş Durumu Güncellendi';
      String message = 'Siparişiniz #$orderNumber güncellendi: $status';

      switch (status) {
        case 'processing':
          message = '📦 Siparişiniz #$orderNumber hazırlanıyor.';
          break;
        case 'shipped':
          message = '🚚 Siparişiniz #$orderNumber kargoya verildi!';
          break;
        case 'delivered':
          message = '🎉 Siparişiniz #$orderNumber teslim edildi.';
          break;
        case 'cancelled':
          message = '❌ Siparişiniz #$orderNumber iptal edildi.';
          break;
      }

      // Dynamic URL: Localhost for Debug, Live for Release
      final proxyUrl = Uri.parse(kReleaseMode 
          ? 'https://hlwlikit.com/api/push/send' 
          : 'http://localhost:3001/api/push/send');
      // Ideally this should be in secure storage or headers
      const pushSecret = 'hlwlikit-push-secret'; 

      final headers = {
        'Content-Type': 'application/json; charset=utf-8',
        'Authorization': 'Bearer $pushSecret',
      };
      
      final body = jsonEncode({
        'userId': userId,
        'title': title,
        'body': message,
        // 'url': '/account/orders/$orderId', // Deep link
      });

      print('Sending Push to $proxyUrl for User $userId');
      final response = await http.post(proxyUrl, headers: headers, body: body);
      print('Push Response: ${response.statusCode} - ${response.body}');
      
    } catch (e) {
      print('Error sending notification: $e');
    }
  }
  Future<List<Order>> getOrders({
    int page = 1,
    int limit = 10,
    String? status,
    String? search,
    String orderBy = 'created_at',
    bool ascending = false,
    String? storeId,
    String? userId,
  }) async {
    var query = _client.from('orders').select('*, order_items(*)');

    // Apply filters
    if (storeId != null) {
      query = query.eq('store_id', storeId);
    }
    if (userId != null) {
      query = query.eq('user_id', userId);
    }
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
  Future<List<Order>> getRecent({int limit = 5, String? storeId}) async {
    var query = _client
        .from('orders')
        .select('*, order_items(*)');

    if (storeId != null) {
       query = query.eq('store_id', storeId);
    }

    final response = await query
        .order('created_at', ascending: false)
        .limit(limit);

    return (response as List).map((e) => Order.fromJson(e)).toList();
  }

  /// Get single order by ID
  Future<Order?> getById(String id, {String? storeId}) async {
     var query = _client
        .from('orders')
        .select('*, order_items(*)')
        .eq('id', id);

    if (storeId != null) {
      query = query.eq('store_id', storeId);
    }
        
    final response = await query.maybeSingle();

    return response != null ? Order.fromJson(response) : null;
  }

  /// Get order counts by status
  Future<Map<String, int>> getStatusCounts({String? storeId}) async {
    var query = _client.from('orders').select('status');
    if (storeId != null) {
      query = query.eq('store_id', storeId);
    }
    final response = await query;
    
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
  Future<int> getActiveCount({String? storeId}) async {
    var query = _client
        .from('orders')
        .select('id');
    
    if (storeId != null) {
      query = query.eq('store_id', storeId);
    }
    
    final response = await query.inFilter('status', ['pending', 'confirmed', 'processing', 'shipped']);

    return (response as List).length;
  }

  Future<int> getCount({String? status, String? storeId}) async {
    PostgrestFilterBuilder query = _client.from('orders').select('*'); // or .count(CountOption.exact)
    
    if (storeId != null) {
      query = query.eq('store_id', storeId);
    }
    
    if (status != null) {
      query = query.eq('status', status);
    }
    
    final response = await query.count(CountOption.exact);
    return response.count;
  }



  /// Update order notes
  Future<void> updateNotes(String id, String? notes) async {
    await _client.from('orders').update({
      'notes': notes,
      'updated_at': DateTime.now().toIso8601String(),
    }).eq('id', id);
  }

  /// Update shipping details
  Future<void> updateShipping(String id, String? company, String? trackingNumber) async {
    await _client.from('orders').update({
      'shipping_company': company,
      'tracking_number': trackingNumber,
      'status': 'shipped', // Automatically mark as shipped if tracking is entered
      'updated_at': DateTime.now().toIso8601String(),
    }).eq('id', id);
  }

  /// Get total revenue
  Future<double> getTotalRevenue({String? storeId}) async {
    var query = _client
        .from('orders')
        .select('total');
    
    if (storeId != null) {
      query = query.eq('store_id', storeId);
    }

    final response = await query
        .neq('status', 'cancelled')
        .neq('status', 'refunded');

    double total = 0;
    for (final row in response as List) {
      total += (row['total'] as num).toDouble();
    }
    return total;
  }
  /// Get daily sales for the last [days] days
  Future<List<Map<String, dynamic>>> getDailySales({int days = 7, String? storeId}) async {
    final startDate = DateTime.now().subtract(Duration(days: days));
    
    var query = _client
        .from('orders')
        .select('total, created_at')
        .gte('created_at', startDate.toIso8601String());

    if (storeId != null) {
      query = query.eq('store_id', storeId);
    }

    final response = await query
        .neq('status', 'cancelled')
        .neq('status', 'refunded')
        .order('created_at');

    // Group by date
    final Map<String, double> dailyTotals = {};
    
    // Initialize with 0 for all days
    for (int i = 0; i < days; i++) {
      final date = DateTime.now().subtract(Duration(days: i));
      final dateKey = "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
      dailyTotals[dateKey] = 0.0;
    }

    for (final row in response as List) {
      final createdAt = DateTime.parse(row['created_at']);
      final dateKey = "${createdAt.year}-${createdAt.month.toString().padLeft(2, '0')}-${createdAt.day.toString().padLeft(2, '0')}";
      final total = (row['total'] as num).toDouble();
      
      if (dailyTotals.containsKey(dateKey)) {
        dailyTotals[dateKey] = (dailyTotals[dateKey] ?? 0) + total;
      }
    }

    // Convert to list for chart
    return dailyTotals.entries.map((e) => {
      'date': e.key,
      'total': e.value,
    }).toList()
      ..sort((a, b) => (a['date'] as String).compareTo(b['date'] as String));
  }

  /// Get weekly sales (last 7 days) as simple list for sparkline
  Future<List<double>> getWeeklySales({String? storeId}) async {
    final dailySales = await getDailySales(days: 7, storeId: storeId);
    return dailySales.map((e) => (e['total'] as num).toDouble()).toList();
  }

  /// Get monthly sales for the last 12 months
  Future<List<Map<String, dynamic>>> getMonthlySales({String? storeId}) async {
    final now = DateTime.now();
    final startDate = DateTime(now.year - 1, now.month, 1);
    
    var query = _client
        .from('orders')
        .select('total, created_at')
        .gte('created_at', startDate.toIso8601String());

    if (storeId != null) {
      query = query.eq('store_id', storeId);
    }

    final response = await query
        .neq('status', 'cancelled')
        .neq('status', 'refunded')
        .order('created_at');

    // Group by month
    final Map<String, double> monthlyTotals = {};
    
    // Initialize last 12 months with 0
    for (int i = 0; i < 12; i++) {
      final date = DateTime(now.year, now.month - i, 1);
      final monthKey = "${date.year}-${date.month.toString().padLeft(2, '0')}";
      monthlyTotals[monthKey] = 0.0;
    }

    for (final row in response as List) {
      final createdAt = DateTime.parse(row['created_at']);
      final monthKey = "${createdAt.year}-${createdAt.month.toString().padLeft(2, '0')}";
      final total = (row['total'] as num).toDouble();
      
      if (monthlyTotals.containsKey(monthKey)) {
        monthlyTotals[monthKey] = (monthlyTotals[monthKey] ?? 0) + total;
      }
    }

    // Convert to list for chart (oldest first)
    final entries = monthlyTotals.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    
    return entries.map((e) => {
      'month': e.key,
      'total': e.value,
    }).toList();
  }

  /// Get monthly sales as simple list for chart
  Future<List<double>> getMonthlyRevenue({String? storeId}) async {
    final monthlySales = await getMonthlySales(storeId: storeId);
    return monthlySales.map((e) => (e['total'] as num).toDouble()).toList();
  }

  /// Get revenue for a specific period
  Future<double> getRevenueByPeriod({
    required DateTime startDate,
    required DateTime endDate,
    String? storeId,
  }) async {
    var query = _client
        .from('orders')
        .select('total')
        .gte('created_at', startDate.toIso8601String())
        .lte('created_at', endDate.toIso8601String());
    
    if (storeId != null) {
      query = query.eq('store_id', storeId);
    }

    final response = await query
        .neq('status', 'cancelled')
        .neq('status', 'refunded');

    double total = 0;
    for (final row in response as List) {
      total += (row['total'] as num).toDouble();
    }
    return total;
  }

  /// Get this month's revenue
  Future<double> getThisMonthRevenue({String? storeId}) async {
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    return getRevenueByPeriod(startDate: startOfMonth, endDate: now, storeId: storeId);
  }

  /// Get order count by period
  Future<int> getOrderCountByPeriod({
    required DateTime startDate,
    required DateTime endDate,
    String? storeId,
  }) async {
    var query = _client
        .from('orders')
        .select('id')
        .gte('created_at', startDate.toIso8601String())
        .lte('created_at', endDate.toIso8601String());
    
    if (storeId != null) {
      query = query.eq('store_id', storeId);
    }

    final response = await query
        .neq('status', 'cancelled')
        .neq('status', 'refunded');

    return (response as List).length;
  }


  /// Get top selling products (calculated from last 100 orders)
  Future<List<Map<String, dynamic>>> getTopSellingProducts({int limit = 5, String? storeId}) async {
    // Fetch last 100 orders with items
    var query = _client
        .from('orders')
        .select('order_items(product_name, quantity, total_price)');
    
    if (storeId != null) {
       query = query.eq('store_id', storeId);
    }

    final response = await query
        .order('created_at', ascending: false)
        .limit(100);

    final Map<String, int> productSales = {};
    final Map<String, double> productRevenue = {};

    for (final order in response as List) {
      final items = order['order_items'] as List;
      for (final item in items) {
        final name = item['product_name'] as String;
        final qty = item['quantity'] as int;
        final rev = (item['total_price'] as num).toDouble();

        productSales[name] = (productSales[name] ?? 0) + qty;
        productRevenue[name] = (productRevenue[name] ?? 0) + rev;
      }
    }

    final sorted = productSales.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return sorted.take(limit).map((e) => {
      'name': e.key,
      'quantity': e.value,
      'revenue': productRevenue[e.key] ?? 0,
    }).toList();
  }
  Future<void> deleteOrder(String id) async {
    // Manually delete related items first to avoid foreign key constraints (409 Conflict)
    try { await _client.from('order_items').delete().eq('order_id', id); } catch (_) {}
    try { await _client.from('shipments').delete().eq('order_id', id); } catch (_) {}
    try { await _client.from('invoices').delete().eq('order_id', id); } catch (_) {}
    try { await _client.from('payments').delete().eq('order_id', id); } catch (_) {}

    await _client.from('orders').delete().eq('id', id);
  }
}
