class StoreSettings {
  final bool memberOnlyCart;
  final bool memberOnlyCheckout;

  StoreSettings({
    required this.memberOnlyCart,
    required this.memberOnlyCheckout,
  });

  factory StoreSettings.fromJson(Map<String, dynamic> json) {
    return StoreSettings(
      memberOnlyCart: json['member_only_cart'] ?? false,
      memberOnlyCheckout: json['member_only_checkout'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'member_only_cart': memberOnlyCart,
      'member_only_checkout': memberOnlyCheckout,
    };
  }

  StoreSettings copyWith({
    bool? memberOnlyCart,
    bool? memberOnlyCheckout,
  }) {
    return StoreSettings(
      memberOnlyCart: memberOnlyCart ?? this.memberOnlyCart,
      memberOnlyCheckout: memberOnlyCheckout ?? this.memberOnlyCheckout,
    );
  }
}
