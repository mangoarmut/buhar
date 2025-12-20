import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/customer.dart';

class CustomerRepository {
  final SupabaseClient _client = Supabase.instance.client;

  /// Get paginated customers
  Future<List<Customer>> getCustomers({
    int page = 1,
    int limit = 10,
    String? search,
    String orderBy = 'created_at',
    bool ascending = false,
  }) async {
    var query = _client.from('customers').select();

    // Apply search filter
    if (search != null && search.isNotEmpty) {
      query = query.or('email.ilike.%$search%,first_name.ilike.%$search%,last_name.ilike.%$search%');
    }

    // Apply pagination and ordering
    final offset = (page - 1) * limit;
    final response = await query
        .order(orderBy, ascending: ascending)
        .range(offset, offset + limit - 1);

    return (response as List).map((e) => Customer.fromJson(e)).toList();
  }

  /// Get single customer by ID
  Future<Customer?> getById(String id) async {
    final response = await _client
        .from('customers')
        .select()
        .eq('id', id)
        .maybeSingle();

    return response != null ? Customer.fromJson(response) : null;
  }

  /// Get customer count
  Future<int> getCount() async {
    final response = await _client.from('customers').select('id');
    return (response as List).length;
  }

  /// Get top customers by spending
  Future<List<Customer>> getTopCustomers({int limit = 10}) async {
    final response = await _client
        .from('customers')
        .select()
        .order('total_spent', ascending: false)
        .limit(limit);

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
