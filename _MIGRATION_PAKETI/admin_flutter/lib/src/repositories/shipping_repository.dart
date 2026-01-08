import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/shipping_company.dart';

class ShippingRepository {
  final SupabaseClient _client = Supabase.instance.client;

  Future<List<ShippingCompany>> getCompanies({bool onlyActive = true}) async {
    var query = _client.from('shipping_companies').select();
    
    if (onlyActive) {
      query = query.eq('is_active', true);
    }
    
    final response = await query.order('name');
    return (response as List).map((e) => ShippingCompany.fromJson(e)).toList();
  }

  Future<void> addCompany(String name, String? trackingUrlPattern) async {
    await _client.from('shipping_companies').insert({
      'name': name,
      'tracking_url_pattern': trackingUrlPattern,
      'is_active': true,
    });
  }

  Future<void> updateCompany(String id, {String? name, String? trackingUrlPattern, bool? isActive}) async {
    final updates = <String, dynamic>{};
    if (name != null) updates['name'] = name;
    if (trackingUrlPattern != null) updates['tracking_url_pattern'] = trackingUrlPattern;
    if (isActive != null) updates['is_active'] = isActive;
    
    if (updates.isEmpty) return;

    await _client.from('shipping_companies').update(updates).eq('id', id);
  }

  Future<void> deleteCompany(String id) async {
    await _client.from('shipping_companies').delete().eq('id', id);
  }
}
