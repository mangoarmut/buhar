class StorePage {
  final String id;
  final String storeId;
  final String slug;
  final String title;
  final String? contentHtml;
  final bool isPublished;
  final DateTime createdAt;
  final DateTime updatedAt;

  StorePage({
    required this.id,
    required this.storeId,
    required this.slug,
    required this.title,
    this.contentHtml,
    this.isPublished = false,
    required this.createdAt,
    required this.updatedAt,
  });

  factory StorePage.fromJson(Map<String, dynamic> json) {
    return StorePage(
      id: json['id'],
      storeId: json['store_id'],
      slug: json['slug'],
      title: json['title'],
      contentHtml: json['content_html'],
      isPublished: json['is_published'] ?? false,
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'store_id': storeId,
      'slug': slug,
      'title': title,
      'content_html': contentHtml,
      'is_published': isPublished,
    };
  }
}

class BlogPost {
  final String id;
  final String storeId;
  final String slug;
  final String title;
  final String? excerpt;
  final String? contentHtml;
  final String? coverImage;
  final bool isPublished;
  final DateTime? publishedAt;
  final DateTime createdAt;

  BlogPost({
    required this.id,
    required this.storeId,
    required this.slug,
    required this.title,
    this.excerpt,
    this.contentHtml,
    this.coverImage,
    this.isPublished = false,
    this.publishedAt,
    required this.createdAt,
  });

  factory BlogPost.fromJson(Map<String, dynamic> json) {
    return BlogPost(
      id: json['id'],
      storeId: json['store_id'],
      slug: json['slug'],
      title: json['title'],
      excerpt: json['excerpt'],
      contentHtml: json['content_html'],
      coverImage: json['cover_image'],
      isPublished: json['is_published'] ?? false,
      publishedAt: json['published_at'] != null ? DateTime.parse(json['published_at']) : null,
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'store_id': storeId,
      'slug': slug,
      'title': title,
      'excerpt': excerpt,
      'content_html': contentHtml,
      'cover_image': coverImage,
      'is_published': isPublished,
      'published_at': publishedAt?.toIso8601String(),
    };
  }
}
