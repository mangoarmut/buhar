import 'package:buhar_server_client/buhar_server_client.dart';
import '../serverpod_client.dart';

class BrandRepository {
  final Client _client = AppServerpod.client;

  Future<List<Brand>> getBrands({
    String? searchQuery,
    int page = 1,
    int pageSize = 50,
  }) async {
    return await _client.brand.getBrands(keyword: searchQuery);
  }

  Future<List<Brand>> searchBrands(String query) async {
    return await _client.brand.getBrands(keyword: query);
  }

  Future<Brand> create(Brand brand) async {
    await _client.brand.createBrand(brand);
    return brand;
  }

  Future<void> update(Brand brand) async {
    await _client.brand.updateBrand(brand);
  }

  Future<void> delete(int id) async {
    await _client.brand.deleteBrand(id);
  }
  
  Future<Map<String, String>> getAllBrandsMap() async {
    final brands = await _client.brand.getBrands();
    return { 
      for (var item in brands) 
        if (item.id != null)
          item.name.trim().toLowerCase() : item.id.toString() 
    };
  }
}
