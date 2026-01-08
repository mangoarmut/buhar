import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:excel/excel.dart';
import 'package:flutter/foundation.dart' hide Category; // for kIsWeb
import 'package:flutter/material.dart' hide Category;
import '../models/models.dart';
import '../repositories/repositories.dart';

class ExcelService {
  final ProductRepository _productRepo = ProductRepository();
  final CategoryRepository _categoryRepo = CategoryRepository();
  final BrandRepository _brandRepo = BrandRepository();

  /// Import products from Excel with fixed schema (Simple version)
  /// Returns count of created products
  Future<int> importProducts({required String storeId}) async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['xlsx', 'xls'],
      );

      if (result != null) {
        // Read file
        List<int>? bytes;
        if (kIsWeb) {
          bytes = result.files.single.bytes;
        } else {
          File file = File(result.files.single.path!);
          bytes = await file.readAsBytes();
        }

        if (bytes == null) return 0;

        var excel = Excel.decodeBytes(bytes);
        int importedCount = 0;

        // Pre-load Categories and Brands to map keys
        final categories = await _categoryRepo.getCategories(pageSize: 100);
        final brands = await _brandRepo.getBrands();

        for (var table in excel.tables.keys) {
          // Assume first sheet
          var sheet = excel.tables[table];
          if (sheet == null) continue;
          
          // Skip header row usually, start from 1 (assuming row 0 is header)
          for (int i = 1; i < sheet.maxRows; i++) {
             var row = sheet.row(i);
             if (row.isEmpty) continue;
             
             // Mapping (Assumed Order: Name, Price, Stock, SKU, Category, Brand, Description)
             // Safety checks for cell bounds
             String? name = _getCellValue(row, 0);
             if (name == null || name.isEmpty) continue; // Name required

             double price = double.tryParse(_getCellValue(row, 1)?.toString() ?? '0') ?? 0.0;
             int stock = int.tryParse(_getCellValue(row, 2)?.toString() ?? '0') ?? 0;
             String? sku = _getCellValue(row, 3);
             String? catName = _getCellValue(row, 4);
             String? brandName = _getCellValue(row, 5);
             String? desc = _getCellValue(row, 6);

             // Map Category Name -> ID
             int? catId;
             if (catName != null) {
               // Simple match
               final c = categories.firstWhere((c) => c.name.toLowerCase() == catName.toLowerCase().trim(), orElse: () => Category(name: 'Unknown', slug: 'unknown', parentId: 0)); 
               if (c.id != null) catId = c.id;
             }

             // Map Brand Name -> ID
             int? brandId;
             if (brandName != null) {
                final b = brands.firstWhere((b) => b.name.toLowerCase() == brandName.toLowerCase().trim(), orElse: () => Brand(name: 'Unknown', slug: 'unknown'));
                if (b.id != null) brandId = b.id;
             }

             // Create Product Object
             // Note: slug is required. Generate from name.
             String slug = _generateSlug(name);
             
             // TODO: Check if SKU exists to update? For now, create new (Serverpod might throw unique constraint error on slug/sku)
             
             final newProduct = Product(
               name: name,
               slug: slug, // Simple slug gen
               description: desc ?? '',
               price: price,
               costPrice: 0, // Default
               stockQuantity: stock,
               sku: sku ?? '', // Ensure String
               categoryId: catId ?? 0, 
               brandId: brandId ?? 0, 
               storeId: int.tryParse(storeId) ?? 0, // Ensure int not int?
               isActive: true,
               isFeatured: false,
               // images: [], // Removed
             );

             try {
                await _productRepo.createProduct(newProduct);
                importedCount++;
             } catch (e) {
               print('Error creating product $name: $e');
               // Continue with next row
             }
          }
        }
        return importedCount;
      }
    } catch (e) {
      print('Excel Import Error: $e');
    }
    return 0;
  }
  
  String _generateSlug(String name) {
    return name.toLowerCase()
      .replaceAll('ı', 'i').replaceAll('ö', 'o').replaceAll('ü', 'u').replaceAll('ş', 's').replaceAll('ç', 'c').replaceAll('ğ', 'g')
      .replaceAll(' ', '-').replaceAll(RegExp(r'[^a-z0-9-]'), '') + '-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}';
  }

  String? _getCellValue(List<Data?> row, int index) {
    if (index >= row.length) return null;
    return row[index]?.value?.toString();
  }

  // --- Stubs for unused features ---

  Future<void> downloadTemplateCsv() async {
    print('CSV Template download not yet implemented (Serverpod)');
  }
  
  Future<void> downloadTemplate() async {
      print('Excel Template download not yet implemented (Serverpod)');
  }

  Future<int> importWithMapping({
    required List<List<dynamic>> rows,
    required Map<String, String> mapping,
    required String storeId,
  }) async {
    print('importWithMapping temporarily disabled.');
    return 0;
  }

  Future<int> importFromCsv(String storeId) async {
    print('importFromCsv temporarily disabled.');
    return 0;
  }
  
  Future<int> importFromJson(String storeId) async {
    print('importFromJson temporarily disabled.');
    return 0;
  }
}
