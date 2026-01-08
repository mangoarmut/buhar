class ShippingCompany {
  final String id;
  final String name;
  final String? trackingUrlPattern;
  final bool isActive;
  final DateTime? createdAt;

  ShippingCompany({
    required this.id,
    required this.name,
    this.trackingUrlPattern,
    this.isActive = true,
    this.createdAt,
  });

  factory ShippingCompany.fromJson(Map<String, dynamic> json) {
    return ShippingCompany(
      id: json['id'] as String,
      name: json['name'] as String,
      trackingUrlPattern: json['tracking_url_pattern'] as String?,
      isActive: json['is_active'] as bool? ?? true,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'tracking_url_pattern': trackingUrlPattern,
      'is_active': isActive,
    };
  }
  ShippingCompany copyWith({
    String? id,
    String? name,
    String? trackingUrlPattern,
    bool? isActive,
    DateTime? createdAt,
  }) {
    return ShippingCompany(
      id: id ?? this.id,
      name: name ?? this.name,
      trackingUrlPattern: trackingUrlPattern ?? this.trackingUrlPattern,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
