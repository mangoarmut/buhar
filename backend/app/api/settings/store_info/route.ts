import { createClient } from "@/lib/supabase/server"
import { NextResponse } from "next/server"

// GET - Store info ayarını getir
export async function GET() {
    const supabase = await createClient()

    const { data, error } = await supabase
        .from("settings")
        .select("value")
        .eq("key", "store_info")
        .single()

    if (error) {
        // Return default values if not found
        return NextResponse.json({
            name: "HLWLikit",
            email: "",
            phone: "",
            address: "",
            city: "",
            working_hours: ""
        })
    }

    return NextResponse.json(data.value || {
        name: "HLWLikit",
        email: "",
        phone: "",
        address: "",
        city: "",
        working_hours: ""
    })
}
