
class ProductAttribute {
  final String id;
  final String name;
  final String slug;
  final String displayType; // 'dropdown', 'color', 'button'
  final List<AttributeValue> predefinedValues;
  final List<String>? categoryIds;
  final bool isActive;
  final int sortOrder;

  ProductAttribute({
    required this.id,
    required this.name,
    required this.slug,
    this.displayType = 'dropdown',
    this.predefinedValues = const [],
    this.categoryIds,
    this.isActive = true,
    this.sortOrder = 0,
  });

  factory ProductAttribute.fromJson(Map<String, dynamic> json) {
    return ProductAttribute(
      id: json['id'] as String,
      name: json['name'] as String,
      slug: json['slug'] as String,
      displayType: json['display_type'] as String? ?? 'dropdown',
      predefinedValues: (json['predefined_values'] as List?)
          ?.map((e) => AttributeValue.fromJson(e))
          .toList() ?? [],
      categoryIds: (json['category_ids'] as List?)?.map((e) => e.toString()).toList(),
      isActive: json['is_active'] as bool? ?? true,
      sortOrder: json['sort_order'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'slug': slug,
      'display_type': displayType,
      'predefined_values': predefinedValues.map((e) => e.toJson()).toList(),
      'category_ids': categoryIds,
      'is_active': isActive,
      'sort_order': sortOrder,
    };
  }
}

class AttributeValue {
  final String value; // "Red", "XL", "3mg"
  final String? hex; // Only for color type, e.g. "#FF0000"

  AttributeValue({required this.value, this.hex});

  factory AttributeValue.fromJson(Map<String, dynamic> json) {
    return AttributeValue(
      value: json['value'] as String,
      hex: json['hex'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'value': value,
      if (hex != null) 'hex': hex,
    };
  }
}
