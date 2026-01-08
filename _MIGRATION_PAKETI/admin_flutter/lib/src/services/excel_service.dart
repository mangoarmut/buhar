import 'dart:typed_data';
import 'dart:math';
import 'dart:convert';
import 'package:excel/excel.dart';
import 'package:csv/csv.dart';
import 'package:file_picker/file_picker.dart';
import 'package:file_saver/file_saver.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/models.dart';
import '../repositories/product_repository.dart';
import '../repositories/category_repository.dart';
import '../repositories/brand_repository.dart';
import 'sku_service.dart';
import 'image_upload_service.dart';

class ExcelService {
  final ProductRepository _productRepo = ProductRepository();
  final CategoryRepository _categoryRepo = CategoryRepository();
  final BrandRepository _brandRepo = BrandRepository();
  static final _random = Random.secure();

  /// Generate standard SKU format: CAT-XXXX
  String _generateStandardSku(String? categoryName) {
    final catCode = SkuService.getCategoryCode(categoryName);
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final randomPart = List.generate(4, (_) => chars[_random.nextInt(chars.length)]).join();
    return '$catCode-$randomPart';
  }

  /// Generate variant SKU: PARENT-COLOR-SIZE
  String _generateVariantSku(String parentSku, String? color, String? size) {
    final parts = [parentSku];
    
    final colorCode = SkuService.getColorCode(color);
    if (colorCode.isNotEmpty) parts.add(colorCode);
    
    final sizeCode = SkuService.getSizeCode(size);
    if (sizeCode.isNotEmpty) parts.add(sizeCode);
    
    if (parts.length == 1) {
      const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
      parts.add(List.generate(2, (_) => chars[_random.nextInt(chars.length)]).join());
    }
    
    return parts.join('-');
  }

  /// Generate CSV Template (UTF-8)
  Future<void> downloadTemplateCsv() async {
    List<List<dynamic>> rows = [];
    
    // Headers
    rows.add([
      'Urun Adi', 'SKU', 'Parent SKU', 'Kategori', 'Marka', 
      'Satis Fiyati', 'Maliyet', 'Stok', 'Aciklama', 'Gorsel URL',
      'Varyasyon Tip 1', 'Varyasyon Deger 1', 'Varyasyon Tip 2', 'Varyasyon Deger 2'
    ]);

    // Sample Data
    rows.add([
      'Ornek Tisort', 'TSHIRT-001', '', 'Erkek Giyim', 'Nike', 
      299.90, 150.00, 100, 'Pamuklu tisort', 'https://example.com/image.jpg',
      'Renk', 'Mavi', 'Beden', 'M'
    ]);

    // Convert to CSV
    String csv = const ListToCsvConverter().convert(rows);
    
    // Add BOM for Excel compatibility (UTF-8)
    final bytes = [0xEF, 0xBB, 0xBF, ...utf8.encode(csv)];

    await FileSaver.instance.saveFile(
      name: 'urun_sablon_v2',
      bytes: Uint8List.fromList(bytes),
      mimeType: MimeType.csv,
    );
  }
  
  /// Generates and downloads a smart Excel template
  Future<void> downloadTemplate() async {
    var excel = Excel.createExcel();
    String sheetName = 'Urunler';
    excel.rename('Sheet1', sheetName);
    Sheet sheet = excel[sheetName];

    // 1. Headers (User Friendly)
    List<String> headers = [
      'Ürün Adı *', 
      'SKU (Stok Kodu) *', 
      'Ana Ürün SKU (Varyasyon ise)', 
      'Kategori Adı', 
      'Marka Adı', 
      'Satış Fiyatı', 
      'Maliyet Fiyatı', 
      'Stok Adedi', 
      'Açıklama', 
      'Görsel URL (Virgülle ayırın)', 
      'Varyasyon Tipi 1 (Örn: Renk)', 
      'Varyasyon Değer 1 (Örn: Kırmızı)', 
      'Varyasyon Tipi 2 (Örn: Beden)', 
      'Varyasyon Değer 2 (Örn: XL)'
    ];
    
    // Style headers (Bold) - Note: Excel package styling is limited in basic version but let's just add text
    sheet.appendRow(headers.map((h) => TextCellValue(h)).toList());

    // 2. Add Sample Data
    sheet.appendRow([
      TextCellValue('Örnek Tişört'),
      TextCellValue('TSHIRT-001'), 
      TextCellValue(''), // Parent
      TextCellValue('Erkek Giyim'),
      TextCellValue('Nike'),
      DoubleCellValue(299.90),
      DoubleCellValue(150.00),
      IntCellValue(100),
      TextCellValue('Pamuklu tişört açıklama...'),
      TextCellValue('https://example.com/image1.jpg'),
      TextCellValue('Renk'),
      TextCellValue('Mavi'), // Default variant value for parent? Usually Parents don't have option values, variants do. But usually simple products do.
                               // Let's keep sample simple: Parent Row + Variant Rows
      TextCellValue('Beden'),
      TextCellValue('M'),
    ].map((e) => e as CellValue).toList());

    // Add Variant Row
    sheet.appendRow([
      TextCellValue('Örnek Tişört - Kırmızı L'),
      TextCellValue('TSHIRT-001-RED-L'), 
      TextCellValue('TSHIRT-001'), // Parent SKU Ref
      TextCellValue(''), // Inherits Category
      TextCellValue(''), // Inherits Brand
      DoubleCellValue(299.90),
      DoubleCellValue(150.00),
      IntCellValue(50),
      TextCellValue(''), // Inherits Desc
      TextCellValue(''), // Inherits Image or Override
      TextCellValue('Renk'),
      TextCellValue('Kırmızı'),
      TextCellValue('Beden'),
      TextCellValue('L'),
    ].map((e) => e as CellValue).toList());

    // 3. Add Reference Sheets (Categories & Brands)
    _addReferenceSheet(excel, 'Kategoriler', await _categoryRepo.getAllCategoriesMap());
    _addReferenceSheet(excel, 'Markalar', await _brandRepo.getAllBrandsMap());

    // 4. Save & Download
    var fileBytes = excel.save();
    if (fileBytes != null) {
      await FileSaver.instance.saveFile(
        name: 'urun_yukleme_sablonu',
        bytes: Uint8List.fromList(fileBytes),
        mimeType: MimeType.microsoftExcel,
      );
    }
  }

  void _addReferenceSheet(Excel excel, String name, Map<String, String> data) {
    if (data.isEmpty) return;
    var sheet = excel[name];
    sheet.appendRow([TextCellValue('İsim'), TextCellValue('ID (Sistem)')]);
    data.forEach((k, v) {
      sheet.appendRow([TextCellValue(k), TextCellValue(v)]);
    });
  }

  /// Universal Import: Import with dynamic column mapping
  /// [rows]: Parsed CSV rows (first row is header)
  /// [mapping]: header_name -> system_key
  Future<int> importWithMapping({
    required List<List<dynamic>> rows,
    required Map<String, String> mapping,
    required String storeId,
  }) async {
     try {
       if (rows.length < 2) return 0; // Header + 1 Data
       
       final headers = rows.first.map((e) => e.toString()).toList();
       
       List<Map<String, dynamic>> parsedRows = [];
       
       for (var i = 1; i < rows.length; i++) {
         var row = rows[i];
         if (row.isEmpty) continue;
         
         // Helper to safely get value by system key
         String? getValue(String systemKey) {
            // Find which header maps to this key
            String? mappedHeader;
            for (var entry in mapping.entries) {
               if (entry.value == systemKey) {
                 mappedHeader = entry.key;
                 break;
               }
            }
            if (mappedHeader == null) return null;
            
            final index = headers.indexOf(mappedHeader);
            if (index == -1 || index >= row.length) return null;
            
            return row[index].toString().trim();
         }
         
         final name = getValue('name') ?? '';
         var sku = getValue('sku') ?? '';
         final parentSku = getValue('parent_sku') ?? '';
         
         if (sku.isEmpty && name.isNotEmpty) {
           sku = _generateStandardSku(getValue('category_path'));
         }
         
         if (sku.isEmpty) continue;
         
         final priceStr = getValue('price')?.replaceAll(',', '.') ?? '0';
         final costStr = getValue('cost_price')?.replaceAll(',', '.') ?? '0';

         // Split images
         final rawImages = getValue('image_url')?.toString().split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList() ?? [];
         String? mainImage;
         List<String>? galleryImages;
         
         if (rawImages.isNotEmpty) {
           mainImage = rawImages.first;
           if (rawImages.length > 1) {
             galleryImages = rawImages.sublist(1);
           }
         }

         // Fix Parent SKU
         String? finalParentSku = parentSku;
         if (finalParentSku.trim().isEmpty) finalParentSku = null;

         // Parse Dynamic Attributes (WooCommerce Style: Attribute 1 name, Attribute 1 value)
         Map<String, String> specs = {};
         for (var hIdx = 0; hIdx < headers.length; hIdx++) {
            final header = headers[hIdx];
            final nameMatch = RegExp(r'Attribute (\d+) name', caseSensitive: false).firstMatch(header);
            
            if (nameMatch != null) {
               // Found an Attribute Name column (e.g. Attribute 1 name)
               final attrId = nameMatch.group(1); // '1'
               final attrName = row.length > hIdx ? row[hIdx]?.toString().trim() ?? '' : '';
               
               if (attrName.isNotEmpty) {
                  // Find corresponding value column (Attribute 1 value)
                  // We iterate headers again or can find index directly if predictable?
                  // Headers order isn't guaranteed, so let's find index of 'Attribute 1 value'
                  final valHeaderIndex = headers.indexWhere((h) => h.toLowerCase() == 'attribute $attrId value');
                  
                  if (valHeaderIndex != -1 && valHeaderIndex < row.length) {
                     final attrVal = row[valHeaderIndex]?.toString().trim() ?? '';
                     if (attrVal.isNotEmpty) {
                        specs[attrName] = attrVal;
                     }
                  }
               }
            }
         }

         parsedRows.add({
           'store_id': storeId,
           'name': name,
           'sku': sku,
           'parent_sku': finalParentSku,
           'category_path': getValue('category_path') ?? '',
           'brand_name': getValue('brand_name') ?? '',
           'price': double.tryParse(priceStr) ?? 0,
           'cost_price': double.tryParse(costStr) ?? 0,
           'stock_quantity': int.tryParse(getValue('stock_quantity') ?? '0') ?? 0,
           'description': getValue('description') ?? '',
           'image_url': mainImage,
           'gallery_urls': galleryImages,
           'variant_type_1': getValue('variant_type_1') ?? '',
           'variant_value_1': getValue('variant_value_1') ?? '',
           'variant_type_2': getValue('variant_type_2') ?? '',
           'variant_value_2': getValue('variant_value_2') ?? '',
           'is_active': true,
           'stock_status': (int.tryParse(getValue('stock_quantity') ?? '0') ?? 0) > 0 ? 'in_stock' : 'out_of_stock',
           'specifications': specs.isNotEmpty ? specs : null,
         });
       }
       
       return await _processImportData(parsedRows, storeId);
       
     } catch (e) {
       print('Universal Import Error: $e');
       rethrow;
     }
  }

  /// Import from CSV (Universal & Recommended)
  Future<int> importFromCsv(String storeId) async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv', 'txt'],
        withData: true,
      );

      if (result == null || result.files.isEmpty || result.files.first.bytes == null) return 0;

      // Decode bytes to string
      final csvString = utf8.decode(result.files.first.bytes!);
      final List<List<dynamic>> rows = const CsvToListConverter().convert(csvString, eol: '\n');

      if (rows.isEmpty) return 0;

      // Parse CSV Rows -> List<Map>
      List<Map<String, dynamic>> parsedRows = [];
      
      // Assume Row 0 is header, start from 1
      for (var i = 1; i < rows.length; i++) {
        var row = rows[i];
        if (row.isEmpty) continue;

        String get(int idx) => idx < row.length ? row[idx].toString().trim() : '';

        // Mapping (matches downloadTemplateCsv order)
        String name = get(0);
        String sku = get(1);
        String parentSku = get(2);
        
        if (sku.isEmpty && name.isNotEmpty) {
           sku = _generateStandardSku(get(3));
        }
        if (sku.isEmpty) continue;

        parsedRows.add({
          'store_id': storeId,
          'name': name,
          'sku': sku,
          'parent_sku': parentSku,
          'category_path': get(3), // Temp field for lookup
          'brand_name': get(4),    // Temp field for lookup
          'price': double.tryParse(get(5).replaceAll(',', '.')) ?? 0,
          'cost_price': double.tryParse(get(6).replaceAll(',', '.')) ?? 0,
          'stock_quantity': int.tryParse(get(7)) ?? 0,
          'description': get(8),
          'image_url': get(9).isNotEmpty ? get(9) : null,
          'variant_type_1': get(10),
          'variant_value_1': get(11),
          'variant_type_2': get(12),
          'variant_value_2': get(13),
          'is_active': true,
          'stock_status': (int.tryParse(get(7)) ?? 0) > 0 ? 'in_stock' : 'out_of_stock',
        });
      }

      return await _processImportData(parsedRows, storeId);

    } catch (e) {
      print('CSV Import Error: $e');
      rethrow;
    }
  }

  /// Original Excel Import (Wrapped)
  Future<int> importProducts({required String storeId}) async {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['xlsx'],
        withData: true,
      );

      if (result == null || result.files.isEmpty || result.files.first.bytes == null) return 0;

      var excel = Excel.decodeBytes(result.files.first.bytes!);
      var table = excel.tables[excel.tables.keys.first];
      if (table == null) return 0;

      List<Map<String, dynamic>> parsedRows = [];
      
      for (var i = 1; i < table.maxRows; i++) {
         var row = table.rows[i];
         if (row.isEmpty) continue;
         
         String get(int idx) {
             if (idx >= row.length) return '';
             final val = row[idx]?.value?.toString() ?? '';
             final trimmed = val.trim();
             if (trimmed.toLowerCase() == 'nan' || trimmed.toLowerCase() == 'null') return '';
             return trimmed;
         }

        String name = get(0);
        String sku = get(1);
        
        if (sku.isEmpty && name.isNotEmpty) sku = _generateStandardSku(get(3));
        if (sku.isEmpty) continue;

        parsedRows.add({
          'store_id': storeId,
          'name': name,
          'sku': sku,
          'parent_sku': get(2),
          'category_path': get(3),
          'brand_name': get(4),
          'price': double.tryParse(get(5).replaceAll(',', '.')) ?? 0,
          'cost_price': double.tryParse(get(6).replaceAll(',', '.')) ?? 0,
          'stock_quantity': int.tryParse(get(7)) ?? 0,
          'description': get(8),
          'image_url': get(9).isNotEmpty ? get(9).split(',').first.trim() : null, // Excel might have CSV-like images
          'variant_type_1': get(10),
          'variant_value_1': get(11),
          'variant_type_2': get(12),
          'variant_value_2': get(13),
          'is_active': true,
          'stock_status': (int.tryParse(get(7)) ?? 0) > 0 ? 'in_stock' : 'out_of_stock',
        });
      }
      
      return await _processImportData(parsedRows, storeId);
  }

  /// Core Processor: Validates, Lookups, Splits, and Batches to DB
  Future<int> _processImportData(List<Map<String, dynamic>> rawRows, String storeId) async {
      try {
      // 1. Prepare Lookups (Bulk)
      final categoryMap = await _categoryRepo.getAllCategoriesMap(); 
      final brandMap = await _brandRepo.getAllBrandsMap();

      Map<String, Map<String, dynamic>> parents = {};
      List<Map<String, dynamic>> variants = [];

      // 2. Resolve IDs & Separate Parents/Variants
      for (var row in rawRows) {
         // Resolve Category & Brand
         final catName = row['category_path']?.toString().toLowerCase() ?? '';
         final brandName = row['brand_name']?.toString().toLowerCase() ?? '';
         
         // Auto-Create Logic
         String? catId = categoryMap[catName];
         if (catId == null && catName.isNotEmpty) {
            catId = await _ensureCategory(catName, row['store_id']);
            if (catId != null) categoryMap[catName] = catId; // Cache it
         }
         
         String? brandId = brandMap[brandName];
         if (brandId == null && brandName.isNotEmpty) {
            brandId = await _ensureBrand(brandName, row['store_id']);
            if (brandId != null) brandMap[brandName] = brandId; // Cache it
         }

         row['category_id'] = catId;
         row['brand_id'] = brandId;
         
         // Clean temp fields
         row.remove('category_path');
         row.remove('brand_name');

         if (row['parent_sku'] == null || row['parent_sku'].toString().isEmpty) {
            parents[row['sku']] = row;
         } else {
            variants.add(row);
         }
      }

      // 3. BULK FETCH: Check existing SKUs
      final existingSkuMap = await _productRepo.findBySkus(parents.keys.toList(), storeId);

      // 4. Separate Updates vs Inserts
      List<Map<String, dynamic>> toInsert = [];
      List<Map<String, dynamic>> toUpdate = [];

      for (var sku in parents.keys) {
        var p = parents[sku]!;
        
        // Final Cleanup
        // p.remove('variant_type_1'); ... handled by specific map copy mostly
        // But better to construct a clean map for DB
        Map<String, dynamic> dbRow = {
           'store_id': p['store_id'],
           'name': p['name'],
           'sku': p['sku'],
           'category_id': p['category_id'],
           'brand_id': p['brand_id'],
           'price': p['price'],
           'cost_price': p['cost_price'],
           'stock_quantity': p['stock_quantity'],
           'stock_status': p['stock_status'],
           'description': p['description'],
           'image_url': p['image_url'], // URL logic: As is. R2 migration tool handles cleanup later.
           'gallery_urls': p['gallery_urls'],
           'is_active': true,
           'specifications': p['specifications'], // JSONB field
        };

        if (existingSkuMap.containsKey(sku)) {
          dbRow['id'] = existingSkuMap[sku];
          toUpdate.add(dbRow);
          p['db_id'] = existingSkuMap[sku];
        } else {
           final name = p['name']?.toString() ?? 'product';
           dbRow['slug'] = name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '-') + '-${DateTime.now().microsecondsSinceEpoch.toString().substring(8)}';
           toInsert.add(dbRow);
        }
      }
      
      int successCount = 0;
      const batchSize = 50;

      // 5. BATCH INSERT
      for (var i = 0; i < toInsert.length; i += batchSize) {
        var batch = toInsert.sublist(i, (i + batchSize > toInsert.length) ? toInsert.length : i + batchSize);
        try {
          final response = await _productRepo.client.from('products').insert(batch).select('id, sku');
          for (var row in (response as List)) {
             final sku = row['sku']?.toString();
             if (sku != null && parents.containsKey(sku)) {
                parents[sku]?['db_id'] = row['id'];
             }
          }
          successCount += batch.length;
        } catch (e) {
           print('Batch insert error: $e');
           // Fallback logic could go here
        }
      }

      // 6. BATCH UPDATE
      for (var i = 0; i < toUpdate.length; i += batchSize) {
        var batch = toUpdate.sublist(i, (i + batchSize > toUpdate.length) ? toUpdate.length : i + batchSize);
        try {
          await _productRepo.client.from('products').upsert(batch); // Upsert is safe for ID updates
          successCount += batch.length;
        } catch (e) {
          print('Batch update error: $e');
        }
      }

      // 7. Handle Variants
      // Need parent IDs.
      // Fetch any missing parent IDs (if variants point to parents we didn't just touch)
      Set<String> neededParents = variants.map((v) => v['parent_sku'].toString()).toSet();
      // Remove ones we know
      neededParents.removeWhere((sku) => parents[sku]?['db_id'] != null);
      
      if (neededParents.isNotEmpty) {
         final extraParents = await _productRepo.findBySkus(neededParents.toList(), storeId);
         for (var sku in extraParents.keys) {
             // Mock parent map entry just for ID lookup
             parents[sku] = {'db_id': extraParents[sku]};
         }
      }

      List<Map<String, dynamic>> variantBatch = [];
      for (var v in variants) {
          final pSku = v['parent_sku'];
          final pId = parents[pSku]?['db_id'];
          if (pId == null) continue; // Orphan variant

          Map<String, dynamic> options = {};
          if (v['variant_type_1'].toString().isNotEmpty) options[v['variant_type_1']] = v['variant_value_1'];
          if (v['variant_type_2'].toString().isNotEmpty) options[v['variant_type_2']] = v['variant_value_2'];

          variantBatch.add({
             'product_id': pId,
             'name': v['name'],
             'sku': v['sku'],
             'price': v['price'],
             'stock_quantity': v['stock_quantity'],
             'stock_status': v['stock_status'],
             'options': options
          });
      }

      // Insert Variants
      for (var i = 0; i < variantBatch.length; i += batchSize) {
         var batch = variantBatch.sublist(i, (i + batchSize > variantBatch.length) ? variantBatch.length : i + batchSize);
         try {
            await _productRepo.client.from('product_variants').upsert(batch, onConflict: 'sku'); // Use upsert for variants too
         } catch (e) {
            print('Variant batch error: $e');
         }
      }

      return successCount;
      } catch (e) {
        print('Process Data Error: $e');
        rethrow;
      }
  }

  /// Import products from JSON file (simpler and more reliable than Excel)
  /// Uses "Smart Upsert" strategy:
  /// 1. Look up existing SKUs to find their IDs and SLUGs
  /// 2. If product exists, reuse ID and Slug (update)
  /// 3. If product is new, generate ID and Slug (insert)
  Future<int> importFromJson(String storeId) async {
    try {
      // Pick JSON file
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
        withData: true,
      );

      if (result == null || result.files.isEmpty || result.files.first.bytes == null) return 0;

      final jsonString = utf8.decode(result.files.first.bytes!);
      final List<dynamic> rawProducts = json.decode(jsonString);
      
      print('JSON Import: ${rawProducts.length} items found');

      // Prepare lookups
      Map<String, String?> categoryMap = await _categoryRepo.getAllCategoriesMap(); 
      final brandMap = await _brandRepo.getAllBrandsMap();
      
      // Collect SKUs
      Set<String> allSkus = {};
      for (var item in rawProducts) {
        final sku = item['sku']?.toString().trim() ?? '';
        if (sku.isNotEmpty) allSkus.add(sku);
      }
      
      // Bulk fetch existing ID + SLUG
      Map<String, Map<String, dynamic>> existingProductMap = {};
      const chunkSize = 100;
      final skuList = allSkus.toList();
      
      for (var i = 0; i < skuList.length; i += chunkSize) {
        var chunk = skuList.sublist(i, (i + chunkSize > skuList.length) ? skuList.length : i + chunkSize);
        final response = await _productRepo.client
            .from('products')
            .select('id, sku, slug')
            .eq('store_id', storeId)
            .filter('sku', 'in', chunk);
            
        for (var row in (response as List)) {
          final sku = row['sku']?.toString() ?? '';
          if (sku.isNotEmpty) {
            existingProductMap[sku] = {
              'id': row['id'], 
              'slug': row['slug'] // CRITICAL: Preserve slug
            };
          }
        }
      }
      print('Found ${existingProductMap.length} existing products by SKU.');

      // Auto-create missing categories
      Set<String> missingCategories = {};
      for (var item in rawProducts) {
        final category = item['category']?.toString().toLowerCase().trim() ?? '';
        if (category.isNotEmpty && !categoryMap.containsKey(category)) {
          missingCategories.add(category);
        }
      }
      
      if (missingCategories.isNotEmpty) {
        print('Creating ${missingCategories.length} new categories...');
        for (var catName in missingCategories) {
          try {
            final slug = catName.replaceAll(RegExp(r'[^a-z0-9]'), '-');
            final newCat = await _categoryRepo.client.from('categories').insert({
              'name': catName[0].toUpperCase() + catName.substring(1), 
              'slug': slug,
              'store_id': storeId,
            }).select('id').single();
            categoryMap[catName] = newCat['id'] as String;
          } catch (e) {
             final existing = await _categoryRepo.client.from('categories').select('id').eq('slug', catName.replaceAll(RegExp(r'[^a-z0-9]'), '-')).maybeSingle();
             if (existing != null) categoryMap[catName] = existing['id'] as String;
          }
        }
      }

      Map<String, Map<String, dynamic>> parents = {};
      List<Map<String, dynamic>> variants = [];

      for (var item in rawProducts) {
        final name = item['name']?.toString() ?? '';
        final sku = item['sku']?.toString().trim() ?? '';
        final parentSku = item['parent_sku']?.toString().trim() ?? '';
        
        if (name.isEmpty || sku.isEmpty) continue;

        final category = item['category']?.toString().toLowerCase() ?? '';
        final brand = item['brand']?.toString().toLowerCase() ?? '';
        
        Map<String, dynamic> data = {
          'store_id': storeId,
          'name': name,
          'sku': sku,
          'category_id': categoryMap[category],
          'brand_id': brandMap[brand],
          'price': (item['price'] as num?)?.toDouble() ?? 0,
          'cost_price': (item['cost'] as num?)?.toDouble() ?? 0,
          'stock_quantity': (item['stock'] as num?)?.toInt() ?? 0,
          'stock_status': (item['stock'] as num? ?? 0) > 0 ? 'in_stock' : 'out_of_stock',
          'description': item['description']?.toString() ?? '',
          'image_url': item['image_url']?.toString(),
          'is_active': true,
          'variant_type': item['variant_type']?.toString() ?? '',
          'variant_value': item['variant_value']?.toString() ?? '',
          'parent_sku': parentSku,
        };

        if (parentSku.isEmpty) {
          // PARENT
          if (existingProductMap.containsKey(sku)) {
            final existing = existingProductMap[sku]!;
            data['id'] = existing['id'];
            data['slug'] = existing['slug']; // Reuse existing slug
          }
          parents[sku] = data;
        } else {
          variants.add(data);
        }
      }

      int successCount = 0;
      const batchSize = 50;

      // Prepare Parent List
      List<Map<String, dynamic>> parentList = [];
      for (var sku in parents.keys) {
        var p = Map<String, dynamic>.from(parents[sku]!);
        p.remove('variant_type');
        p.remove('variant_value');
        p.remove('parent_sku');
        
        // Generate slug if new (id not present) OR if existing one was somehow null (defensive)
        if (!p.containsKey('id') || p['slug'] == null) {
           final name = p['name']?.toString() ?? 'product';
           p['slug'] = name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '-') + '-${DateTime.now().microsecondsSinceEpoch.toString().substring(8)}';
        }
        
        parentList.add(p);
      }

      // Batch UPSERT Parents
      for (var i = 0; i < parentList.length; i += batchSize) {
        var batch = parentList.sublist(i, (i + batchSize > parentList.length) ? parentList.length : i + batchSize);
        try {
          final response = await _productRepo.client.from('products').upsert(batch).select('id, sku');
          for (var row in (response as List)) {
            final sku = row['sku']?.toString() ?? '';
            if (sku.isNotEmpty && parents.containsKey(sku)) {
              parents[sku]?['db_id'] = row['id'];
            }
          }
          successCount += batch.length;
        } catch (e) {
          print('Parent batch upsert error: $e');
          // Fallback to single upserts
          for (var p in batch) {
            try {
              final result = await _productRepo.client.from('products').upsert(p).select('id, sku');
              if ((result as List).isNotEmpty) {
                 final sku = result[0]['sku']?.toString() ?? '';
                 if (parents.containsKey(sku)) parents[sku]?['db_id'] = result[0]['id'];
                 successCount++;
              }
            } catch (e2) {
              print('Single parent upsert error: $e2');
            }
          }
        }
      }

      // Prepare Variants
      Set<String> orphanParentSkus = {};
      Set<String> variantSkus = {};
      
      for (var v in variants) {
        String pSku = v['parent_sku']?.toString() ?? '';
        String vSku = v['sku']?.toString() ?? '';
        
        if (pSku.isNotEmpty && (parents[pSku] == null || parents[pSku]?['db_id'] == null)) {
          orphanParentSkus.add(pSku);
        }
        if (vSku.isNotEmpty) {
          variantSkus.add(vSku);
        }
      }
      
      // Fetch missing parent IDs
      if (orphanParentSkus.isNotEmpty) {
        final missingSkus = orphanParentSkus.toList();
        for (var i = 0; i < missingSkus.length; i += chunkSize) {
          var chunk = missingSkus.sublist(i, (i + chunkSize > missingSkus.length) ? missingSkus.length : i + chunkSize);
          final response = await _productRepo.client
              .from('products')
              .select('id, sku')
              .eq('store_id', storeId)
              .filter('sku', 'in', chunk);
          for (var row in (response as List)) {
             final sku = row['sku']?.toString() ?? '';
             if (sku.isNotEmpty) {
               // Update existing map, slug doesn't matter for fetching parent ID
               existingProductMap[sku] = {'id': row['id'], 'slug': ''};
             }
          }
        }
      }

      // Bulk Fetch Existing Variant IDs (to enable ID-based Upsert)
      Map<String, String> existingVariantIds = {};
      if (variantSkus.isNotEmpty) {
         final vSkuList = variantSkus.toList();
         for (var i = 0; i < vSkuList.length; i += chunkSize) {
            var chunk = vSkuList.sublist(i, (i + chunkSize > vSkuList.length) ? vSkuList.length : i + chunkSize);
            final response = await _productRepo.client
                .from('product_variants')
                .select('id, sku')
                .filter('sku', 'in', chunk);
            
            for (var row in (response as List)) {
               final sku = row['sku']?.toString() ?? '';
               if (sku.isNotEmpty) {
                  existingVariantIds[sku] = row['id'] as String;
               }
            }
         }
      }

      List<Map<String, dynamic>> variantBatch = [];
      for (var v in variants) {
        String parentSku = v['parent_sku']?.toString() ?? '';
        String? parentId = parents[parentSku]?['db_id'] ?? existingProductMap[parentSku]?['id'];

        if (parentId == null) continue;

        Map<String, dynamic> options = {};
        final vType = v['variant_type']?.toString() ?? '';
        final vValue = v['variant_value']?.toString() ?? '';
        if (vType.isNotEmpty) options[vType] = vValue;

        final vSku = v['sku']?.toString() ?? '';
        
        final vData = {
          'product_id': parentId,
          'name': v['name'],
          'sku': vSku,
          'price': v['price'],
          'stock_quantity': v['stock_quantity'],
          'stock_status': v['stock_status'],
          'options': options,
          'is_active': true,
        };

        // Attach ID if exists (enables UPDATE)
        if (existingVariantIds.containsKey(vSku)) {
           vData['id'] = existingVariantIds[vSku];
        }

        variantBatch.add(vData);
      }

      // Separate into Insert vs Update for Variants to avoid Upsert ambiguity
      List<Map<String, dynamic>> variantsToInsert = [];
      List<Map<String, dynamic>> variantsToUpdate = [];

      for (var i = 0; i < variantBatch.length; i++) {
        final v = variantBatch[i];
        if (v.containsKey('id')) {
          variantsToUpdate.add(v);
        } else {
          variantsToInsert.add(v);
        }
      }

      print('Variants: ${variantsToInsert.length} to Insert, ${variantsToUpdate.length} to Update');

      // 1. Batch Insert New Variants
      for (var i = 0; i < variantsToInsert.length; i += batchSize) {
        var batch = variantsToInsert.sublist(i, (i + batchSize > variantsToInsert.length) ? variantsToInsert.length : i + batchSize);
        try {
          await _productRepo.client.from('product_variants').insert(batch);
          print('Inserted variant batch ${i ~/ batchSize + 1}');
        } catch (e) {
          print('Variant insert error: $e');
        }
      }

      // 2. Batch Update Existing Variants
      for (var i = 0; i < variantsToUpdate.length; i += batchSize) {
        var batch = variantsToUpdate.sublist(i, (i + batchSize > variantsToUpdate.length) ? variantsToUpdate.length : i + batchSize);
        try {
          // Standard upsert is fine here because they ALL have IDs (Primary Key)
          await _productRepo.client.from('product_variants').upsert(batch);
          print('Updated variant batch ${i ~/ batchSize + 1}');
        } catch (e) {
          print('Variant update error: $e');
        }
      }
      
      return successCount;

    } catch (e, stackTrace) {
      print('JSON Import Error: $e');
      print('Stack trace: $stackTrace');
      rethrow;
    }
  }

  /// Migrate external image URLs to R2
  /// Downloads images from external URLs, uploads to R2, updates DB
  /// Returns (successCount, failCount)
  Future<Map<String, int>> migrateImagesToR2({
    required String storeId,
    required ImageUploadService uploadService,
    void Function(int current, int total, String productName)? onProgress,
  }) async {
    int successCount = 0;
    int failCount = 0;

    try {
      // 1. Fetch all products with external image URLs
      final response = await _productRepo.client
          .from('products')
          .select('id, name, image_url, gallery_urls')
          .eq('store_id', storeId)
          .filter('deleted_at', 'is', null);

      final products = response as List;
      final total = products.length;

      // R2 domain check (if already on R2, skip)
      bool isR2Url(String? url) {
        if (url == null || url.isEmpty) return true;
        // Check if URL is already on R2 (contains our R2 domain)
        return url.contains('r2.cloudflarestorage.com') || 
               url.contains('pub-') || // R2 public bucket pattern
               url.contains('hlwlikit'); // Our domain
      }

      for (var i = 0; i < products.length; i++) {
        final product = products[i];
        final String id = product['id'];
        final String name = product['name'] ?? 'Ürün';
        String? imageUrl = product['image_url'];
        List<dynamic>? galleryUrls = product['gallery_urls'];

        onProgress?.call(i + 1, total, name);

        bool needsUpdate = false;
        String? newImageUrl;
        List<String>? newGalleryUrls;

        // Process main image
        if (imageUrl != null && imageUrl.isNotEmpty && !isR2Url(imageUrl)) {
          try {
            final migratedUrl = await _downloadAndUploadToR2(imageUrl, uploadService);
            if (migratedUrl != null) {
              newImageUrl = migratedUrl;
              needsUpdate = true;
            }
          } catch (e) {
            print('Failed to migrate main image for $name: $e');
          }
        }

        // Process gallery images
        if (galleryUrls != null && galleryUrls.isNotEmpty) {
          newGalleryUrls = [];
          for (var url in galleryUrls) {
            final urlStr = url.toString();
            if (!isR2Url(urlStr)) {
              try {
                final migratedUrl = await _downloadAndUploadToR2(urlStr, uploadService);
                newGalleryUrls.add(migratedUrl ?? urlStr);
                if (migratedUrl != null) needsUpdate = true;
              } catch (e) {
                newGalleryUrls.add(urlStr); // Keep original on failure
                print('Failed to migrate gallery image for $name: $e');
              }
            } else {
              newGalleryUrls.add(urlStr);
            }
          }
        }

        // Update product if any images migrated
        if (needsUpdate) {
          try {
            Map<String, dynamic> updateData = {};
            if (newImageUrl != null) updateData['image_url'] = newImageUrl;
            if (newGalleryUrls != null) updateData['gallery_urls'] = newGalleryUrls;

            await _productRepo.client
                .from('products')
                .update(updateData)
                .eq('id', id);

            successCount++;
          } catch (e) {
            print('Failed to update product $name: $e');
            failCount++;
          }
        }
      }

      return {'success': successCount, 'failed': failCount};

    } catch (e) {
      print('Image migration error: $e');
      rethrow;
    }
  }

  /// Helper: Download external image and upload to R2
  Future<String?> _downloadAndUploadToR2(String url, ImageUploadService uploadService) async {
    try {
      // Download image
      final response = await http.get(Uri.parse(url));
      if (response.statusCode != 200) {
        print('Failed to download image: $url (${response.statusCode})');
        return null;
      }

      // Get filename from URL or generate one
      final uri = Uri.parse(url);
      String filename = uri.pathSegments.isNotEmpty 
          ? uri.pathSegments.last 
          : 'image_${DateTime.now().millisecondsSinceEpoch}.jpg';

      // Determine content type
      String contentType = 'image/jpeg';
      if (filename.endsWith('.png')) contentType = 'image/png';
      if (filename.endsWith('.webp')) contentType = 'image/webp';
      if (filename.endsWith('.gif')) contentType = 'image/gif';

      // Upload to R2
      final r2Url = await uploadService.uploadImage(
        response.bodyBytes,
        filename,
        contentType: contentType,
      );

      return r2Url;
    } catch (e) {
      print('Error migrating image $url: $e');
      return null;
    }
  }
  // --- Auto-Create Helpers ---
  
  Future<String?> _ensureCategory(String name, String storeId) async {
     try {
       final slug = name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '-');
       final data = {
         'name': name,
         'slug': slug,
         'store_id': storeId,
         'is_active': true,
       };
       final res = await _categoryRepo.create(data);
       return res.id;
     } catch (e) {
       print('Auto-Create Category Error: $e');
       return null;
     }
  }

  Future<String?> _ensureBrand(String name, String storeId) async {
     try {
       final slug = name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '-');
       final data = {
         'name': name,
         'slug': slug,
         'store_id': storeId,
         'is_active': true,
       };
       final res = await _brandRepo.create(data);
       return res.id;
     } catch (e) {
       print('Auto-Create Brand Error: $e');
       return null;
     }
  }
}
