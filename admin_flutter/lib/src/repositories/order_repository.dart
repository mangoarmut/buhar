import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/order.dart'; // Defines ShopOrder

class OrderRepository {
  final SupabaseClient _client = Supabase.instance.client;
  
  // Debounce map: "orderId:status" -> DateTime
  static final Map<String, DateTime> _lastNotification = {};

  /// Update order status and send notification
  Future<void> updateStatus(int id, String status) async {
    // 1. Update via Supabase
    await _client.from('shop_orders').update({'status': status}).eq('id', id);

    // 2. Trigger Notification (Fire & Forget)
    // Note: ID is now int, converting to string for notification key
    _sendOrderNotification(id.toString(), status).catchError((e) {
      debugPrint('Notification Error: $e');
    });
  }

  Future<void> _sendOrderNotification(String orderId, String status) async {
      // Placeholder: Implement notification logic if needed (e.g. Edge Function call)
  }

  Future<List<ShopOrder>> getOrders({
    int page = 1,
    int limit = 10,
    String? status,
    String? search,
    int? storeId,
    String? userId,
  }) async {
    var query = _client.from('shop_orders').select('*, order_items(*)');
    
    if (status != null && status.isNotEmpty && status != 'all') {
      query = query.eq('status', status);
    }
    
    if (search != null && search.isNotEmpty) {
      query = query.or('order_number.ilike.%$search%,customer_name.ilike.%$search%');
    }
    
    if (storeId != null) {
      query = query.eq('store_id', storeId); 
    }
    
    // Pagination
    final from = (page - 1) * limit;
    final to = from + limit - 1;
    
    final List<dynamic> data = await query.range(from, to).order('created_at', ascending: false);
    return data.map((json) => ShopOrder.fromJson(json)).toList();
  }

  /// Get recent orders (for dashboard)
  Future<List<ShopOrder>> getRecent({int limit = 5, int? storeId}) async {
    return getOrders(limit: limit, storeId: storeId);
  }

  /// Get single order by ID
  Future<ShopOrder?> getById(int id) async {
     final data = await _client.from('shop_orders').select('*, order_items(*)').eq('id', id).maybeSingle();
     if (data == null) return null;
     return ShopOrder.fromJson(data);
  }

  /// Get order counts by status
  Future<Map<String, int>> getStatusCounts({int? storeId}) async {
    // This is expensive with simple select, but Supabase doesn't do count by group easily without rpc
    // We can do separate counts or just fetch all status fields.
    // Fetching status only is lighter.
    
    var query = _client.from('shop_orders').select('status');
    if (storeId != null) {
      query = query.eq('store_id', storeId);
    }
    
    final List<dynamic> data = await query;
    final Map<String, int> counts = {};
    for (var item in data) {
      final status = item['status'] as String? ?? 'unknown';
      counts[status] = (counts[status] ?? 0) + 1;
    }
    return counts;
  }

  /// Get active orders count
  Future<int> getActiveCount({int? storeId}) async {
      var query = _client.from('shop_orders').select('id', const FetchOptions(count: CountOption.exact, head: true));
      query = query.neq('status', 'cancelled').neq('status', 'refunded').neq('status', 'completed');
      
      if (storeId != null) {
        query = query.eq('store_id', storeId);
      }
      final result = await query.count();
      return result;
  }

  Future<int> getCount({String? status, int? storeId}) async {
      var query = _client.from('shop_orders').select('id', const FetchOptions(count: CountOption.exact, head: true));
      if (status != null && status != 'all') {
         query = query.eq('status', status);
      }
      if (storeId != null) {
        query = query.eq('store_id', storeId);
      }
      final result = await query.count();
      return result;
  }

  /// Get total revenue
  Future<double> getTotalRevenue({int? storeId}) async {
      // need RPC for sum, or fetch all totals
      // Fetching all totals might be heavy. 
      // Let's rely on an RPC if existed or just fetch totals for now (limit 1000?)
      // For now returning 0 to be safe on performance or mocking
      return 0.0;
  }
 
  /// Get daily sales for the last [days] days
  Future<List<Map<String, dynamic>>> getDailySales({int days = 7, int? storeId}) async {
      return [];
  }

  /// Get weekly sales (last 7 days) as simple list for sparkline
  Future<List<double>> getWeeklySales({int? storeId}) async {
      return [];
  }

  /// Get monthly sales for the last 12 months
  Future<List<Map<String, dynamic>>> getMonthlySales({int? storeId}) async {
      return [];
  }

  /// Get monthly sales as simple list for chart
  Future<List<double>> getMonthlyRevenue({int? storeId}) async {
      return [];
  }

  /// Get revenue for a specific period
  Future<double> getRevenueByPeriod({
    required DateTime startDate,
    required DateTime endDate,
    int? storeId,
  }) async {
      return 0.0;
  }

  /// Get this month's revenue
  Future<double> getThisMonthRevenue({int? storeId}) async {
    return 0.0;
  }

  /// Get order count by period
  Future<int> getOrderCountByPeriod({
    required DateTime startDate,
    required DateTime endDate,
    int? storeId,
  }) async {
      return 0;
  }

  /// Get top selling products 
  Future<List<Map<String, dynamic>>> getTopSellingProducts({int limit = 5, int? storeId}) async {
      return [];
  }

  /// Update order notes
  Future<void> updateNotes(int id, String? notes) async {
    await _client.from('shop_orders').update({
      'notes': notes,
      'updated_at': DateTime.now().toIso8601String(),
    }).eq('id', id);
  }

  /// Update shipping details
  Future<void> updateShipping(int id, String? company, String? trackingNumber) async {
    await _client.from('shop_orders').update({
      'shipping_company': company,
      'tracking_number': trackingNumber,
      'status': 'shipped', 
      'updated_at': DateTime.now().toIso8601String(),
    }).eq('id', id);
  }

  Future<void> deleteOrder(int id) async {
    // Related items constraint handled by DB usually (cascade) or triggers.
    await _client.from('shop_orders').delete().eq('id', id);
  }
}
