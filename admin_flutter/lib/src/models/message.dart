class Message {
  final String id;
  final String name;
  final String email;
  final String subject;
  final String message;
  final bool? isReadByUser;
  final bool isRead; // Admin read status
  final String? adminReply;
  final DateTime createdAt;
  final String? userId;

  Message({
    required this.id,
    required this.name,
    required this.email,
    required this.subject,
    required this.message,
    this.isReadByUser,
    this.isRead = false,
    this.adminReply,
    required this.createdAt,
    this.userId,
  });

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: json['id'] as String,
      name: json['name'] as String,
      email: json['email'] as String,
      subject: json['subject'] as String,
      message: json['message'] as String,
      isReadByUser: json['is_read_by_user'] as bool?,
      isRead: json['is_read'] ?? false,
      adminReply: json['admin_reply'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      userId: json['user_id'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'subject': subject,
      'message': message,
      'is_read_by_user': isReadByUser,
      'is_read': isRead,
      'admin_reply': adminReply,
      'created_at': createdAt.toIso8601String(),
      'user_id': userId,
    };
  }
}
