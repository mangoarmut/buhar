"use server"

import { createClient } from "@/lib/supabase/server"
import { headers } from "next/headers"

interface LoginResult {
    success: boolean
    error?: string
    locked?: boolean
    until?: string
}

export async function safeLogin(formData: FormData): Promise<LoginResult> {
    const email = formData.get("email") as string
    const password = formData.get("password") as string

    if (!email || !password) {
        return { success: false, error: "E-posta ve şifre zorunludur" }
    }

    const supabase = await createClient()
    const headersList = await headers()
    const ip = headersList.get("x-forwarded-for") || "unknown"

    // 1. Check for Lockout via RPC
    try {
        const { data: lockoutData, error: lockoutError } = await supabase.rpc("check_login_lockout", {
            p_ip: ip,
            p_email: email
        })

        if (!lockoutError && lockoutData && lockoutData.locked) {
            return {
                success: false,
                error: lockoutData.message || "Hesabınız geçici olarak kilitlendi.",
                locked: true,
                until: lockoutData.until
            }
        }
    } catch (err) {
        console.error("Lockout check failed (Function might be missing):", err)
        // Fail open or closed? Proceeding for now to avoid blocking if SQL was not run yet.
    }

    // 2. Attempt Login
    const { error: authError } = await supabase.auth.signInWithPassword({
        email,
        password,
    })

    // 3. Record Attempt
    try {
        const { data: recordData } = await supabase.rpc("record_login_attempt", {
            p_ip: ip,
            p_email: email,
            p_success: !authError
        })

        // If just locked after this failure
        if (authError && recordData && recordData.locked_until) {
            return {
                success: false,
                error: "Çok fazla başarısız deneme. Hesabınız kilitlendi.",
                locked: true,
                until: recordData.locked_until
            }
        }
    } catch (err) {
        console.error("Record attempt failed:", err)
    }

    if (authError) {
        return {
            success: false,
            error: authError.message === "Invalid login credentials" ? "E-posta veya şifre hatalı" : authError.message
        }
    }

    return { success: true }
}
