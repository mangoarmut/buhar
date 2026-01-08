class UserInvite {
  final String id;
  final String email;
  final String role;
  final String? assignedStoreId;
  final String status;
  final DateTime createdAt;

  UserInvite({
    required this.id,
    required this.email,
    required this.role,
    this.assignedStoreId,
    required this.status,
    required this.createdAt,
  });

  factory UserInvite.fromJson(Map<String, dynamic> json) {
    return UserInvite(
      id: json['id'] as String,
      email: json['email'] as String,
      role: json['role'] as String,
      assignedStoreId: json['assigned_store_id'] as String?,
      status: json['status'] as String,
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}
