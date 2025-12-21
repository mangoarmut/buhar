import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/profile.dart';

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
