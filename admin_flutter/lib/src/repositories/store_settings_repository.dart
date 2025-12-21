import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/store_settings.dart';

class StoreSettingsRepository {
  final SupabaseClient _client = Supabase.instance.client;

  Future<StoreSettings> getSettings() async {
    // Singleton row id=1
    final response = await _client.from('store_settings').select().eq('id', 1).maybeSingle();
    
    if (response == null) {
      // Create if not exists (should be handled by SQL default insert, but safe fallback)
      await _client.from('store_settings').insert({'id': 1});
      return StoreSettings(id: 1, minOrderAmount: 0, maxItemsPerOrder: 100, maintenanceMode: false, reviewsRequirePurchase: true);
    }
    
    return StoreSettings.fromJson(response);
  }

  Future<void> updateSettings(Map<String, dynamic> updates) async {
    await _client.from('store_settings').update(updates).eq('id', 1);
  }
}
