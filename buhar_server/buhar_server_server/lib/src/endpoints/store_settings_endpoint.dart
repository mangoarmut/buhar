import 'package:serverpod/serverpod.dart';
import '../generated/protocol.dart';

class StoreSettingsEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  /// Get settings for the current user's active store context or specific store ID
  /// Note: In a real multi-tenant app, session usually carries scope/tenantId. 
  /// For this simplified version, we assume super admin or store admin passes the storeId they want to manage.
  Future<StoreSettings?> getSettings(Session session, int storeId) async {
    // TODO: Verify user permission for this storeId
     
    final settings = await StoreSettings.db.findFirstRow(
      session,
      where: (t) => t.storeId.equals(storeId),
    );
    
    return settings;
  }

  /// Update or Create settings for a store
  Future<void> updateSettings(Session session, StoreSettings settings) async {
    // TODO: Verify user permission
    
    // Check if exists using storeId from the passed object
    final existing = await StoreSettings.db.findFirstRow(
      session,
      where: (t) => t.storeId.equals(settings.storeId),
    );

    if (existing != null) {
      settings.id = existing.id; // Ensure we update the correct row
      settings.updatedAt = DateTime.now();
      await StoreSettings.db.updateRow(session, settings);
    } else {
      settings.updatedAt = DateTime.now();
      await StoreSettings.db.insertRow(session, settings);
    }
  }
}
