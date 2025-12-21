class Profile {
  final String id;
  final String? email;
  final String? firstName;
  final String? lastName;
  final String? avatarUrl;
  final String role;
  final String? assignedStoreId;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Profile({
    required this.id,
    this.email,
    this.firstName,
    this.lastName,
    this.avatarUrl,
    required this.role,
    this.assignedStoreId,
    this.createdAt,
    this.updatedAt,
  });

  factory Profile.fromJson(Map<String, dynamic> json) {
    return Profile(
      id: json['id'] as String,
      email: json['email'] as String?,
      firstName: json['first_name'] as String?,
      lastName: json['last_name'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      role: json['role'] as String? ?? 'editor',
      assignedStoreId: json['assigned_store_id'] as String?,
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at'] as String) 
          : null,
      updatedAt: json['updated_at'] != null 
          ? DateTime.parse(json['updated_at'] as String) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'first_name': firstName,
      'last_name': lastName,
      'avatar_url': avatarUrl,
      'role': role,
      'assigned_store_id': assignedStoreId,
    };
  }

  String get fullName {
    if (firstName != null && lastName != null) {
      return '$firstName $lastName';
    }
    return firstName ?? lastName ?? email?.split('@').first ?? 'Kullanıcı';
  }

  String get initials {
    final parts = fullName.split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return fullName.substring(0, 1).toUpperCase();
  }

  String get roleLabel {
    switch (role) {
      case 'super_admin': return 'Süper Admin';
      case 'store_admin': return 'Mağaza Yöneticisi';
      case 'editor': return 'Editör';
      case 'support': return 'Destek';
      default: return role;
    }
  }

  bool get isSuperAdmin => role == 'super_admin';
  bool get isAdmin => role == 'super_admin' || role == 'store_admin';
}
