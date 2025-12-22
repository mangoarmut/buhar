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
  
  // JSONB Fields
  final Map<String, dynamic> socialMedia;
  final Map<String, dynamic> contactInfo;
  final Map<String, dynamic> seoSettings;
  final Map<String, dynamic> workingHours;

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
    this.socialMedia = const {},
    this.contactInfo = const {},
    this.seoSettings = const {},
    this.workingHours = const {},
    this.integrations = const {}, // Added integrations to constructor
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
      socialMedia: json['social_media'] ?? {},
      contactInfo: json['contact_info'] ?? {},
      seoSettings: json['seo_settings'] ?? {},
      workingHours: json['working_hours'] ?? {},
      integrations: json['integrations'] ?? {}, // Added integrations to fromJson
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
      'social_media': socialMedia,
      'contact_info': contactInfo,
      'seo_settings': seoSettings,
      'working_hours': workingHours,
      'integrations': integrations, // Added integrations to toJson
    };
  }
}
