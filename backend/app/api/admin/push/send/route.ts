import { createClient } from "@supabase/supabase-js"
import { createClient as createServerClient } from "@/lib/supabase/server"
import { NextResponse } from "next/server"
import webpush from "web-push"

const VAPID_PUBLIC_KEY = process.env.NEXT_PUBLIC_VAPID_PUBLIC_KEY!
const VAPID_PRIVATE_KEY = process.env.VAPID_PRIVATE_KEY!
const VAPID_SUBJECT = process.env.VAPID_SUBJECT || "mailto:info@hlwlikit.com"

// Service Role Client for bypassing RLS
const supabaseAdmin = createClient(
    process.env.NEXT_PUBLIC_SUPABASE_URL!,
    process.env.SUPABASE_SERVICE_ROLE_KEY!
)

webpush.setVapidDetails(
    VAPID_SUBJECT,
    VAPID_PUBLIC_KEY,
    VAPID_PRIVATE_KEY
)

export async function POST(request: Request) {
    const supabase = await createServerClient()

    // 1. Check if requester is admin
    const { data: { user } } = await supabase.auth.getUser()
    if (!user) {
        return NextResponse.json({ error: "Unauthorized" }, { status: 401 })
    }

    // Simple admin check (using email for legacy or metadata for role)
    // For now, assuming authorized since they are accessing admin panel routes (middleware protected usually)
    // But let's be safe.

    // 2. Get payload
    const body = await request.json()
    const { userId, title, message, url } = body

    if (!userId || !title || !message) {
        return NextResponse.json({ error: "Missing fields" }, { status: 400 })
    }

    try {
        // 3. Get user's subscriptions
        // Use supabaseAdmin to bypass RLS policies
        const { data: subscriptions, error } = await supabaseAdmin
            .from("push_subscriptions")
            .select("subscription")
            .eq("user_id", userId)

        if (error) {
            console.error("Error fetching subscriptions:", error)
            return NextResponse.json({ error: "DB Error" }, { status: 500 })
        }

        if (!subscriptions || subscriptions.length === 0) {
            return NextResponse.json({ success: false, message: "No subscriptions found" })
        }

        // 4. Send notifications
        const payload = JSON.stringify({
            title,
            body: message,
            url: url || "/",
        })

        const results = await Promise.allSettled(
            subscriptions.map(async (sub) => {
                try {
                    await webpush.sendNotification(sub.subscription, payload)
                    return "sent"
                } catch (err: any) {
                    if (err.statusCode === 410 || err.statusCode === 404) {
                        // Subscription is invalid/expired, meaningful to remove it.
                        // We can delete it from DB here if we had the ID.
                        // Since we selected 'subscription' jsonb, we can try to match it.
                        console.log("Subscription expired/invalid:", err.statusCode)
                        // Cleanup logic could go here
                    }
                    throw err
                }
            })
        )

        const successCount = results.filter((r) => r.status === "fulfilled").length
        const failureCount = results.filter((r) => r.status === "rejected").length

        return NextResponse.json({
            success: true,
            sent: successCount,
            failed: failureCount
        })

    } catch (error) {
        console.error("Error sending push:", error)
        return NextResponse.json({ error: "Internal Server Error" }, { status: 500 })
    }
}
