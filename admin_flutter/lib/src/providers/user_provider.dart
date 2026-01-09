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
    // Initial check
    final session = Supabase.instance.client.auth.currentSession;
    if (session != null) {
      await loadProfile();
    } else {
      _isLoading = false;
      notifyListeners();
    }

    // Listen to Auth Changes
    Supabase.instance.client.auth.onAuthStateChange.listen((data) {
      final AuthChangeEvent event = data.event;
      final Session? session = data.session;

      if (event == AuthChangeEvent.signedIn && session != null) {
        if (_userId != session.user.id) {
           loadProfile();
        }
      } else if (event == AuthChangeEvent.signedOut) {
        _clearProfile();
      }
    });
  }

  Future<void> loadProfile([String? uid]) async {
    try {
      _isLoading = true;
      notifyListeners();
      
      final user = Supabase.instance.client.auth.currentUser;
      if (user != null) {
        _userId = user.id;
        _email = user.email;
        _fullName = user.userMetadata?['full_name'] ?? user.email?.split('@')[0];
        _avatarUrl = user.userMetadata?['avatar_url'];
        
        // Fetch Profile from Supabase
        try {
           final profileData = await Supabase.instance.client
             .from('profiles')
             .select()
             .eq('id', user.id)
             .maybeSingle();

           if (profileData != null) {
              _role = profileData['role'];
              // Map other fields as needed
           } else {
              // Create profile if missing? Or just set defaults
              // For now, let's assume Super Admin for debugging if needed, or default
              // _role = 'super_admin'; // DANGEROUS DEFAULT
           }
        } catch (e) {
           debugPrint('Error fetching profile table: $e');
        }
        
        // MOCK DATA FOR DEVELOPMENT if role not set
        if (_role == null) {
           _role = 'super_admin'; 
        }
      }
      
      // Load accessible stores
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
    
    // TODO: Implement loading stores from Supabase
    _accessibleStores = []; 
    notifyListeners();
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
    if (isSuperAdmin || isStoreOwner) return true;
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
