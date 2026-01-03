import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/store_access.dart';

class UserProvider extends ChangeNotifier {
  String? _userId;
  String? _role; // 'super_admin', 'store_owner', 'store_admin', 'editor'
  String? _assignedStoreId;
  String? _email;
  String? _fullName;

  String? _storeLogoUrl;
  String? _avatarUrl;

  bool _isLoading = true;
  
  // Multi-store support
  List<StoreAccess> _accessibleStores = [];
  String? _currentStoreId;
  String? _currentStoreName;
  Map<String, dynamic> _currentPermissions = {};

  // Getters
  String? get userId => _userId;
  String? get role => _role;
  String? get assignedStoreId => _assignedStoreId;
  String? get email => _email;
  String? get fullName => _fullName;
  String? get storeLogoUrl => _storeLogoUrl;
  String? get avatarUrl => _avatarUrl;
  bool get isLoading => _isLoading;

  bool get isSuperAdmin => _role == 'super_admin';
  bool get isStoreOwner => _role == 'store_owner';
  bool get isStoreAdmin => _role == 'store_admin';
  bool get isEditor => _role == 'editor';
  
  // Checks if user is HQ Staff (Has role but NO specific store assigned = Sees All)
  bool get isHQStaff => (_role == 'store_admin' || _role == 'editor') && _assignedStoreId == null;
  
  // Multi-store getters
  List<StoreAccess> get accessibleStores => _accessibleStores;
  String? get currentStoreId => _currentStoreId ?? _assignedStoreId;
  String? get currentStoreName => _currentStoreName;
  Map<String, dynamic> get currentPermissions => _currentPermissions;
  
  bool get hasMultipleStores => _accessibleStores.length > 1;

  UserProvider() {
    _init();
  }

  Future<void> _init() async {
    final session = Supabase.instance.client.auth.currentSession;
    if (session != null) {
      // Get avatar from Google OAuth metadata
      final user = session.user;
      _avatarUrl = user.userMetadata?['avatar_url'] as String?;
      _email = user.email; // Fallback email from auth
      await loadProfile(session.user.id);
    } else {
      _isLoading = false;
      notifyListeners();
    }

    // Listen to Auth Changes
    Supabase.instance.client.auth.onAuthStateChange.listen((data) {
      if (data.event == AuthChangeEvent.signedIn && data.session != null) {
        loadProfile(data.session!.user.id);
      } else if (data.event == AuthChangeEvent.signedOut) {
        _clearProfile();
      }
    });
  }

  Future<void> loadProfile(String uid) async {
    try {
      _isLoading = true;
      notifyListeners();

      final response = await Supabase.instance.client
          .from('profiles')
          .select('id, email, full_name, role, assigned_store_id, avatar_url')
          .eq('id', uid)
          .maybeSingle();

      if (response != null) {
        _userId = response['id'];
        _email = response['email']; // Often null in profiles if not synced, fallback to auth
        _fullName = response['full_name'];
        _role = response['role'] ?? 'editor'; // Default to editor if null
        _assignedStoreId = response['assigned_store_id'];
        
        // Avatar: Prefer uploaded, fallback to Google OAuth
        final uploadedAvatar = response['avatar_url'] as String?;
        if (uploadedAvatar != null && uploadedAvatar.isNotEmpty) {
          _avatarUrl = uploadedAvatar;
        }

        // Usage: Load Store Logo if assigned
        if (_assignedStoreId != null) {
          final storeRes = await Supabase.instance.client
              .from('stores')
              .select('logo_url')
              .eq('id', _assignedStoreId!)
              .maybeSingle();
          if (storeRes != null) {
            _storeLogoUrl = storeRes['logo_url'];
          }
        }
      }
      
      // Load accessible stores for multi-store users
      await _loadAccessibleStores();
    } catch (e, stack) {
      debugPrint('Error loading profile: $e');
      debugPrint(stack.toString());
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  Future<void> _loadAccessibleStores() async {
    if (_userId == null) return;
    
    try {
      debugPrint('🔍 Loading accessible stores for user: $_userId');
      final response = await Supabase.instance.client
          .rpc('get_user_stores', params: {'p_user_id': _userId});
      
      debugPrint('📦 get_user_stores response: $response');
      
      if (response is List) {
        _accessibleStores = response
            .map((e) => StoreAccess.fromJson(e as Map<String, dynamic>))
            .toList();
        
        debugPrint('✅ Loaded ${_accessibleStores.length} accessible stores');
        
        // Set default current store
        if (_accessibleStores.isNotEmpty) {
          if (_assignedStoreId != null) {
            // Use assigned store if available
            final assignedStore = _accessibleStores
                .where((s) => s.storeId == _assignedStoreId)
                .firstOrNull;
            if (assignedStore != null) {
              _currentStoreId = assignedStore.storeId;
              _currentStoreName = assignedStore.storeName;
              _currentPermissions = assignedStore.permissions;
              debugPrint('🎯 Set current store to assigned: $_currentStoreName');
            }
          }
          
          // Fallback to first accessible store
          if (_currentStoreId == null && _accessibleStores.isNotEmpty) {
            final firstStore = _accessibleStores.first;
            _currentStoreId = firstStore.storeId;
            _currentStoreName = firstStore.storeName;
            _currentPermissions = firstStore.permissions;
            debugPrint('🎯 Set current store to first: $_currentStoreName');
          }
        } else {
          debugPrint('⚠️ No accessible stores found');
        }
      }
    } catch (e) {
      debugPrint('❌ Error loading accessible stores: $e');
    }
  }
  
  void switchStore(String storeId) {
    final store = _accessibleStores.where((s) => s.storeId == storeId).firstOrNull;
    if (store != null) {
      _currentStoreId = store.storeId;
      _currentStoreName = store.storeName;
      _currentPermissions = store.permissions;
      notifyListeners();
    }
  }
  
  bool hasPermission(String permission) {
    // Super admin and store owner have all permissions
    if (isSuperAdmin || isStoreOwner) return true;
    
    // Check current store permissions
    return _currentPermissions[permission] == true;
  }

  void _clearProfile() {
    _userId = null;
    _role = null;
    _assignedStoreId = null;
    _email = null;
    _fullName = null;
    _isLoading = false;
    notifyListeners();
  }
}
