class Store {
  final int id;
  final String name;
  final String? domain;
  final String? logoUrl;
  final String? currency;
  final String? address;
  final String? phone;
  final String? email;
  final double commissionRate;
  final String commissionType; // 'percentage' or 'fixed'
  final String? themeConfig;
  final double minOrderAmount;
  final bool isSuspended;

  Store({
    required this.id,
    required this.name,
    this.domain,
    this.logoUrl,
    this.currency,
    this.address,
    this.phone,
    this.email,
    this.commissionRate = 0,
    this.commissionType = 'percentage',
    this.themeConfig,
    this.minOrderAmount = 0,
    this.isSuspended = false,
  });

  factory Store.fromJson(Map<String, dynamic> json) {
    return Store(
      id: json['id'] as int,
      name: json['name'] as String,
      domain: json['domain'] as String?,
      logoUrl: json['logo_url'] as String?,
      currency: json['currency'] as String?,
      address: json['address'] as String?,
      phone: json['phone'] as String?,
      email: json['email'] as String?,
      commissionRate: (json['commission_rate'] as num?)?.toDouble() ?? 0,
      commissionType: json['commission_type'] as String? ?? 'percentage',
      themeConfig: json['theme_config'] as String?, // Assuming stored as JSON string
      minOrderAmount: (json['min_order_amount'] as num?)?.toDouble() ?? 0,
      isSuspended: json['is_suspended'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'domain': domain,
      'logo_url': logoUrl,
      'currency': currency,
      'address': address,
      'phone': phone,
      'email': email,
      'commission_rate': commissionRate,
      'commission_type': commissionType,
      'theme_config': themeConfig,
      'min_order_amount': minOrderAmount,
      'is_suspended': isSuspended,
    };
  }
  Store copyWith({
    String? themeConfig,
    bool? isSuspended,
  }) {
    return Store(
      id: id,
      name: name,
      domain: domain,
      logoUrl: logoUrl,
      currency: currency,
      address: address,
      phone: phone,
      email: email,
      commissionRate: commissionRate,
      commissionType: commissionType,
      themeConfig: themeConfig ?? this.themeConfig,
      minOrderAmount: minOrderAmount,
      isSuspended: isSuspended ?? this.isSuspended,
    );
  }
}
