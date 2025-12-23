import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/message.dart';

class MessageRepository {
  final SupabaseClient _client = Supabase.instance.client;

  Future<List<Message>> getMessages({int limit = 50, String? storeId}) async {
    var query = _client.from('contact_messages').select();

    if (storeId != null) {
      query = query.eq('store_id', storeId);
    }

    final response = await query.order('created_at', ascending: false).limit(limit);
    return (response as List).map((e) => Message.fromJson(e)).toList();
  }

  Future<void> deleteMessage(String id) async {
    await _client.from('contact_messages').delete().eq('id', id);
  }
  
  Future<int> getUnreadCount({String? storeId}) async {
    var query = _client.from('contact_messages').select('id').eq('is_read', false);
    
    if (storeId != null) {
      query = query.eq('store_id', storeId);
    }
    
    final response = await query;
    return (response as List).length;
  }

  Future<void> markAsRead(String id) async {
    await _client.from('contact_messages').update({'is_read': true}).eq('id', id);
  }

  Future<void> replyToMessage(String id, String reply) async {
    await _client
        .from('contact_messages')
        .update({
          'admin_reply': reply,
          'is_read': true, 
        })
        .eq('id', id);
  }
}
