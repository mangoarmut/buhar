import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  static final SupabaseClient client = Supabase.instance.client;

  // AUTH
  static Future<AuthResponse> signIn(String email, String password) async {
    return await client.auth.signInWithPassword(email: email, password: password);
  }

  static Future<void> signOut() async {
    await client.auth.signOut();
  }

  static User? get currentUser => client.auth.currentUser;

  // PROFILES
  static Future<Map<String, dynamic>?> getProfile(String userId) async {
    final response = await client
        .from('profiles')
        .select()
        .eq('id', userId)
        .single();
    return response;
  }

  // PRODUCTS
  static Future<List<Map<String, dynamic>>> getProducts() async {
    final response = await client
        .from('products')
        .select()
        .order('created_at', ascending: false);
    return response;
  }

  // ORDERS
  static Future<List<Map<String, dynamic>>> getOrders() async {
    final response = await client
        .from('orders')
        .select('*, customers(*)')
        .order('created_at', ascending: false);
    return response;
  }
}
