# Multi-tenant Email & Branding Implementation Plan

## Goal
Ensure that users receive authentication emails (Password Reset, Magic Link, etc.) from the correct domain (`buhar.co` vs `hlwlikit.com`) and see consistent branding during Google Login.

## 1. Google Login Branding (White Label)
This is a configuration task in Google Cloud Console, not code.
**Action:** User must configure "OAuth Consent Screen" in Google Cloud Console.
- **App Name:** "Hira Mağaza Altyapısı" (or neutral name).
- **Logo:** Neutral logo or none.
- **Domains:** Verify both `buhar.co` and `hlwlikit.com` are authorized domains.

## 2. Multi-tenant System Emails (Supabase Auth Hooks)
Supabase's default SMTP is global. To send emails from different domains based on the user, we must use the **Custom Auth Send Email Hook**.

### Architecture
1.  **Disable Default Emails:** Turn off default email sending in Supabase Auth settings (or just use the hook which overrides it).
2.  **Create Hook Function:** Create a new Edge Function `auth-send-email`.
3.  **Detect Domain:** Inspect the `redirect_to` or user metadata to determine the source store.
4.  **Send via Resend:** Use the Store's specific Resend API Key and From Email to send the actual email.

### Steps
#### [NEW] `supabase/functions/auth-send-email/index.ts`
- Event Type: `PASSWORD_RECOVERY`, `MAGIC_LINK`, `SIGNUP`, `INVITE`.
- Logic:
    1.  Get `user` and `redirect_to` URL.
    2.  Determine Store (e.g., if link contains `buhar.co` -> Buhar).
    3.  Fetch Store's `resend_api_key` from DB (or env var if static).
    4.  Send email using Resend API.
    5.  Return 200 OK (Supabase won't send its own email).

#### [MODIFY] `task.md`
- Add "Multi-tenant Email Hook" tasks.

## 3. Verification
- Request Password Reset from `buhar.co`.
- Verify email comes from `info@buhar.co` (or configured sender).
- Request Password Reset from `hlwlikit.com`.
- Verify email comes from `info@hlwlikit.com`.
