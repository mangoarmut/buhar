# Multi-tenant Email & Branding Implementation

- [ ] **Redirect Configuration (Fixing api.buhar.co issue)**
    - [ ] Add `https://hlwlikit.com/auth/callback` to Supabase Redirect URLs.
    - [ ] Add `https://buhar.co/auth/callback` to Supabase Redirect URLs.
    - [ ] Verify `window.location.origin` logic in production.

- [ ] **Infrastructure Repair (Self-Hosted)**
    - [x] Analyze `relation "buckets" does not exist` error.
    - [x] Create `database/init_storage_schema.sql` (Repair Script).
    - [x] Run repair script in Supabase Studio.
    - [x] Run repair script in Supabase Studio.

- [ ] **Legal Policies Implementation**
    - [x] Generate `database/migration_policies_seed.sql`.
    - [x] Run policies migration script in Supabase Studio.
- [ ] **Google Login Branding**
    - [ ] User to update "OAuth Consent Screen" in Google Cloud Console.

- [ ] **Multi-tenant Email Hook (Supabase Edge Function)**
    - [x] Create `supabase/functions/auth-send-email` directory.
    - [x] Implement domain detection Logic (`redirect_to` analysis).
    - [x] Implement Resend API integration (fetching `resend_api_key` from `stores` table).
    - [x] Deploy `auth-send-email` function.
    - [ ] Configure Supabase Auth Hooks to use `auth-send-email`.

- [ ] **Verification**
    - [ ] Test Password Reset from `buhar.co` (Should see Buhar branding).
    - [ ] Test Password Reset from `buhar.co` (Should see Buhar branding).
    - [ ] Test Password Reset from `hlwlikit.com` (Should see HLW branding).

- [x] **Legal Policy Pages & Facebook Login**
    - [x] Create `/gizlilik-politikasi` page (moved to root)
    - [x] Create `/kullanim-kosullari` page (moved to root)
    - [x] Create `/iptal-iade` page (moved to root)
    - [x] Add Facebook login button to login page
    - [x] Configure Facebook OAuth in Supabase

- [ ] **Notification Enhancements**
    - [ ] **OneSignal Integration (Hybrid Approach)**: Investigate integration without breaking existing transactional FCM.
