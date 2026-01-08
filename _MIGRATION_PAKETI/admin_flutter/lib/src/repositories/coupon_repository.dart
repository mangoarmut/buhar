import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/coupon.dart';

class CouponRepository {
  final SupabaseClient _client = Supabase.instance.client;

  Future<List<Coupon>> getCoupons() async {
    final response = await _client.from('coupons').select().order('created_at', ascending: false);
    return (response as List).map((e) => Coupon.fromJson(e)).toList();
  }

  Future<void> createCoupon(Coupon coupon) async {
    final data = coupon.toJson();
    // Remove ID and CreatedAt/UpdatedAt to let DB handle defaults
    // Note: ID in model is final, so we can't easily null it if it was required.
    // Ideally we'd modify toJson or use a separate DTO. 
    // Supabase allows sending NULL or omitting column.
    // Since our model has non-nullable ID String for usage, it's tricky.
    // Best way: Don't send 'id' field at all.
    // Note: toJson sends 'code', 'discount' etc. It DOES NOT send 'id' currently based on previous file!
    // Let's verify... NO, previous file implementation of toJson() ONLY included specific fields, excluding ID!
    // So current implementation is actually CORRECT by accident/design.
    // Just ensuring we don't change that behavior.
    await _client.from('coupons').insert(data);
  }

  Future<void> updateCoupon(Coupon coupon) async {
    await _client.from('coupons').update(coupon.toJson()).eq('id', coupon.id);
  }

  Future<void> deleteCoupon(String id) async {
    await _client.from('coupons').delete().eq('id', id);
  }

  Future<bool> checkCodeExists(String code) async {
    final response = await _client.from('coupons').select('id').eq('code', code).maybeSingle();
    return response != null;
  }
}
