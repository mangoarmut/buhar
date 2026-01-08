class ProductAttribute {
  final String id;
  final String code; // Slug
  final String name;
  final bool isFilterable;
  final List<AttributeValue> values;

  ProductAttribute({
    required this.id,
    required this.code,
    required this.name,
    this.isFilterable = true,
    this.values = const [],
  });

  factory ProductAttribute.fromJson(Map<String, dynamic> json) {
    return ProductAttribute(
      id: json['id'],
      code: json['code'],
      name: json['name'],
      isFilterable: json['is_filterable'] ?? true,
      values: (json['attribute_values'] as List?)
              ?.map((e) => AttributeValue.fromJson(e))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'name': name,
      'is_filterable': isFilterable,
    };
  }
}

class AttributeValue {
  final String id;
  final String attributeId;
  final String value;
  final String? colorHex;
  String? get hex => colorHex; // Alias for backward compatibility
  final int sortOrder;

  AttributeValue({
    required this.id,
    required this.attributeId,
    required this.value,
    this.colorHex,
    this.sortOrder = 0,
  });

  factory AttributeValue.fromJson(Map<String, dynamic> json) {
    return AttributeValue(
      id: json['id'],
      attributeId: json['attribute_id'] ?? '',
      value: json['value'],
      colorHex: json['color_hex'],
      sortOrder: json['sort_order'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'attribute_id': attributeId,
      'value': value,
      'color_hex': colorHex,
      'sort_order': sortOrder,
    };
  }
}
