
class Promotion {
  final String id;
  final String name;
  final String? description;
  final String type; // 'buy_x_get_y', 'app_download_bonus', etc.
  final Map<String, dynamic> config;
  final DateTime? startDate;
  final DateTime? endDate;
  final bool isActive;
  final DateTime createdAt;
  final String? storeId;

  Promotion({
    required this.id,
    required this.name,
    this.description,
    required this.type,
    required this.config,
    this.startDate,
    this.endDate,
    required this.isActive,
    required this.createdAt,
    this.storeId,
  });

  factory Promotion.fromJson(Map<String, dynamic> json) {
    return Promotion(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      type: json['type'],
      config: json['config'] ?? {},
      startDate: json['start_date'] != null ? DateTime.parse(json['start_date']) : null,
      endDate: json['end_date'] != null ? DateTime.parse(json['end_date']) : null,
      isActive: json['is_active'] ?? true,
      createdAt: DateTime.parse(json['created_at']),
      storeId: json['store_id'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'type': type,
      'config': config,
      'start_date': startDate?.toIso8601String(),
      'end_date': endDate?.toIso8601String(),
      'is_active': isActive,
      'store_id': storeId,
    };
  }

  // Helpers for display
  String get typeLabel {
    switch (type) {
      case 'buy_x_get_y': return 'X Al Y Öde';
      case 'app_download_bonus': return 'Uygulama İndirme Primi';
      case 'spending_goal': return 'Harcama Hedefi';
      default: return 'Özel Kampanya';
    }
  }
}
