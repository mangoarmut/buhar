import { createClient } from '@/lib/supabase/client'
import { auth } from './firebase'
import { RecaptchaVerifier, signInWithPhoneNumber, ConfirmationResult } from 'firebase/auth'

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

export async function signInWithFacebook() {
    const supabase = createClient()

    const { data, error } = await supabase.auth.signInWithOAuth({
        provider: 'facebook',
        options: {
            redirectTo: `${window.location.origin}/auth/callback`,
        },
    })

    if (error) {
        console.error('Facebook sign in error:', error)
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

export async function signInWithPhone(phoneNumber: string, verifier: RecaptchaVerifier) {
    try {
        const confirmationResult = await signInWithPhoneNumber(auth, phoneNumber, verifier)
        return { success: true, data: confirmationResult }
    } catch (error: any) {
        console.error('Phone sign in error:', error)
        return { success: false, error: error.message }
    }
}

export async function verifyPhoneCode(confirmationResult: ConfirmationResult, code: string) {
    try {
        const result = await confirmationResult.confirm(code)
        const user = result.user
        const idToken = await user.getIdToken()

        // Call Supabase Edge Function to exchange Firebase Token for Supabase Session
        const supabase = createClient()
        const { data, error } = await supabase.functions.invoke('auth-firebase-login', {
            body: { idToken },
        })

        if (error) throw error

        if (data?.session) {
             const { error: sessionError } = await supabase.auth.setSession(data.session)
             if (sessionError) throw sessionError
             return { success: true, data: user }
        }

        throw new Error('No session returned from server')

    } catch (error: any) {
        console.error('Verify code error:', error)
        return { success: false, error: error.message }
    }
}
