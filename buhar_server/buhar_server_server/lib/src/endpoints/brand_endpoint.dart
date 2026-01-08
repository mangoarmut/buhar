import 'package:serverpod/serverpod.dart';
import '../generated/protocol.dart';

class BrandEndpoint extends Endpoint {
  
  Future<List<Brand>> getBrands(Session session, {String? keyword}) async {
    var query = Brand.db.find(
      session,
      orderBy: (t) => t.name,
    );
    
    if (keyword != null && keyword.isNotEmpty) {
      return (await query).where((b) => b.name.toLowerCase().contains(keyword.toLowerCase())).toList();
    }
    
    return query;
  }

  Future<Brand?> getBrand(Session session, int id) async {
    return await Brand.db.findById(session, id);
  }

  Future<void> createBrand(Session session, Brand brand) async {
    brand.createdAt = DateTime.now();
    brand.updatedAt = DateTime.now();
    await Brand.db.insertRow(session, brand);
  }

  Future<void> updateBrand(Session session, Brand brand) async {
    brand.updatedAt = DateTime.now();
    await Brand.db.updateRow(session, brand);
  }

  Future<void> deleteBrand(Session session, int id) async {
    final brand = await Brand.db.findById(session, id);
    if (brand != null) {
      await Brand.db.deleteRow(session, brand);
    }
  }
}
