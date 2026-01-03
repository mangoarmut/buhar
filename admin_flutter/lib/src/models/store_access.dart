class StoreAccess {
  final String storeId;
  final String storeName;
  final String storeDomain;
  final Map<String, dynamic> permissions;
  final bool isOwner;

  StoreAccess({
    required this.storeId,
    required this.storeName,
    required this.storeDomain,
    required this.permissions,
    required this.isOwner,
  });

  factory StoreAccess.fromJson(Map<String, dynamic> json) {
    return StoreAccess(
      storeId: json['store_id'] as String,
      storeName: json['store_name'] as String,
      storeDomain: json['store_domain'] as String? ?? '',
      permissions: json['permissions'] as Map<String, dynamic>? ?? {},
      isOwner: json['is_owner'] as bool? ?? false,
    );
  }

  bool hasPermission(String permission) {
    return permissions[permission] == true;
  }
}
