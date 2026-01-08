class Customer {
  final String id;
  final String email;
  final String? firstName;
  final String? lastName;
  final String? phone;
  final String? company;
  final Map<String, dynamic>? billingAddress;
  final Map<String, dynamic>? shippingAddress;
  final String? notes;
  final String? avatarUrl;
  final int totalOrders;
  final double totalSpent;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Customer({
    required this.id,
    required this.email,
    this.firstName,
    this.lastName,
    this.phone,
    this.company,
    this.billingAddress,
    this.shippingAddress,
    this.notes,
    this.avatarUrl,
    this.totalOrders = 0,
    this.totalSpent = 0,
    this.isActive = true,
    this.createdAt,
    this.updatedAt,
  });

  factory Customer.fromJson(Map<String, dynamic> json) {
    return Customer(
      id: json['id'] as String,
      email: json['email'] as String,
      firstName: json['first_name'] as String?,
      lastName: json['last_name'] as String?,
      phone: json['phone'] as String?,
      company: json['company'] as String?,
      billingAddress: json['billing_address'] as Map<String, dynamic>?,
      shippingAddress: json['shipping_address'] as Map<String, dynamic>?,
      notes: json['notes'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      totalOrders: (json['total_orders'] as num?)?.toInt() ?? 0,
      totalSpent: (json['total_spent'] as num?)?.toDouble() ?? 0,
      isActive: json['is_active'] as bool? ?? true,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'first_name': firstName,
      'last_name': lastName,
      'phone': phone,
      'company': company,
      'billing_address': billingAddress,
      'shipping_address': shippingAddress,
      'notes': notes,
      'avatar_url': avatarUrl,
      'total_orders': totalOrders,
      'total_spent': totalSpent,
      'is_active': isActive,
    };
  }

  // Helper getters
  String get fullName {
    final parts = [firstName, lastName].where((s) => s != null && s.isNotEmpty);
    return parts.isEmpty ? email.split('@').first : parts.join(' ');
  }

  String get initials {
    if (firstName != null && firstName!.isNotEmpty) {
      if (lastName != null && lastName!.isNotEmpty) {
        return '${firstName![0]}${lastName![0]}'.toUpperCase();
      }
      return firstName![0].toUpperCase();
    }
    return email[0].toUpperCase();
  }
}
