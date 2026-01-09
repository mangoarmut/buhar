class Profile {
  final String id;
  final String? firstName;
  final String? lastName;
  final String? email;
  final String? avatarUrl;
  final String role;
  final int? assignedStoreId;
  final DateTime? createdAt;
  final int? storeId; // Alias for assignedStoreId if legacy code uses it

  Profile({
    required this.id,
    this.firstName,
    this.lastName,
    this.email,
    this.avatarUrl,
    this.role = 'customer',
    this.assignedStoreId,
    this.createdAt,
    this.storeId,
  });

  factory Profile.fromJson(Map<String, dynamic> json) {
    return Profile(
      id: json['id'] as String,
      firstName: json['first_name'] as String?,
      lastName: json['last_name'] as String?,
      email: json['email'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      role: json['role'] as String? ?? 'customer',
      assignedStoreId: json['assigned_store_id'] as int?,
      storeId: json['assigned_store_id'] as int?,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'first_name': firstName,
      'last_name': lastName,
      'email': email,
      'avatar_url': avatarUrl,
      'role': role,
      'assigned_store_id': assignedStoreId,
    };
  }
}
