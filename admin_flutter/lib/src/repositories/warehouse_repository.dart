import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/warehouse.dart'; // Restored

class WarehouseRepository {
  final SupabaseClient _client = Supabase.instance.client;

  Future<List<Warehouse>> getWarehouses({String? storeId}) async {
    var query = _client
        .from('warehouses')
        .select()
        .eq('is_active', true);

    if (storeId != null) {
      query = query.eq('store_id', storeId);
    }

    final response = await query.order('name');
        
    return (response as List).map((e) => Warehouse.fromJson(e)).toList();
  }
}
