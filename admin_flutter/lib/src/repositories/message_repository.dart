import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/message.dart';

class MessageRepository {
  final SupabaseClient _client = Supabase.instance.client;

  Future<List<Message>> getMessages({int limit = 50}) async {
    final response = await _client
        .from('contact_messages')
        .select()
        .order('created_at', ascending: false)
        .limit(limit);

    return (response as List).map((e) => Message.fromJson(e)).toList();
  }

  Future<void> deleteMessage(String id) async {
    await _client.from('contact_messages').delete().eq('id', id);
  }
  
  // Note: 'is_read' column might not exist in schema yet, 
  // based on migration_messages.sql we only see 'is_read_by_user'. 
  // We will assume for admin side there might be a need for local state or we just list them.
}
