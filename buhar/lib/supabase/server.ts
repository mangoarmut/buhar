import { createServerClient } from "@supabase/ssr"
import { cookies } from "next/headers"

export async function createClient() {
    const cookieStore = await cookies()

    const supabaseUrl = process.env.NEXT_PUBLIC_SUPABASE_URL
    const supabaseKey = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY

    // Debug logging for Vercel
    if (!supabaseUrl || !supabaseKey) {
        console.error('❌ SERVER: Supabase Env Vars Missing!')
        console.log('SERVER URL:', supabaseUrl ? 'Defined' : 'Missing')
        console.log('SERVER KEY:', supabaseKey ? 'Defined' : 'Missing')
    }

    return createServerClient(
        supabaseUrl || 'https://placeholder.supabase.co',
        supabaseKey || 'placeholder',
        {
            cookies: {
                getAll() {
                    return cookieStore.getAll()
                },
                setAll(cookiesToSet) {
                    try {
                        cookiesToSet.forEach(({ name, value, options }) =>
                            cookieStore.set(name, value, options)
                        )
                    } catch {
                        // The "setAll" method was called from a Server Component.
                    }
                },
            },
        }
    )
}
