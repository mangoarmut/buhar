"use server"

import { createClient } from "@/lib/supabase/server"
import { revalidatePath } from "next/cache"

export type ProfileData = {
    id: string
    first_name: string | null
    last_name: string | null
    email: string | null
    role: "super_admin" | "store_admin" | "editor" | "support" | "customer"
    assigned_store_id: string | null
    created_at: string
}

export type StoreData = {
    id: string
    name: string
}

export async function getProfiles() {
    const supabase = await createClient()

    // Verify Super Admin
    const { data: { user } } = await supabase.auth.getUser()
    if (!user) throw new Error("Unauthorized")

    const { data: currentUserProfile } = await supabase
        .from("profiles")
        .select("role")
        .eq("id", user.id)
        .single()

    if (currentUserProfile?.role !== "super_admin") {
        throw new Error("Permission denied")
    }

    // Fetch Profiles
    const { data: profiles, error } = await supabase
        .from("profiles")
        .select("*")
        .order("created_at", { ascending: false })

    if (error) throw new Error(error.message)

    return profiles as ProfileData[]
}

export async function getStores() {
    const supabase = await createClient()
    const { data: stores } = await supabase.from("stores").select("id, name")
    return stores as StoreData[]
}

export async function updateProfile(userId: string, updates: { role: string; assigned_store_id: string | null }) {
    const supabase = await createClient()

    // Verify Super Admin (Security Check)
    const { data: { user } } = await supabase.auth.getUser()
    if (!user) return { success: false, error: "Unauthorized" }

    const { data: currentUserProfile } = await supabase
        .from("profiles")
        .select("role")
        .eq("id", user.id)
        .single()

    if (currentUserProfile?.role !== "super_admin") {
        return { success: false, error: "Permission denied" }
    }

    const { error } = await supabase
        .from("profiles")
        .update(updates)
        .eq("id", userId)

    if (error) return { success: false, error: error.message }

    revalidatePath("/dashboard/users")
    return { success: true }
}

export async function createUser(data: any) {
    const supabase = await createClient()

    // Verify Super Admin
    const { data: { user } } = await supabase.auth.getUser()
    if (!user) return { success: false, error: "Unauthorized" }

    const { data: currentUserProfile } = await supabase
        .from("profiles")
        .select("role")
        .eq("id", user.id)
        .single()

    if (currentUserProfile?.role !== "super_admin") {
        return { success: false, error: "Permission denied" }
    }

    // We need SERVICE_ROLE client to create users without email verification
    const { createClient: createServiceClient } = require("@supabase/supabase-js")
    const supabaseAdmin = createServiceClient(
        process.env.NEXT_PUBLIC_SUPABASE_URL!,
        process.env.SUPABASE_SERVICE_ROLE_KEY!,
        {
            auth: {
                autoRefreshToken: false,
                persistSession: false
            }
        }
    )

    // 1. Create User in Auth
    const { data: newUser, error: createError } = await supabaseAdmin.auth.admin.createUser({
        email: data.email,
        password: data.password,
        email_confirm: true,
        user_metadata: {
            first_name: data.first_name,
            last_name: data.last_name
        }
    })

    if (createError) return { success: false, error: createError.message }
    if (!newUser.user) return { success: false, error: "User creation failed" }

    // 2. Create Profile (with Role)
    // Note: The trigger 'handle_new_user' might run automatically, 
    // but we need to ensure the ROLE is set correctly.
    // So we'll update it explicitly.

    const { error: profileError } = await supabaseAdmin
        .from("profiles")
        .upsert({
            id: newUser.user.id,
            email: data.email,
            first_name: data.first_name,
            last_name: data.last_name,
            role: data.role,
            assigned_store_id: data.assigned_store_id === "global" ? null : data.assigned_store_id
        })

    if (profileError) return { success: false, error: profileError.message }

    revalidatePath("/dashboard/users")
    return { success: true }
}
