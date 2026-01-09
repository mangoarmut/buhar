import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/category.dart';

class CategoryRepository {
  final SupabaseClient _client = Supabase.instance.client;

  Future<List<Category>> getCategories({
    String? searchQuery,
    int page = 1,
    int pageSize = 50,
  }) async {
    var query = _client.from('categories').select();
    
    if (searchQuery != null && searchQuery.isNotEmpty) {
      query = query.ilike('name', '%$searchQuery%');
    }
    
    // Pagination
    final from = (page - 1) * pageSize;
    final to = from + pageSize - 1;
    
    final List<dynamic> data = await query.range(from, to).order('name', ascending: true);
    return data.map((json) => Category.fromJson(json)).toList();
  }

  Future<Category> create(Category category) async {
    final data = await _client.from('categories').insert(category.toJson()).select().single();
    return Category.fromJson(data);
  }

  Future<void> update(Category category) async {
    await _client.from('categories').update(category.toJson()).eq('id', category.id!);
  }

  Future<void> delete(int id) async {
    await _client.from('categories').delete().eq('id', id);
  }
  
  Future<Map<String, String>> getAllCategoriesMap() async {
    final List<dynamic> data = await _client.from('categories').select('id, name');
    final categories = data.map((json) => Category.fromJson(json)).toList();
    
    return { 
      for (var item in categories) 
        if (item.id != null)
          item.name.trim().toLowerCase() : item.id.toString() 
    };
  }
}
