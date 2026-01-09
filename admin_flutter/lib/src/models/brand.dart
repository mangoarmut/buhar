class Brand {
  final int? id;
  final String name;
  final String? logo;
  final String? description;

  Brand({
    this.id,
    required this.name,
    this.logo,
    this.description,
  });

  factory Brand.fromJson(Map<String, dynamic> json) {
    return Brand(
      id: json['id'] as int?,
      name: json['name'] as String,
      logo: json['logo'] as String?,
      description: json['description'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'logo': logo,
      'description': description,
    };
  }
}
