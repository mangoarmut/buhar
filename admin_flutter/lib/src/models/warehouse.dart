class Warehouse {
  final int id; // Changed to int
  final String name;
  final String? address;
  final int storeId; // Changed to int
  final bool isActive;
  final bool isDefault;

  Warehouse({
    required this.id,
    required this.name,
    this.address,
    required this.storeId,
    required this.isActive,
    this.isDefault = false,
  });

  factory Warehouse.fromJson(Map<String, dynamic> json) {
    return Warehouse(
      id: json['id'] as int,
      name: json['name'] as String,
      address: json['address'] as String?,
      storeId: json['store_id'] as int,
      isActive: json['is_active'] as bool? ?? true,
      isDefault: json['is_default'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'address': address,
      'store_id': storeId,
      'is_active': isActive,
      'is_default': isDefault,
    };
  }
}
