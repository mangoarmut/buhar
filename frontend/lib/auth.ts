import { createClient } from '@/lib/supabase/client'

export async function signInWithGoogle() {
    const supabase = createClient()

    const { data, error } = await supabase.auth.signInWithOAuth({
        provider: 'google',
        options: {
            redirectTo: `${window.location.origin}/auth/callback`,
        },
    })

    if (error) {
        console.error('Google sign in error:', error)
        return { success: false, error: error.message }
    }

    return { success: true, data }
}

export async function signInWithEmail(email: string, password: string) {
    const supabase = createClient()

    const { data, error } = await supabase.auth.signInWithPassword({
        email,
        password,
    })

    if (error) {
        console.error('Email sign in error:', error)
        return { success: false, error: error.message }
    }

    return { success: true, data }
}

export async function signUpWithEmail(email: string, password: string, fullName?: string) {
    const supabase = createClient()

    const { data, error } = await supabase.auth.signUp({
        email,
        password,
        options: {
            data: {
                full_name: fullName,
            },
        },
    })

    if (error) {
        console.error('Sign up error:', error)
        return { success: false, error: error.message }
    }

    return { success: true, data }
}

export async function signOut() {
    const supabase = createClient()

    const { error } = await supabase.auth.signOut()

    if (error) {
        console.error('Sign out error:', error)
        return { success: false, error: error.message }
    }

    return { success: true }
}

export async function resetPassword(email: string) {
    const supabase = createClient()

    const { error } = await supabase.auth.resetPasswordForEmail(email, {
        redirectTo: `${window.location.origin}/auth/reset-password`,
    })

    if (error) {
        console.error('Password reset error:', error)
        return { success: false, error: error.message }
    }

    return { success: true }
}

export async function getCurrentUser() {
    const supabase = createClient()

    const { data: { user }, error } = await supabase.auth.getUser()

    if (error) {
        console.error('Get user error:', error)
        return null
    }

    return user
}

export async function getSession() {
    const supabase = createClient()

    const { data: { session }, error } = await supabase.auth.getSession()

    if (error) {
        console.error('Get session error:', error)
        return null
    }

    return session
}
