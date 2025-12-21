
import 'dart:typed_data';
import 'package:excel/excel.dart';
import 'package:file_picker/file_picker.dart';
import 'package:file_saver/file_saver.dart';
import '../models/models.dart';

class ExcelService {
  
  /// Exports list of products to an Excel file and triggers download
  Future<void> exportProducts(List<Product> products) async {
    var excel = Excel.createExcel();
    // Rename default sheet
    String sheetName = 'Products';
    excel.rename('Sheet1', sheetName);
    
    Sheet sheetObject = excel[sheetName];

    // 1. Header Row
    List<String> headers = [
      'ID',
      'Name',
      'SKU',
      'Price',
      'Stock',
      'Category ID',
      'Brand ID',
      'Description',
      'Image URL',
      'Is Active',
      'Is Featured'
    ];
    
    // Add header
    sheetObject.appendRow(headers.map((h) => TextCellValue(h)).toList());

    // 2. Data Rows
    for (var p in products) {
      List<CellValue> row = [
        TextCellValue(p.id),
        TextCellValue(p.name),
        TextCellValue(p.sku),
        DoubleCellValue(p.price),
        IntCellValue(p.stockQuantity),
        TextCellValue(p.categoryId ?? ''),
        TextCellValue(p.brandId ?? ''),
        TextCellValue(p.description ?? ''),
        TextCellValue(p.imageUrl ?? ''),
        TextCellValue(p.isActive ? 'TRUE' : 'FALSE'),
        TextCellValue(p.isFeatured ? 'TRUE' : 'FALSE'),
      ];
      sheetObject.appendRow(row);
    }

    // 3. Save & Download
    var fileBytes = excel.save();
    if (fileBytes != null) {
      await FileSaver.instance.saveFile(
        name: 'products_export_${DateTime.now().millisecondsSinceEpoch}',
        bytes: Uint8List.fromList(fileBytes),
        ext: 'xlsx',
        mimeType: MimeType.microsoftExcel,
      );
    }
  }

  /// Imports products from an Excel file
  /// Returns a list of maps ready for Supabase insertion/update
  Future<List<Map<String, dynamic>>> importProducts() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['xlsx'],
        withData: true, // Important for Web
      );

      if (result == null) return [];

      var bytes = result.files.first.bytes;
      if (bytes == null) return [];

      var excel = Excel.decodeBytes(bytes);
      // Assuming first sheet
      var table = excel.tables[excel.tables.keys.first];
      
      if (table == null) return [];

      List<Map<String, dynamic>> products = [];
      
      // Skip header row (index 0)
      // Headers: ID, Name, SKU, Price, Stock, Category ID, Brand ID, Description, Image URL, Is Active, Is Featured
      
      for (var i = 1; i < table.maxRows; i++) {
        var row = table.rows[i];
        if (row.isEmpty) continue;
        
        // Helper to safely get value
        dynamic getValue(int index) {
          if (index >= row.length) return null;
          return row[index]?.value;
        }
        
        // Skip empty rows
        if (getValue(1) == null && getValue(2) == null) continue;

        products.add({
          // ID: If present, use it. If empty, Supabase creates one (but we need to remove key if null/empty for insert)
          if (getValue(0).toString().isNotEmpty) 'id': getValue(0).toString(),
          'name': getValue(1).toString(),
          'sku': getValue(2).toString(),
          'price': double.tryParse(getValue(3).toString()) ?? 0.0,
          'stock_quantity': int.tryParse(getValue(4).toString()) ?? 0,
          'category_id': getValue(5)?.toString().isNotEmpty == true ? getValue(5).toString() : null,
          'brand_id': getValue(6)?.toString().isNotEmpty == true ? getValue(6).toString() : null,
          'description': getValue(7)?.toString(),
          'image_url': getValue(8)?.toString(),
          'is_active': getValue(9).toString().toLowerCase() == 'true',
          'is_featured': getValue(10).toString().toLowerCase() == 'true',
          'updated_at': DateTime.now().toIso8601String(),
        });
      }
      
      return products;
    } catch (e) {
      print('Excel Import Error: $e');
      rethrow;
    }
  }
}
