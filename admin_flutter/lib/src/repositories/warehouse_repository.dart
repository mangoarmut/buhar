import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/warehouse.dart';

class WarehouseRepository {
  final SupabaseClient _client = Supabase.instance.client;

  Future<List<Warehouse>> getWarehouses() async {
    final response = await _client
        .from('warehouses')
        .select()
        .eq('is_active', true)
        .order('name');
        
    return (response as List).map((e) => Warehouse.fromJson(e)).toList();
  }
}
