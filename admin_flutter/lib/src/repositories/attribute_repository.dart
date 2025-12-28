import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/models.dart';

class AttributeRepository {
  final SupabaseClient _client = Supabase.instance.client;

  /// Fetches all attributes with their values
  Future<List<ProductAttribute>> getAttributes() async {
    final response = await _client.from('attributes').select('*, attribute_values(*)').order('name');
    
    // Values need sorting manually if not done by Supabase (or we can use order params in subquery if supported, but simpler here)
    final list = (response as List).map((e) => ProductAttribute.fromJson(e)).toList();
    
    // Sort values too?
    return list;
  }

  /// Create a new Attribute definition (e.g. "VG/PG")
  Future<ProductAttribute> createAttribute(String name, String code) async {
    final res = await _client
        .from('attributes')
        .insert({'name': name, 'code': code})
        .select()
        .single();
    return ProductAttribute.fromJson(res);
  }
  
  /// Update Attribute
  Future<void> updateAttribute(String id, String name, String code) async {
    await _client.from('attributes').update({'name': name, 'code': code}).eq('id', id);
  }

  /// Create a new Value for an Attribute (e.g. "70/30" for "vg_pg")
  Future<AttributeValue> createAttributeValue(String attributeId, String value, {String? colorHex}) async {
    final res = await _client
        .from('attribute_values')
        .insert({
          'attribute_id': attributeId, 
          'value': value,
          'color_hex': colorHex
        })
        .select()
        .single();
    return AttributeValue.fromJson(res);
  }

  /// Link attributes to a product
  Future<void> saveProductAttributes(String productId, List<String> valueIds) async {
    // 1. Delete existing
    await _client.from('product_attributes').delete().eq('product_id', productId);
    
    // 2. Insert new
    if (valueIds.isNotEmpty) {
      final payload = valueIds.map((vid) => {
        'product_id': productId,
        'attribute_value_id': vid
      }).toList();
      
      await _client.from('product_attributes').insert(payload);
    }
  }

  /// Fetch selected values for a product
  Future<List<String>> getProductAttributeValues(String productId) async {
    final res = await _client
        .from('product_attributes')
        .select('attribute_value_id')
        .eq('product_id', productId);
        
    return (res as List).map((e) => e['attribute_value_id'] as String).toList();
  }

  /// Delete an entire attribute and its values
  Future<void> deleteAttribute(String id) async {
    await _client.from('attributes').delete().eq('id', id);
  }

  /// Delete a specific value from an attribute
  Future<void> deleteAttributeValue(String id) async {
    await _client.from('attribute_values').delete().eq('id', id);
  }
}
