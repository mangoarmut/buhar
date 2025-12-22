import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/cms.dart';

class CmsRepository {
  final _client = Supabase.instance.client;

  // --- PAGES ---

  Future<List<StorePage>> getPages() async {
    final response = await _client
        .from('store_pages')
        .select()
        .order('created_at', ascending: false);
    
    return (response as List).map((e) => StorePage.fromJson(e)).toList();
  }

  Future<StorePage?> getPage(String id) async {
    final response = await _client
        .from('store_pages')
        .select()
        .eq('id', id)
        .maybeSingle();
    
    return response != null ? StorePage.fromJson(response) : null;
  }

  Future<void> createPage(Map<String, dynamic> data) async {
    // Determine store_id from profile or assume trigger handles it?
    // RLS policy checks store_id, so we must send it or rely on a trigger/default.
    // Usually admin sends assigned_store_id.
    // Let's assume we need to inject store_id if not present, OR the user row has it.
    // Actually, RLS ensures we only insert for our store. But we must provide the column value.
    
    // Better: Fetch my store id first.
    final user = _client.auth.currentUser;
    if (user == null) throw Exception('Not logged in');

    // Get assigned store id from profiles to be safe, or just insert.
    // If I am store admin, I can only insert my store_id.
    // Let's fetch it to be robust.
    final profile = await _client.from('profiles').select('assigned_store_id').eq('id', user.id).single();
    final storeId = profile['assigned_store_id'];
    
    if (storeId == null) throw Exception('No store assigned');

    await _client.from('store_pages').insert({
      ...data,
      'store_id': storeId,
    });
  }

  Future<void> updatePage(String id, Map<String, dynamic> data) async {
    await _client.from('store_pages').update(data).eq('id', id);
  }

  Future<void> deletePage(String id) async {
    await _client.from('store_pages').delete().eq('id', id);
  }


  // --- BLOG POSTS ---

  Future<List<BlogPost>> getBlogPosts() async {
    final response = await _client
        .from('store_blog_posts')
        .select()
        .order('created_at', ascending: false);
    
    return (response as List).map((e) => BlogPost.fromJson(e)).toList();
  }

  Future<void> createBlogPost(Map<String, dynamic> data) async {
    final user = _client.auth.currentUser;
    if (user == null) throw Exception('Not logged in');
    final profile = await _client.from('profiles').select('assigned_store_id').eq('id', user.id).single();
    final storeId = profile['assigned_store_id'];
    if (storeId == null) throw Exception('No store assigned');

    await _client.from('store_blog_posts').insert({
      ...data,
      'store_id': storeId,
    });
  }

  Future<void> updateBlogPost(String id, Map<String, dynamic> data) async {
    await _client.from('store_blog_posts').update(data).eq('id', id);
  }

  Future<void> deleteBlogPost(String id) async {
    await _client.from('store_blog_posts').delete().eq('id', id);
  }
}
