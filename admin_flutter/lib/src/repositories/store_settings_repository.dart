import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:buhar_server_client/buhar_server_client.dart';

class StoreSettingsRepository {
  final SupabaseClient _client = Supabase.instance.client;

  /// Fetches settings for a specific store. 
  /// If [storeId] is null, attempts to find the user's assigned store.
  Future<Store?> getStoreSettings({dynamic storeId}) async { // Changed to dynamic
    dynamic targetStoreId = storeId;

    if (targetStoreId == null) {
      final user = _client.auth.currentUser;
      if (user == null) return null;

      // Check profile for assigned_store_id
      final profile = await _client
          .from('profiles')
          .select('assigned_store_id, role')
          .eq('id', user.id)
          .maybeSingle();
      
      if (profile != null) {
         targetStoreId = profile['assigned_store_id'];
         
         // Fallback for Super Admin: Get first store if not assigned
         if (targetStoreId == null && profile['role'] == 'super_admin') {
            final firstStore = await _client.from('stores').select('id').order('id', ascending: true).limit(1).maybeSingle();
            targetStoreId = firstStore?['id'];
         }
      }
    }

    if (targetStoreId == null) return null;

    final response = await _client
        .from('stores')
        .select()
        .eq('id', targetStoreId)
        .maybeSingle();
    
    if (response == null) return null;
    
    return Store.fromJson(response);
  }

  Future<void> updateStoreSettings(String storeId, Map<String, dynamic> updates) async {
    await _client.from('stores').update(updates).eq('id', storeId);
  }
  
  /// Get all stores (Super Admin only)
  Future<List<Store>> getAllStores() async {
    final response = await _client
        .from('stores')
        .select()
        .order('name', ascending: true);
    
    return (response as List).map((json) => Store.fromJson(json)).toList();
  }
}
