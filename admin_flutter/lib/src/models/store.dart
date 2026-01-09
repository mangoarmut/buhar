class Store {
  final int id;
  final String name;
  final String? domain;
  final String? logoUrl;
  final String? currency;
  final String? address;
  final String? phone;
  final String? email;

  Store({
    required this.id,
    required this.name,
    this.domain,
    this.logoUrl,
    this.currency,
    this.address,
    this.phone,
    this.email,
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
    };
  }
}
