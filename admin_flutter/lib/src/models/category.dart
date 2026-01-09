class Category {
  final int? id;
  final String name;
  final String? image;
  final String? description;
  final int? parentId;

  Category({
    this.id,
    required this.name,
    this.image,
    this.description,
    this.parentId,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] as int?,
      name: json['name'] as String,
      image: json['image'] as String?,
      description: json['description'] as String?,
      parentId: json['parent_id'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'image': image,
      'description': description,
      'parent_id': parentId,
    };
  }
}
