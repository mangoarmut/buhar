class Warehouse {
  final String id;
  final String name;
  final String? type; // 'central', 'store', 'van'
  final String? address;
  final bool isActive;
  final DateTime? createdAt;
  
  Warehouse({
    required this.id,
    required this.name,
    this.type,
    this.address,
    this.isActive = true,
    this.createdAt,
  });

  factory Warehouse.fromJson(Map<String, dynamic> json) {
    return Warehouse(
      id: json['id'] as String,
      name: json['name'] as String,
      type: json['type'] as String?,
      address: json['address'] as String?,
      isActive: json['is_active'] as bool? ?? true,
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at']) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'address': address,
      'is_active': isActive,
    };
  }
}
