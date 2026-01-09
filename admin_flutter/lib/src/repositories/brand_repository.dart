import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/brand.dart';

class BrandRepository {
  final SupabaseClient _client = Supabase.instance.client;

  Future<List<Brand>> getBrands({
    String? searchQuery,
    int page = 1,
    int pageSize = 50,
  }) async {
    var query = _client.from('brands').select();
    
    if (searchQuery != null && searchQuery.isNotEmpty) {
      query = query.ilike('name', '%$searchQuery%');
    }
    
    // Pagination
    final from = (page - 1) * pageSize;
    final to = from + pageSize - 1;
    
    final List<dynamic> data = await query.range(from, to).order('name', ascending: true);
    return data.map((json) => Brand.fromJson(json)).toList();
  }

  Future<List<Brand>> searchBrands(String query) async {
    return getBrands(searchQuery: query);
  }

  Future<Brand> create(Brand brand) async {
    final data = await _client.from('brands').insert(brand.toJson()).select().single();
    return Brand.fromJson(data);
  }

  Future<void> update(Brand brand) async {
    await _client.from('brands').update(brand.toJson()).eq('id', brand.id!);
  }

  Future<void> delete(int id) async {
    await _client.from('brands').delete().eq('id', id);
  }
  
  Future<Map<String, String>> getAllBrandsMap() async {
    final List<dynamic> data = await _client.from('brands').select('id, name');
    final brands = data.map((json) => Brand.fromJson(json)).toList();
    
    return { 
      for (var item in brands) 
        if (item.id != null)
          item.name.trim().toLowerCase() : item.id.toString() 
    };
  }
}
