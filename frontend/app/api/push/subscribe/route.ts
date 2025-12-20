import { createClient } from "@/lib/supabase/server"
import { NextResponse } from "next/server"

export async function POST(req: Request) {
    try {
        const subscription = await req.json()

        if (!subscription || !subscription.endpoint) {
            return NextResponse.json({ error: "Invalid subscription" }, { status: 400 })
        }

        const supabase = await createClient()

        // Get current user
        const { data: { user } } = await supabase.auth.getUser()

        if (!user) {
            return NextResponse.json({ error: "Unauthorized" }, { status: 401 })
        }

        // Insert or Update the subscription
        // Using upsert on 'subscription' unique constraint
        const { error } = await supabase
            .from("push_subscriptions")
            .upsert(
                {
                    user_id: user.id,
                    subscription: subscription,
                    updated_at: new Date().toISOString()
                },
                { onConflict: 'subscription' }
            )

        if (error) {
            console.error("Supabase error:", error)
            return NextResponse.json({ error: error.message }, { status: 500 })
        }

        return NextResponse.json({ success: true })
    } catch (err) {
        console.error("Server error:", err)
        return NextResponse.json({ error: "Internal Server Error" }, { status: 500 })
    }
}
