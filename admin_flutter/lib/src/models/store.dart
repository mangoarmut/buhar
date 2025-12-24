class Store {
  final String id;
  final String name;
  final String? domain;
  final String slug;
  final String? themeCode;
  
  // Extended Settings
  final String? logoUrl;
  final bool maintenanceMode;
  final double minOrderAmount;
  final int maxItemsPerOrder;
  final double commissionRate;
  final String commissionType; // 'percentage' or 'fixed'
  final bool isSuspended;

  // Legal Policies
  final String? policyPrivacy;
  final String? policyTerms;
  final String? policyCancellation;

  // JSONB Fields
  final Map<String, dynamic> socialMedia;
  final Map<String, dynamic> contactInfo;
  final Map<String, dynamic> seoSettings;
  final Map<String, dynamic> workingHours;
  final Map<String, dynamic> integrations;
  final Map<String, dynamic> themeConfig;
  final Map<String, dynamic> shippingSettings; // NEW
  final Map<String, dynamic> paymentSettings;  // NEW

  Store({
    required this.id,
    required this.name,
    this.domain,
    required this.slug,
    this.themeCode,
    this.logoUrl,
    this.maintenanceMode = false,
    this.minOrderAmount = 0.0,
    this.maxItemsPerOrder = 100,
    this.commissionRate = 0.0,
    this.commissionType = 'percentage',
    this.isSuspended = false,
    this.policyPrivacy,
    this.policyTerms,
    this.policyCancellation,
    this.socialMedia = const {},
    this.contactInfo = const {},
    this.seoSettings = const {},
    this.workingHours = const {},
    this.integrations = const {},
    this.themeConfig = const {},
    this.shippingSettings = const {},
    this.paymentSettings = const {},
  });


  factory Store.fromJson(Map<String, dynamic> json) {
    return Store(
      id: json['id'],
      name: json['name'],
      domain: json['domain'],
      slug: json['slug'],
      themeCode: json['theme_code'],
      logoUrl: json['logo_url'],
      maintenanceMode: json['maintenance_mode'] ?? false,
      minOrderAmount: (json['min_order_amount'] as num?)?.toDouble() ?? 0.0,
      maxItemsPerOrder: json['max_items_per_order'] ?? 100,
      commissionRate: (json['commission_rate'] as num?)?.toDouble() ?? 0.0,
      commissionType: json['commission_type'] ?? 'percentage',
      isSuspended: json['is_suspended'] ?? false,
      policyPrivacy: json['policy_privacy'],
      policyTerms: json['policy_terms'],
      policyCancellation: json['policy_cancellation'],
      socialMedia: json['social_media'] ?? {},
      contactInfo: json['contact_info'] ?? {},
      seoSettings: json['seo_settings'] ?? {},
      workingHours: json['working_hours'] ?? {},
      integrations: json['integrations'] != null ? Map<String, dynamic>.from(json['integrations']) : {},
      themeConfig: json['theme_config'] != null ? Map<String, dynamic>.from(json['theme_config']) : {},
      shippingSettings: json['shipping_settings'] != null ? Map<String, dynamic>.from(json['shipping_settings']) : {},
      paymentSettings: json['payment_settings'] != null ? Map<String, dynamic>.from(json['payment_settings']) : {},
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'domain': domain,
      'slug': slug,
      'theme_code': themeCode,
      'logo_url': logoUrl,
      'maintenance_mode': maintenanceMode,
      'min_order_amount': minOrderAmount,
      'max_items_per_order': maxItemsPerOrder,
      'commission_rate': commissionRate,
      'commission_type': commissionType,
      'is_suspended': isSuspended,
      'social_media': socialMedia,
      'contact_info': contactInfo,
      'seo_settings': seoSettings,
      'working_hours': workingHours,
      'integrations': integrations,
      'theme_config': themeConfig,
      'shipping_settings': shippingSettings,
      'payment_settings': paymentSettings,
    };
  }
}
