import 'package:flutter/material.dart';
import '../models/store_access.dart';
import '../serverpod_client.dart';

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
    if (AppServerpod.sessionManager.isSignedIn) {
      await loadProfile();
    } else {
      _isLoading = false;
      notifyListeners();
    }

    // Listen to Auth Changes via SessionManager
    AppServerpod.sessionManager.addListener(() {
      if (AppServerpod.sessionManager.isSignedIn) {
        if (_userId != AppServerpod.sessionManager.signedInUser?.id.toString()) {
           loadProfile();
        }
      } else {
        _clearProfile();
      }
    });
  }

  Future<void> loadProfile([String? uid]) async {
    try {
      _isLoading = true;
      notifyListeners();
      
      final user = AppServerpod.sessionManager.signedInUser;
      if (user != null) {
        _userId = user.id.toString();
        _email = user.email;
        _fullName = user.userName; // UserInfo uses userName for full name usually
        _avatarUrl = user.imageUrl;
        
        // TODO: Fetch Profile from Serverpod Endpoint
        // final profile = await client.profile.getMe();
        
        // MOCK DATA FOR DEVELOPMENT
        _role = 'super_admin'; 
        // _assignedStoreId = null; 
        
        // TODO: Load Store Logo if assigned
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
    
    // TODO: Implement StoreEndpoint.getAccessibleStores()
    // Mocking for now
    _accessibleStores = []; 
    // Example:
    // _accessibleStores.add(StoreAccess(storeId: '1', storeName: 'Main Store', permissions: {}));
    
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
