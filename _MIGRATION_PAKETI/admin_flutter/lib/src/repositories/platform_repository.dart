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
      final storesResponse = await _client
          .from('stores')
          .select('*')
          .count(CountOption.exact);
      final storesCount = storesResponse.count;

      // Get total orders
      final ordersResponse = await _client
          .from('orders')
          .select('*')
          .count(CountOption.exact);
      final ordersCount = ordersResponse.count;

      // Get total revenue
      final revenueResult = await _client
          .from('orders')
          .select('total')
          .eq('status', 'completed');
      
      double totalRevenue = 0;
      if (revenueResult is List) {
        for (var order in revenueResult) {
          totalRevenue += (order['total'] as num?)?.toDouble() ?? 0;
        }
      }

      // Get total users (profiles)
      final customersResponse = await _client
          .from('profiles')
          .select('*')
          .count(CountOption.exact);
      final customersCount = customersResponse.count;

      // Get total products
      final productsResponse = await _client
          .from('products')
          .select('*')
          .count(CountOption.exact);
      final productsCount = productsResponse.count;

      return PlatformMetrics(
        totalStores: storesCount,
        totalOrders: ordersCount,
        totalRevenue: totalRevenue,
        totalCustomers: customersCount,
        totalProducts: productsCount,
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

  /// Get store comparison (revenue per store)
  Future<List<Map<String, dynamic>>> getStoreComparison() async {
    try {
      final stores = await _client.from('stores').select('id, name');
      final List<Map<String, dynamic>> result = [];
      
      for (final store in stores as List) {
        final storeId = store['id'] as String;
        final storeName = store['name'] as String? ?? 'Bilinmeyen';
        
        // Get revenue for this store
        final revenueResult = await _client
            .from('orders')
            .select('total')
            .eq('store_id', storeId)
            .neq('status', 'cancelled')
            .neq('status', 'refunded');
        
        double revenue = 0;
        for (final order in revenueResult as List) {
          revenue += (order['total'] as num?)?.toDouble() ?? 0;
        }
        
        // Get order count
        final orderCount = (revenueResult as List).length;
        
        result.add({
          'store_id': storeId,
          'store_name': storeName,
          'revenue': revenue,
          'order_count': orderCount,
        });
      }
      
      // Sort by revenue descending
      result.sort((a, b) => (b['revenue'] as double).compareTo(a['revenue'] as double));
      return result;
    } catch (e) {
      print('Error fetching store comparison: $e');
      return [];
    }
  }

  /// Get order status distribution
  Future<Map<String, double>> getOrderStatusDistribution() async {
    try {
      final response = await _client.from('orders').select('status');
      
      final Map<String, int> counts = {
        'completed': 0,
        'processing': 0,
        'pending': 0,
        'cancelled': 0,
      };
      
      for (final order in response as List) {
        final status = order['status'] as String? ?? 'pending';
        if (status == 'completed' || status == 'delivered') {
          counts['completed'] = (counts['completed'] ?? 0) + 1;
        } else if (status == 'processing' || status == 'confirmed' || status == 'shipped') {
          counts['processing'] = (counts['processing'] ?? 0) + 1;
        } else if (status == 'pending') {
          counts['pending'] = (counts['pending'] ?? 0) + 1;
        } else if (status == 'cancelled' || status == 'refunded') {
          counts['cancelled'] = (counts['cancelled'] ?? 0) + 1;
        }
      }
      
      final total = counts.values.fold(0, (a, b) => a + b);
      if (total == 0) return {'Veri Yok': 100.0};
      
      return {
        'Tamamlandı': (counts['completed']! / total * 100),
        'İşlemde': (counts['processing']! / total * 100),
        'Beklemede': (counts['pending']! / total * 100),
        'İptal': (counts['cancelled']! / total * 100),
      };
    } catch (e) {
      print('Error fetching order status distribution: $e');
      return {'Veri Yok': 100.0};
    }
  }

  /// Get monthly platform revenue (all stores)
  Future<List<double>> getMonthlyPlatformRevenue() async {
    try {
      final now = DateTime.now();
      final startDate = DateTime(now.year - 1, now.month, 1);
      
      final response = await _client
          .from('orders')
          .select('total, created_at')
          .gte('created_at', startDate.toIso8601String())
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
        final total = (row['total'] as num?)?.toDouble() ?? 0;
        
        if (monthlyTotals.containsKey(monthKey)) {
          monthlyTotals[monthKey] = (monthlyTotals[monthKey] ?? 0) + total;
        }
      }

      // Convert to list (oldest first)
      final entries = monthlyTotals.entries.toList()
        ..sort((a, b) => a.key.compareTo(b.key));
      
      return entries.map((e) => e.value).toList();
    } catch (e) {
      print('Error fetching monthly platform revenue: $e');
      return List.filled(12, 0.0);
    }
  }
}
