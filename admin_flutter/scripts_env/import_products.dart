import 'dart:convert';
import 'dart:io';
import 'package:supabase/supabase.dart';

// Configuration
const supabaseUrl = String.fromEnvironment('SUPABASE_URL', defaultValue: 'https://qciozyhteeccjxanvhcf.supabase.co');
const supabaseKey = String.fromEnvironment('SUPABASE_ANON_KEY', defaultValue: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InFjaW96eWh0ZWVjY2p4YW52aGNmIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Njg4NTMzNzQsImV4cCI6MjA4NDQyOTM3NH0.oS-zN2p3KYP-R5Y_4M8gV-YHrm0zlTKy83HiPjseCxM');
const jsonFilePath = '/home/gokhan/Masaüstü/monorepo/woocommerce_import.json';

Future<void> main() async {
  print('Starting import...');
  final supabase = SupabaseClient(supabaseUrl, supabaseKey);
  
  // Authenticate as Super Admin to bypass RLS
  try {
    await supabase.auth.signInWithPassword(
      email: 'mangoarmut@gmail.com',
      password: 'ksk1912.',
    );
    print('Authenticated as Super Admin.');
  } catch (e) {
    print('Failed to sign in: $e');
    return;
  }

  // 1. Read JSON
  final file = File(jsonFilePath);
  if (!await file.exists()) {
    print('Error: JSON file not found at $jsonFilePath');
    return;
  }
  
  final jsonString = await file.readAsString();
  final List<dynamic> items = jsonDecode(jsonString);
  print('Found ${items.length} items to process.');

  // 2. Extract and Import Brands & Categories first
  final brands = <String, String>{}; // Name -> ID
  final categories = <String, String>{}; // Name -> ID
  
  // First pass: Collect unique brands and categories
  for (final item in items) {
    // Brand (Attribute 2)
    if (item['Attribute 2 name'] == 'Marka' && item['Attribute 2 value'] != null) {
      final brandName = item['Attribute 2 value'].toString().trim();
      if (brandName.isNotEmpty && !brands.containsKey(brandName)) {
        brands[brandName] = ''; // Placeholder
      }
    }
    
    // Categories (Comma separated, take first for now or handle split)
    if (item['Categories'] != null) {
       final cats = item['Categories'].toString().split(',');
       for (var cat in cats) {
         final catName = cat.trim();
         if (catName.isNotEmpty && !categories.containsKey(catName)) {
           categories[catName] = '';
         }
       }
    }
  }

  // Upsert Brands
  print('Importing ${brands.length} brands...');
  for (final brandName in brands.keys) {
    try {
      final slug = _slugify(brandName);
      final res = await supabase.from('brands').upsert({
        'name': brandName,
        'slug': slug,
      }, onConflict: 'slug').select().single();
      brands[brandName] = res['id'];
    } catch (e) {
      print('Error upserting brand $brandName: $e');
    }
  }

  // Upsert Categories
  print('Importing ${categories.length} categories...');
  for (final catName in categories.keys) {
    try {
      final slug = _slugify(catName);
      final res = await supabase.from('categories').upsert({
        'name': catName,
        'slug': slug,
      }, onConflict: 'slug').select().single();
      categories[catName] = res['id'];
    } catch (e) {
      print('Error upserting category $catName: $e');
    }
  }

  // 3. Process Products (Variable are parents, Variation are children)
  // We need to process parents first to get IDs for children
  final Map<String, String> parentSkuToId = {}; // SKU -> Product ID

  // Pass 2: Variable Products (Parents)
  print('Importing Parent Products...');
  for (final item in items) {
    if (item['Type'] == 'variable') {
       await _processProduct(supabase, item, brands, categories, parentSkuToId);
    }
  }
  
  // Pass 3: Variations (Children)
  print('Importing Variations...');
  for (final item in items) {
    if (item['Type'] == 'variation') {
       await _processVariation(supabase, item, parentSkuToId);
    }
  }
  
  print('Import completed!');
}

Future<void> _processProduct(
    SupabaseClient supabase, 
    Map<String, dynamic> item, 
    Map<String, String> brandMap, 
    Map<String, String> catMap,
    Map<String, String> skuMap
) async {
  final sku = item['SKU'];
  final name = item['Name'];
  if (sku == null || name == null) return;

  try {
    // Map Fields
    final brandName = item['Attribute 2 value'];
    final brandId = brandName != null ? brandMap[brandName] : null;
    
    // Category (Just take the first one)
    String? categoryId;
    if (item['Categories'] != null) {
      final firstCat = item['Categories'].toString().split(',').first.trim();
      categoryId = catMap[firstCat];
    }

    // Images
    List<String> images = [];
    if (item['Images'] != null) {
      images = item['Images'].toString().split(',').map((e) => e.trim()).toList();
    }
    final mainImage = images.isNotEmpty ? images.first : null;
    
    // Price (for variable product, maybe 0 or range, check 'Regular price')
    double price = 0;
    if (item['Regular price'] != null && item['Regular price'] != 'nan') {
      price = double.tryParse(item['Regular price'].toString()) ?? 0;
    }
    
    final slug = _slugify(name);

    final res = await supabase.from('products').upsert({
      'name': name,
      'slug': slug,
      'sku': sku,
      'description': item['Description'],
      'short_description': item['Short description'],
      'price': price,
      'brand_id': brandId,
      'category_id': categoryId,
      'image_url': mainImage,
      'gallery_urls': images,
      'is_active': item['Published'] == 1,
      'stock_status': item['In stock?'] == 1 ? 'in_stock' : 'out_of_stock',
    }, onConflict: 'sku').select().single();
    
    skuMap[sku] = res['id'];
    print('Imported Product: $sku');
    
  } catch (e) {
    print('Error importing product $sku: $e');
  }
}

Future<void> _processVariation(
    SupabaseClient supabase, 
    Map<String, dynamic> item, 
    Map<String, String> parentMap
) async {
  final sku = item['SKU'];
  final parentSku = item['Parent'];
  final name = item['Name'];
  
  if (sku == null || parentSku == null) return;
  
  final productId = parentMap[parentSku];
  if (productId == null) {
      print('Skipping variation $sku: Parent $parentSku not found.');
      return;
  }

  try {
    // Extract Options (Attribute 1 = Tip/Color/etc)
    final options = <String, dynamic>{};
    if (item['Attribute 1 name'] != null && item['Attribute 1 value'] != null) {
      options[item['Attribute 1 name']] = item['Attribute 1 value'];
      // Normalize 'Tip' to 'Color' if common? Or keep generic. 
      // User mentioned 'Tip' contains Color names.
    }
    
    double price = 0;
    if (item['Regular price'] != null && item['Regular price'] != 'nan') {
      price = double.tryParse(item['Regular price'].toString()) ?? 0;
    }
    
    int stock = 0;
    if (item['Stock'] != null) {
      stock = double.tryParse(item['Stock'].toString())?.toInt() ?? 0;
    }

    String? mainImage;
    if (item['Images'] != null) {
       mainImage = item['Images'].toString().split(',').first.trim();
    }

    await supabase.from('product_variants').upsert({
      'product_id': productId,
      'sku': sku,
      'name': name,
      'price': price,
      'stock_quantity': stock,
      'options': options,
      'image_url': mainImage,
      'stock_status': stock > 0 ? 'in_stock' : 'out_of_stock',
    }, onConflict: 'sku');
    
    print('Imported Variation: $sku');

  } catch (e) {
    print('Error importing variation $sku: $e');
  }
}

String _slugify(String input) {
  var slug = input.toLowerCase().trim();
  slug = slug.replaceAll(RegExp(r'[^a-z0-9]+'), '-');
  slug = slug.replaceAll(RegExp(r'^-+|-+$'), '');
  if (slug.isEmpty) return 'item-${DateTime.now().millisecondsSinceEpoch}';
  return slug;
}
