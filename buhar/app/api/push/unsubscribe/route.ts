import { createClient } from "@/lib/supabase/server"
import { NextResponse } from "next/server"

export async function POST(req: Request) {
    try {
        const { endpoint } = await req.json()

        if (!endpoint) {
            return NextResponse.json({ error: "Invalid endpoint" }, { status: 400 })
        }

        const supabase = await createClient()
        const { data: { user } } = await supabase.auth.getUser()

        if (!user) {
            return NextResponse.json({ error: "Unauthorized" }, { status: 401 })
        }

        // Delete the subscription matching the endpoint for this user
        const { error } = await supabase
            .from("push_subscriptions")
            .delete()
            .eq("user_id", user.id)
            .eq("subscription->>endpoint", endpoint)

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
