import 'package:buhar_server_client/buhar_server_client.dart';
import '../../main.dart'; // For AppServerpod.client

class CategoryRepository {
  final Client _client = AppServerpod.client;

  Future<List<Category>> getCategories({
    String? searchQuery,
    int page = 1,
    int pageSize = 50, // Pagination not fully implemented in endpoint yet, returns all
  }) async {
    // Endpoint currently returns all filtered by keyword
    return await _client.category.getCategories(keyword: searchQuery);
  }

  Future<Category> create(Category category) async {
    await _client.category.createCategory(category);
    return category; // ID might be set after insert if we returned it, but for now void
  }

  Future<void> update(Category category) async {
    await _client.category.updateCategory(category);
  }

  Future<void> delete(int id) async {
    await _client.category.deleteCategory(id);
  }
  
  /// Returns a map of Lowercase Name -> ID (as String for compatibility or Int?)
  /// Changing to Map<String, int> is better but might break legacy code.
  /// Let's keep it as Map<String, String> for now by converting int ID to String to minimize breakage.
  Future<Map<String, String>> getAllCategoriesMap() async {
    final categories = await _client.category.getCategories();
    return { 
      for (var item in categories) 
        if (item.id != null)
          item.name.trim().toLowerCase() : item.id.toString() 
    };
  }
}
