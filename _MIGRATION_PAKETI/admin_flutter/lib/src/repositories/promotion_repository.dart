
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/models.dart';

class PromotionRepository {
  final _client = Supabase.instance.client;

  Future<List<Promotion>> getPromotions() async {
    final response = await _client
        .from('promotions')
        .select()
        .order('created_at', ascending: false);
    
    return (response as List).map((e) => Promotion.fromJson(e)).toList();
  }

  Future<Promotion> create(Map<String, dynamic> data) async {
    try {
      final response = await _client
          .from('promotions')
          .insert(data)
          .select()
          .single();
      return Promotion.fromJson(response);
    } catch (e) {
      print('Promotion Create Error: $e'); // Debug log
      rethrow;
    }
  }

  Future<void> update(String id, Map<String, dynamic> data) async {
    await _client.from('promotions').update(data).eq('id', id);
  }
  
  Future<void> delete(String id) async {
    await _client.from('promotions').delete().eq('id', id);
  }
}
