import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/category.dart';

class CategoryRepository {
  final SupabaseClient _client = Supabase.instance.client;
  SupabaseClient get client => _client;

  Future<List<Category>> getCategories({
    String? searchQuery,
    int page = 1,
    int pageSize = 50,
  }) async {
    final start = (page - 1) * pageSize;
    final end = start + pageSize - 1;

    var query = _client.from('categories').select().eq('is_active', true);

    if (searchQuery != null && searchQuery.isNotEmpty) {
      query = query.ilike('name', '%$searchQuery%');
    }

    final response = await query
        .order('sort_order', ascending: true)
        .order('name', ascending: true)
        .range(start, end);

    return (response as List).map((e) => Category.fromJson(e)).toList();
  }
  Future<Category> create(Map<String, dynamic> data) async {
    final res = await _client.from('categories').insert(data).select().single();
    return Category.fromJson(res);
  }

  Future<void> update(String id, Map<String, dynamic> data) async {
    data['updated_at'] = DateTime.now().toIso8601String();
    await _client.from('categories').update(data).eq('id', id);
  }

  Future<void> delete(String id) async {
    await _client.from('categories').update({'is_active': false}).eq('id', id);
  }
  Future<Map<String, String>> getAllCategoriesMap() async {
    final response = await _client.from('categories').select('id, name').eq('is_active', true);
    // Return Map: Name (lowercase) -> ID
    return { 
      for (var item in response as List) 
        (item['name'] as String).trim().toLowerCase() : item['id'] as String 
    };
  }
}
