"use server"

import { createClient } from "@/lib/supabase/server"
import { revalidatePath } from "next/cache"

export type StoreData = {
    id: string
    name: string
    slug: string
    domain: string | null
    created_at: string
}

export async function getStores() {
    const supabase = await createClient()

    // RLS will enforce visibility, but generally public/authenticated can read stores
    // For admin management, we want all stores
    const { data: stores, error } = await supabase
        .from("stores")
        .select("*")
        .order("created_at", { ascending: false })

    if (error) throw new Error(error.message)

    return stores as StoreData[]
}

export async function createStore(data: { name: string; slug: string; domain?: string }) {
    const supabase = await createClient()

    // Authorization check: Only Super Admin can create stores
    const { data: { user } } = await supabase.auth.getUser()
    if (!user) return { success: false, error: "Unauthorized" }

    const { data: profile } = await supabase.from("profiles").select("role").eq("id", user.id).single()
    if (profile?.role !== "super_admin") {
        return { success: false, error: "Only Super Admins can create stores" }
    }

    const { error } = await supabase.from("stores").insert({
        name: data.name,
        slug: data.slug,
        domain: data.domain || null
    })

    if (error) return { success: false, error: error.message }

    revalidatePath("/dashboard/stores")
    return { success: true }
}

export async function updateStore(id: string, data: { name: string; slug: string; domain?: string }) {
    const supabase = await createClient()

    // Authorization check
    const { data: { user } } = await supabase.auth.getUser()
    if (!user) return { success: false, error: "Unauthorized" }

    const { data: profile } = await supabase.from("profiles").select("role").eq("id", user.id).single()
    if (profile?.role !== "super_admin") {
        return { success: false, error: "Permission denied" }
    }

    const { error } = await supabase
        .from("stores")
        .update({
            name: data.name,
            slug: data.slug,
            domain: data.domain || null
        })
        .eq("id", id)

    if (error) return { success: false, error: error.message }

    revalidatePath("/dashboard/stores")
    return { success: true }
}

export async function deleteStore(id: string) {
    const supabase = await createClient()

    // Authorization: Super Admin Only
    const { data: { user } } = await supabase.auth.getUser()
    if (!user) return { success: false, error: "Unauthorized" }

    const { data: profile } = await supabase.from("profiles").select("role").eq("id", user.id).single()
    if (profile?.role !== "super_admin") {
        return { success: false, error: "Permission denied" }
    }

    const { error } = await supabase.from("stores").delete().eq("id", id)

    if (error) return { success: false, error: error.message }

    revalidatePath("/dashboard/stores")
    return { success: true }
}
