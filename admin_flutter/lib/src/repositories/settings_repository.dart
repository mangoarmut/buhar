import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/store_settings.dart';

class SettingsRepository {
  final _client = Supabase.instance.client;

  Future<StoreSettings> getSettings() async {
    try {
      final data = await _client
          .from('store_settings')
          .select()
          .single();
      return StoreSettings.fromJson(data);
    } catch (e) {
      // If table is empty or error, return default
      return StoreSettings(memberOnlyCart: false, memberOnlyCheckout: false);
    }
  }

  Future<void> updateSettings(StoreSettings settings) async {
    await _client.from('store_settings').upsert({
      'id': 1, // Singleton ID
      ...settings.toJson(),
      'updated_at': DateTime.now().toIso8601String(),
    });
  }
}
