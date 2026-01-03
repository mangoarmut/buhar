import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/customer.dart';

class CustomerRepository {
  final SupabaseClient _client = Supabase.instance.client;

  /// Get paginated customers
  Future<List<Customer>> getCustomers({
    int page = 1,
    int limit = 10,
    String? search,
    String? storeId,
    String orderBy = 'created_at',
    bool ascending = false,
  }) async {
    var query = _client.from('customers').select();

    // Apply search filter
    if (search != null && search.isNotEmpty) {
      query = query.or('email.ilike.%$search%,first_name.ilike.%$search%,last_name.ilike.%$search%');
    }
    if (storeId != null) {
      query = query.eq('store_id', storeId);
    }

    // Apply pagination and ordering
    final offset = (page - 1) * limit;
    final response = await query
        .order(orderBy, ascending: ascending)
        .range(offset, offset + limit - 1);

    return (response as List).map((e) => Customer.fromJson(e)).toList();
  }

  /// Get single customer by ID
  Future<Customer?> getById(String id, {String? storeId}) async {
    var query = _client
        .from('customers')
        .select()
        .eq('id', id);
        
    if (storeId != null) {
      query = query.eq('store_id', storeId);
    }
    
    final response = await query.maybeSingle();

    return response != null ? Customer.fromJson(response) : null;
  }

  /// Get customer count
  Future<int> getCount({String? storeId}) async {
    var query = _client.from('customers').select('id');
    if (storeId != null) {
      query = query.eq('store_id', storeId);
    }
    final response = await query;
    return (response as List).length;
  }

  /// Get top customers by spending
  Future<List<Customer>> getTopCustomers({int limit = 10, String? storeId}) async {
    var query = _client.from('customers').select();
    
    if (storeId != null) {
      query = query.eq('store_id', storeId);
    }

    final response = await query.order('total_spent', ascending: false).limit(limit);

    return (response as List).map((e) => Customer.fromJson(e)).toList();
  }

  /// Update customer
  Future<void> update(String id, Map<String, dynamic> data) async {
    await _client.from('customers').update({
      ...data,
      'updated_at': DateTime.now().toIso8601String(),
    }).eq('id', id);
  }
}
