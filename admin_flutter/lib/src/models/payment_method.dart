class PaymentMethod {
  final String id;
  final String title;
  final String? description;
  final bool isActive;
  final double additionalFee;
  final Map<String, dynamic> details;

  PaymentMethod({
    required this.id,
    required this.title,
    this.description,
    required this.isActive,
    required this.additionalFee,
    required this.details,
  });

  factory PaymentMethod.fromJson(Map<String, dynamic> json) {
    return PaymentMethod(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String?,
      isActive: json['is_active'] as bool? ?? false,
      additionalFee: (json['additional_fee'] as num?)?.toDouble() ?? 0.0,
      details: json['details'] as Map<String, dynamic>? ?? {},
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'is_active': isActive,
      'additional_fee': additionalFee,
      'details': details,
    };
  }

  PaymentMethod copyWith({
    String? title,
    String? description,
    bool? isActive,
    double? additionalFee,
    Map<String, dynamic>? details,
  }) {
    return PaymentMethod(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      isActive: isActive ?? this.isActive,
      additionalFee: additionalFee ?? this.additionalFee,
      details: details ?? this.details,
    );
  }
}
