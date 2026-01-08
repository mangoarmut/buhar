import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/brand.dart';

class BrandRepository {
  final SupabaseClient _client = Supabase.instance.client;

  Future<List<Brand>> getBrands({
    String? searchQuery,
    int page = 1,
    int pageSize = 50,
  }) async {
    final start = (page - 1) * pageSize;
    final end = start + pageSize - 1;

    var query = _client.from('brands').select().eq('is_active', true);

    if (searchQuery != null && searchQuery.isNotEmpty) {
      query = query.ilike('name', '%$searchQuery%');
    }

    final response = await query
        .order('name', ascending: true)
        .range(start, end);

    return (response as List).map((e) => Brand.fromJson(e)).toList();
  }

  Future<List<Brand>> searchBrands(String query) async {
    final response = await _client
        .from('brands')
        .select()
        .ilike('name', '%$query%')
        .eq('is_active', true)
        .order('name', ascending: true)
        .limit(10);

    return (response as List).map((e) => Brand.fromJson(e)).toList();
  }
  Future<Brand> create(Map<String, dynamic> data) async {
    final response = await _client.from('brands').insert(data).select().single();
    return Brand.fromJson(response);
  }

  Future<void> update(String id, Map<String, dynamic> data) async {
    data['updated_at'] = DateTime.now().toIso8601String();
    await _client.from('brands').update(data).eq('id', id);
  }

  Future<void> delete(String id) async {
    await _client.from('brands').update({'is_active': false}).eq('id', id);
  }
  Future<Map<String, String>> getAllBrandsMap() async {
    final response = await _client.from('brands').select('id, name').eq('is_active', true);
    // Return Map: Name (lowercase) -> ID
    return { 
      for (var item in response as List) 
        (item['name'] as String).trim().toLowerCase() : item['id'] as String 
    };
  }
}
