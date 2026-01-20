import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/foundation.dart';

class StoreService extends ChangeNotifier {
  static final StoreService _instance = StoreService._internal();
  factory StoreService() => _instance;
  StoreService._internal();

  final _supabase = Supabase.instance.client;
  
  Map<String, dynamic>? _currentStore;
  Map<String, dynamic>? get currentStore => _currentStore;
  
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? get storeId => _currentStore?['id'];
  String? get storeName => _currentStore?['name'];
  
  // Initialize by fetching the store associated with the logged-in user
  // For Super Admins, this might let them pick a store.
  // For Store Admins, it locks them to their assigned store.
  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return;

      // 1. Check User Role & Store Assignment
      final Map<String, dynamic> profile = await _supabase
          .from('profiles')
          .select('role, store_id')
          .eq('id', user.id)
          .single();

      final String role = profile['role'] ?? 'customer';
      final String? assignedStoreId = profile['store_id'];

      if (assignedStoreId != null) {
        // User is tied to a specific store (Store Admin)
        await loadStore(assignedStoreId);
      } else if (role == 'super_admin') {
        // Super Admin - Load the first available store or a dashboard selector
        // For now, load the default/first store
        final data = await _supabase.from('stores').select('id').limit(1).maybeSingle();
        if (data != null) {
          await loadStore(data['id']);
        }
      }
    } catch (e) {
      debugPrint('Error initializing StoreService: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadStore(String id) async {
    try {
      final data = await _supabase
          .from('stores')
          .select('*')
          .eq('id', id)
          .single();
      
      _currentStore = data;
      // Here we could also update the global AppTheme if we wanted real-time admin theme preview
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading store $id: $e');
      rethrow;
    }
  }

  // Update Theme Config
  Future<void> updateThemeConfig(Map<String, dynamic> newConfig) async {
    if (storeId == null) return;

    try {
      final updatedData = await _supabase
          .from('stores')
          .update({'theme_config': newConfig})
          .eq('id', storeId!)
          .select()
          .single();

      _currentStore = updatedData;
      notifyListeners();
    } catch (e) {
      debugPrint('Error updating theme config: $e');
      rethrow;
    }
  }
}
