import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/payment_method.dart';

class PaymentRepository {
  final SupabaseClient _client = Supabase.instance.client;

  Future<List<PaymentMethod>> getPaymentMethods() async {
    final response = await _client
        .from('payment_methods')
        .select()
        .order('created_at', ascending: true);
    
    return (response as List).map((e) => PaymentMethod.fromJson(e)).toList();
  }

  Future<void> updatePaymentMethod(PaymentMethod method) async {
    await _client.from('payment_methods').update({
      'is_active': method.isActive,
      'additional_fee': method.additionalFee,
      'details': method.details,
      'description': method.description, // Allow description updates too if needed
    }).eq('id', method.id);
  }
}
