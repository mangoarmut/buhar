import { createBrowserClient } from "@supabase/ssr"

let client: ReturnType<typeof createBrowserClient> | null = null

export function createClient() {
    if (typeof window === "undefined") {
        return createBrowserClient(
            process.env.NEXT_PUBLIC_SUPABASE_URL!,
            process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!
        )
    }

    if (!client) {
        const url = process.env.NEXT_PUBLIC_SUPABASE_URL
        const key = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY

        if (!url || !key) {
            console.error('❌ Supabase Env Vars Missing in Browser!')
            console.log('URL:', url)
            console.log('KEY:', key ? 'Exists' : 'Missing')
            // Return a broken client or null to avoid crash, but SDK might still throw if params are bad.
            // Be safe: Provide dummies if missing to allow UI to load at least.
            return createBrowserClient(
                url || 'https://placeholder.supabase.co',
                key || 'placeholder'
            )
        }

        client = createBrowserClient(url, key)
    }

    return client
}
