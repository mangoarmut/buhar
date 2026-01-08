import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:buhar_server_client/buhar_server_client.dart';
import '../models/user_invite.dart';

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

  Future<void> updateRole(String userId, String newRole, {String? storeId}) async {
    final updates = {
      'role': newRole,
      'assigned_store_id': storeId, // Can be null (to clear assignment)
    };
    
    await _client
        .from('profiles')
        .update(updates)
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

  Future<List<Map<String, dynamic>>> getDailyRegistrations({int days = 7}) async {
    final startDate = DateTime.now().subtract(Duration(days: days));
    
    final response = await _client
        .from('profiles')
        .select('created_at')
        .gte('created_at', startDate.toIso8601String())
        .order('created_at');

    final Map<String, int> dailyCounts = {};
    
    // Initialize with 0
    for (int i = 0; i < days; i++) {
      final date = DateTime.now().subtract(Duration(days: i));
      final dateKey = "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
      dailyCounts[dateKey] = 0;
    }

    for (final row in response as List) {
      final createdAt = DateTime.parse(row['created_at']);
      final dateKey = "${createdAt.year}-${createdAt.month.toString().padLeft(2, '0')}-${createdAt.day.toString().padLeft(2, '0')}";
      if (dailyCounts.containsKey(dateKey)) {
        dailyCounts[dateKey] = (dailyCounts[dateKey] ?? 0) + 1;
      }
    }

    return dailyCounts.entries.map((e) => {
      'date': e.key,
      'count': e.value,
    }).toList()
      ..sort((a, b) => (a['date'] as String).compareTo(b['date'] as String));
  }

  // Invite System
  Future<List<UserInvite>> getInvites() async {
    final response = await _client
        .from('user_invites')
        .select()
        .eq('status', 'pending')
        .order('created_at', ascending: false);
    
    return (response as List).map((e) => UserInvite.fromJson(e)).toList();
  }

  Future<void> createInvite(String email, String role, {String? storeId}) async {
    await _client.from('user_invites').insert({
      'email': email,
      'role': role,
      'assigned_store_id': storeId,
      'status': 'pending',
      'created_by': _client.auth.currentUser?.id,
    });
  }

  Future<void> deleteInvite(String id) async {
    await _client.from('user_invites').delete().eq('id', id);
  }
}
