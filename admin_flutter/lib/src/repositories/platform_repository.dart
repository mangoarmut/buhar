import 'package:supabase_flutter/supabase_flutter.dart';

class PlatformMetrics {
  final int totalStores;
  final int totalOrders;
  final double totalRevenue;
  final int totalCustomers;
  final int totalProducts;

  PlatformMetrics({
    required this.totalStores,
    required this.totalOrders,
    required this.totalRevenue,
    required this.totalCustomers,
    required this.totalProducts,
  });
}

class PlatformRepository {
  final SupabaseClient _client = Supabase.instance.client;

  /// Get platform-wide metrics (all stores combined)
  Future<PlatformMetrics> getPlatformMetrics() async {
    try {
      // Get total stores
      final storesCount = await _client
          .from('stores')
          .select('*', const FetchOptions(count: CountOption.exact, head: true))
          .count();

      // Get total orders
      final ordersCount = await _client
          .from('orders')
          .select('*', const FetchOptions(count: CountOption.exact, head: true))
          .count();

      // Get total revenue
      final revenueResult = await _client
          .from('orders')
          .select('total_amount')
          .eq('status', 'completed');
      
      double totalRevenue = 0;
      if (revenueResult is List) {
        for (var order in revenueResult) {
          totalRevenue += (order['total_amount'] as num?)?.toDouble() ?? 0;
        }
      }

      // Get total customers
      final customersCount = await _client
          .from('profiles')
          .select('*', const FetchOptions(count: CountOption.exact, head: true))
          .eq('role', 'customer')
          .count();

      // Get total products
      final productsCount = await _client
          .from('products')
          .select('*', const FetchOptions(count: CountOption.exact, head: true))
          .count();

      return PlatformMetrics(
        totalStores: storesCount.count,
        totalOrders: ordersCount.count,
        totalRevenue: totalRevenue,
        totalCustomers: customersCount.count,
        totalProducts: productsCount.count,
      );
    } catch (e) {
      print('Error fetching platform metrics: $e');
      return PlatformMetrics(
        totalStores: 0,
        totalOrders: 0,
        totalRevenue: 0,
        totalCustomers: 0,
        totalProducts: 0,
      );
    }
  }

  /// Get recent orders across all stores
  Future<List<Map<String, dynamic>>> getRecentOrders({int limit = 10}) async {
    try {
      final response = await _client
          .from('orders')
          .select('*, stores(name)')
          .order('created_at', ascending: false)
          .limit(limit);
      
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('Error fetching recent orders: $e');
      return [];
    }
  }
}
