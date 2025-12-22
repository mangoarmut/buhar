class Category {
  final String id;
  final String name;
  final String slug;
  final String? description;
  final String? parentId;
  final String? imageUrl;
  final bool isActive;
  final int sortOrder;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final List<String>? allowedRoles;
  final String? seoTitle;
  final String? seoDescription;

  Category({
    required this.id,
    required this.name,
    required this.slug,
    this.description,
    this.parentId,
    this.imageUrl,
    this.isActive = true,
    this.sortOrder = 0,
    this.createdAt,
    this.updatedAt,
    this.allowedRoles,
    this.seoTitle,
    this.seoDescription,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] as String,
      name: json['name'] as String,
      slug: json['slug'] as String,
      description: json['description'] as String?,
      parentId: json['parent_id'] as String?,
      imageUrl: json['image_url'] as String?,
      isActive: json['is_active'] as bool? ?? true,
      sortOrder: json['sort_order'] as int? ?? 0,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
      updatedAt: json['updated_at'] != null ? DateTime.parse(json['updated_at']) : null,
      allowedRoles: json['allowed_roles'] != null 
          ? List<String>.from(json['allowed_roles'])
          : null,
      seoTitle: json['seo_title'] as String?,
      seoDescription: json['seo_description'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'slug': slug,
      'description': description,
      'parent_id': parentId,
      'image_url': imageUrl,
      'is_active': isActive,
      'sort_order': sortOrder,
      'allowed_roles': allowedRoles,
      'seo_title': seoTitle,
      'seo_description': seoDescription,
    };
  }
}
