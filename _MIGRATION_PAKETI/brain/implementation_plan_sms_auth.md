# Firebase SMS Authentication Implementation Plan

## Goal
Implement "Google SMS Auth" (Firebase Phone Authentication) to allow users to sign in via SMS. This solves the "Resend" email limitation issue by providing a free tier (10k/month) alternative for guest/unregistered users.

## Architecture
1.  **Frontend (Next.js):**
    *   User enters phone number.
    *   Use `firebase/auth` to send SMS (reCAPTCHA verifier).
    *   User enters code.
    *   Firebase returns an `idToken`.
2.  **Bridge (Supabase Edge Function):**
    *   Frontend sends `idToken` to `auth-firebase-login` Edge Function.
    *   Edge Function verifies the `idToken` (authenticity check).
    *   Edge Function finds or creates a user in Supabase (`auth.users`) based on the phone number.
    *   Edge Function Mints a valid Supabase JWT (Access Token) using `SUPABASE_JWT_SECRET`.
    *   Returns the Session to the frontend.
3.  **Completion:**
    *   Frontend verifies the session via `supabase.auth.setSession()`.
    *   User is logged in.

## Steps

### 1. Frontend Configuration
- [ ] Modify `frontend/lib/firebase.ts`:
    -   Initialize and export `auth`.
- [ ] Modify `frontend/lib/auth.ts`:
    -   Add `signInWithPhone` (starts flow).
    -   Add `verifyPhoneCode` (completes flow and calls Edge Function).

### 2. Backend (Edge Function)
- [ ] Create `supabase/functions/auth-firebase-login/index.ts`.
- [ ] Implement JWT Verification (Verify Firebase ID Token).
    -   *Note: Using a lightweight verification strategy (checking signature against Google's public certs) to avoid heavy `firebase-admin` dependency in Deno, or using a simple REST call.*
- [ ] Implement User Sync:
    -   Check if user exists by phone.
    -   If not, create user with dummy email (e.g., `phone@phone.login`).
- [ ] Implement Session Minting:
    -   Use `djwt` to sign a custom JWT compatible with Supabase RLS.

### 3. Frontend UI
- [ ] Create/Update Login Component to support "Phone Login" tab/button.
    -   Add `recaptcha-container` div.
    -   Handle "Send Code" and "Verify Code" states.

### 4. Verification
- [ ] Test with a real phone number.
- [ ] Verify user is created in Supabase `auth.users`.
- [ ] Verify user can access RLS-protected resources (like "My Account").

## Dependencies
- Frontend: `firebase` (already installed).
- Backend: `djwt` (Deno standard).
