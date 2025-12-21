
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/product_attribute.dart';

class AttributeRepository {
  final SupabaseClient _client = Supabase.instance.client;
  final String _table = 'product_attributes';

  Future<List<ProductAttribute>> getAttributes() async {
    final response = await _client
        .from(_table)
        .select()
        .order('sort_order', ascending: true);

    return (response as List).map((e) => ProductAttribute.fromJson(e)).toList();
  }

  Future<void> create(Map<String, dynamic> data) async {
    await _client.from(_table).insert(data);
  }

  Future<void> update(String id, Map<String, dynamic> data) async {
    await _client.from(_table).update(data).eq('id', id);
  }

  Future<void> delete(String id) async {
    await _client.from(_table).delete().eq('id', id);
  }
}
