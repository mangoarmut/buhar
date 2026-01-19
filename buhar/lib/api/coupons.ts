import { createClient } from '../supabase/client'
import { Coupon } from '../data'
import { transformCoupon } from '../transformers'

export async function validateCoupon(code: string, cartTotal: number, storeId?: string): Promise<{ valid: boolean; coupon?: Coupon; error?: string }> {
    const supabase = createClient()
    
    // 1. Fetch Coupon (Check Code & Active)
    let query = supabase
        .from('coupons')
        .select('*')
        .eq('code', code.toUpperCase())
        .eq('is_active', true)
        .maybeSingle()

    const { data: couponData, error } = await query

    if (error) {
        console.error('Coupon fetch error:', error)
        return { valid: false, error: 'Kupon sorgulanırken hata oluştu.' }
    }

    if (!couponData) {
        return { valid: false, error: 'Geçersiz kupon kodu.' }
    }

    // 2. Transformer (DB -> Frontend Type)
    // We need to map DB fields to Frontend 'Coupon' type
    // DB: discount_type, discount_value, min_purchase_amount, usage_limit, usage_count, end_date, store_id
    // Frontend (transformers.ts): WCCoupon -> Coupon. 
    // We'll create a simple mapper here since we are not using WCCoupon anymore.
    const coupon: Coupon = {
        id: couponData.id,
        code: couponData.code,
        type: couponData.discount_type === 'percentage' ? 'percentage' : 'fixed',
        value: Number(couponData.discount_value),
        minOrderAmount: Number(couponData.min_purchase_amount),
        maxUses: couponData.usage_limit,
        usedCount: couponData.usage_count,
        validFrom: couponData.start_date,
        validUntil: couponData.end_date,
        isActive: couponData.is_active
    }

    // 3. Validations

    // Store Check
    // If coupon is global (store_id is null): valid for everyone.
    // If coupon is store-specific (store_id is set): must match current storeId.
    if (couponData.store_id) {
        if (!storeId || couponData.store_id !== storeId) {
             return { valid: false, error: 'Bu kupon bu mağazada geçerli değil.' } 
        }
    }

    // Date Check
    const now = new Date()
    if (coupon.validFrom && new Date(coupon.validFrom) > now) {
         return { valid: false, error: 'Kupon henüz başlamadı.' }
    }
    if (coupon.validUntil && new Date(coupon.validUntil) < now) {
         return { valid: false, error: 'Kupon süresi dolmuş.' }
    }

    // Usage Limit Check
    if (coupon.maxUses && coupon.usedCount >= coupon.maxUses) {
         return { valid: false, error: 'Kupon kullanım limiti dolmuş.' }
    }

    // Min Order Amount
    if (cartTotal < coupon.minOrderAmount) {
         return { valid: false, error: `Bu kupon için minimum sepet tutarı ${coupon.minOrderAmount} TL olmalıdır.` }
    }

    return { valid: true, coupon }
}
