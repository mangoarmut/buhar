import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/review.dart';

class ReviewRepository {
  final SupabaseClient _client = Supabase.instance.client;

  Future<List<Review>> getReviews({String? status, int page = 1, int limit = 20, String? storeId}) async {
    // We strictly join with profiles to get user info.
    // We try to join products, but if it fails (schema cache issue), we fallback.
    var query = _client.from('reviews').select('*, profiles(*)');
    
    // Attempting to join products, but we might encounter schema cache issues.
    // Ideally: .select('*, profiles(*), products(name)')
    // For now, let's stick to core data to prevent crashes if relationships aren't synced.
    
    if (status != null) {
      query = query.eq('status', status);
    }
    if (storeId != null) {
      query = query.eq('store_id', storeId);
    }

    final offset = (page - 1) * limit;
    final response = await query
        .order('created_at', ascending: false)
        .range(offset, offset + limit - 1);
        
    return (response as List).map((e) => Review.fromJson(e)).toList();
  }

  Future<int> getCount({String? status, String? storeId}) async {
    PostgrestFilterBuilder query = _client.from('reviews').select('*');
    if (status != null) {
      query = query.eq('status', status);
    }
    if (storeId != null) {
      query = query.eq('store_id', storeId);
    }
    final response = await query.count(CountOption.exact);
    return response.count;
  }

  Future<void> updateStatus(String id, String newStatus) async {
    await _client.from('reviews').update({'status': newStatus}).eq('id', id);
  }

  Future<void> deleteReview(String id) async {
    await _client.from('reviews').delete().eq('id', id);
  }
  
  // Test helper
  Future<void> createTestReview() async {
     try {
       // Get a random product
       final product = await _client.from('products').select('id').limit(1).maybeSingle();
       if (product == null) return;
       
       await _client.from('reviews').insert({
         'user_id': _client.auth.currentUser!.id,
         'product_id': product['id'],
         'rating': 5,
         'comment': 'Harika bir ürün! Kesinlikle tavsiye ederim.',
         'status': 'pending'
       });
     } catch (e) {
       print('Test review creation failed: $e');
     }
  }
}
