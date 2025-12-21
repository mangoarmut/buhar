import 'profile.dart';

class Review {
  final String id;
  final String userId;
  final String productId;
  final String? productName; // Joined field
  final int rating;
  final String? comment;
  final String status; // pending, approved, rejected
  final DateTime? createdAt;
  final Profile? user; // Joined profile

  Review({
    required this.id,
    required this.userId,
    required this.productId,
    this.productName,
    required this.rating,
    this.comment,
    required this.status,
    this.createdAt,
    this.user,
  });

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      id: json['id'],
      userId: json['user_id'],
      productId: json['product_id'],
      productName: json['products']?['name'], // Assuming join
      rating: json['rating'],
      comment: json['comment'],
      status: json['status'] ?? 'pending',
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at']) : null,
      user: json['profiles'] != null ? Profile.fromJson(json['profiles']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'product_id': productId,
      'rating': rating,
      'comment': comment,
      'status': status,
    };
  }

  Review copyWith({
    String? status,
  }) {
    return Review(
      id: id,
      userId: userId,
      productId: productId,
      productName: productName,
      rating: rating,
      comment: comment,
      status: status ?? this.status,
      createdAt: createdAt,
      user: user,
    );
  }
}
