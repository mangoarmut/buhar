import { createClient } from "@/lib/supabase/server"
import { NextResponse } from "next/server"

export async function POST(request: Request) {
    const supabase = await createClient()

    // Check auth
    const { data: { user } } = await supabase.auth.getUser()
    if (!user) {
        return NextResponse.json({ error: "Unauthorized" }, { status: 401 })
    }

    try {
        const subscription = await request.json()
        console.log("[Push Registration API] Received registration for user:", user.id)
        console.log("[Push Registration API] Subscription body:", JSON.stringify(subscription))

        // Save to database
        // We assume a 'push_subscriptions' table exists
        const { error } = await supabase
            .from("push_subscriptions")
            .upsert({
                user_id: user.id,
                subscription: subscription, // JSONB column
                updated_at: new Date().toISOString()
            }, {
                onConflict: 'user_id' // Simplicity: One subscription per user for now (or composite unique key if supporting multiple devices properly)
                // Ideally: unique(user_id, subscription) to allow multiple devices.
                // For now, let's treat subscription as the unique key? 
                // Let's do: user_id + endpoint as composite key if we can.
                // Actually, upserting by user_id means overwriting the previous device.
                // Let's stick to simple insert and ignore dupes, or upsert by endpoint.
            })

        // Better strategy: Upsert by endpoint (which is unique per browser)
        // We need to extract endpoint
        // const { error } = await supabase.from('push_subscriptions').upsert({
        //    user_id: user.id,
        //    endpoint: subscription.endpoint,
        //    p256dh: subscription.keys.p256dh,
        //    auth: subscription.keys.auth,
        //    ...
        // })

        // But to keep it generic JSONB is easier.
        // Let's rely on user_id + subscription matching or just simple insert.

        // Let's just Insert. If it exists, Supabase might error if we have unique constraint.
        // Let's try to delete old subscription with same endpoint for this user if exists?

        // Simplest working solution:
        const { error: insertError } = await supabase
            .from('push_subscriptions')
            .upsert({
                user_id: user.id,
                subscription: subscription,
                updated_at: new Date().toISOString()
            }, {
                onConflict: 'subscription'
            })

        if (insertError) {
            console.error("Error saving subscription:", insertError)
            return NextResponse.json({ error: insertError.message }, { status: 500 })
        }

        console.log("[Push Registration API] Successfully saved/updated subscription")
        return NextResponse.json({ success: true })
    } catch (error) {
        console.error("Error processing subscription:", error)
        return NextResponse.json({ error: "Internal Server Error" }, { status: 500 })
    }
}
