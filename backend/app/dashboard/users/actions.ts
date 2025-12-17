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
