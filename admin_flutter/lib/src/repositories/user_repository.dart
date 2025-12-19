import 'package:supabase_flutter/supabase_flutter.dart';

class Profile {
  final String id;
  final String? email;
  final String? firstName;
  final String? lastName;
  final String? avatarUrl;
  final String role;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Profile({
    required this.id,
    this.email,
    this.firstName,
    this.lastName,
    this.avatarUrl,
    required this.role,
    this.createdAt,
    this.updatedAt,
  });

  factory Profile.fromJson(Map<String, dynamic> json) {
    return Profile(
      id: json['id'] as String,
      email: json['email'] as String?,
      firstName: json['first_name'] as String?,
      lastName: json['last_name'] as String?,
      avatarUrl: json['avatar_url'] as String?,
      role: json['role'] as String? ?? 'editor',
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at'] as String) 
          : null,
      updatedAt: json['updated_at'] != null 
          ? DateTime.parse(json['updated_at'] as String) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'first_name': firstName,
      'last_name': lastName,
      'avatar_url': avatarUrl,
      'role': role,
    };
  }

  String get fullName {
    if (firstName != null && lastName != null) {
      return '$firstName $lastName';
    }
    return firstName ?? lastName ?? email?.split('@').first ?? 'Kullanıcı';
  }

  String get initials {
    final parts = fullName.split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return fullName.substring(0, 1).toUpperCase();
  }

  String get roleLabel {
    switch (role) {
      case 'super_admin': return 'Süper Admin';
      case 'store_admin': return 'Mağaza Yöneticisi';
      case 'editor': return 'Editör';
      case 'support': return 'Destek';
      default: return role;
    }
  }

  bool get isSuperAdmin => role == 'super_admin';
  bool get isAdmin => role == 'super_admin' || role == 'store_admin';
}

class UserRepository {
  final _client = Supabase.instance.client;

  Future<List<Profile>> getProfiles({
    int page = 1,
    int limit = 20,
    String? search,
    String? role,
  }) async {
    var query = _client.from('profiles').select();
    
    if (search != null && search.isNotEmpty) {
      query = query.or('first_name.ilike.%$search%,last_name.ilike.%$search%,email.ilike.%$search%');
    }
    
    if (role != null) {
      query = query.eq('role', role);
    }
    
    final response = await query
        .order('created_at', ascending: false)
        .range((page - 1) * limit, page * limit - 1);
    
    return (response as List).map((json) => Profile.fromJson(json)).toList();
  }

  Future<Profile?> getProfile(String userId) async {
    final response = await _client
        .from('profiles')
        .select()
        .eq('id', userId)
        .maybeSingle();
    
    if (response == null) return null;
    return Profile.fromJson(response);
  }

  Future<void> updateRole(String userId, String newRole) async {
    await _client
        .from('profiles')
        .update({'role': newRole})
        .eq('id', userId);
  }

  Future<void> updateProfile(String userId, {
    String? firstName,
    String? lastName,
    String? avatarUrl,
  }) async {
    final updates = <String, dynamic>{};
    if (firstName != null) updates['first_name'] = firstName;
    if (lastName != null) updates['last_name'] = lastName;
    if (avatarUrl != null) updates['avatar_url'] = avatarUrl;
    
    if (updates.isNotEmpty) {
      await _client
          .from('profiles')
          .update(updates)
          .eq('id', userId);
    }
  }

  Future<int> getCount({String? role}) async {
    var query = _client.from('profiles').select('id');
    if (role != null) {
      query = query.eq('role', role);
    }
    final response = await query;
    return (response as List).length;
  }

  Future<Map<String, int>> getRoleCounts() async {
    final roles = ['super_admin', 'store_admin', 'editor', 'support'];
    final counts = <String, int>{};
    
    for (final role in roles) {
      counts[role] = await getCount(role: role);
    }
    
    return counts;
  }
}
