import 'package:serverpod/serverpod.dart';
import '../generated/protocol.dart';

class CategoryEndpoint extends Endpoint {
  
  Future<List<Category>> getCategories(Session session, {String? keyword}) async {
    var query = Category.db.find(
      session,
      orderBy: (t) => t.sortOrder,
    );
    
    if (keyword != null && keyword.isNotEmpty) {
      // In-memory filter until ILIKE is easier or custom query
      // Serverpod's `where` with ilike is coming/supported via Expression
      return (await query).where((c) => c.name.toLowerCase().contains(keyword.toLowerCase())).toList();
    }
    
    return query;
  }

  Future<Category?> getCategory(Session session, int id) async {
    return await Category.db.findById(session, id);
  }

  Future<void> createCategory(Session session, Category category) async {
    category.createdAt = DateTime.now();
    category.updatedAt = DateTime.now();
    await Category.db.insertRow(session, category);
  }

  Future<void> updateCategory(Session session, Category category) async {
    category.updatedAt = DateTime.now();
    await Category.db.updateRow(session, category);
  }

  Future<void> deleteCategory(Session session, int id) async {
    // Hard delete for now to correspond with "delete" logic
    final category = await Category.db.findById(session, id);
    if (category != null) {
      await Category.db.deleteRow(session, category);
    }
  }
}
