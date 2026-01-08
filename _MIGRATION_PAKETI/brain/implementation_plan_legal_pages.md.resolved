# Legal Policy Pages & Facebook Login

## Goal
Create dedicated URL pages for legal policies (required for OAuth providers) and add Facebook login alongside Google.

## User Review Required

> [!IMPORTANT]
> Facebook Login requires Facebook App ID and Secret to be added to Supabase Auth settings. You'll need to create a Facebook App at developers.facebook.com.

## Proposed Changes

### Frontend - Legal Policy Pages

#### [NEW] [gizlilik-politikasi/page.tsx](file:///home/gokhan/Masaüstü/hlwlikit/frontend/app/sozlesmeler/gizlilik-politikasi/page.tsx)
- Fetch `policy_privacy` from `stores` table based on domain
- Display in clean, readable layout with ReactMarkdown
- SEO metadata for the page

#### [NEW] [kullanim-kosullari/page.tsx](file:///home/gokhan/Masaüstü/hlwlikit/frontend/app/sozlesmeler/kullanim-kosullari/page.tsx)
- Fetch `policy_terms` from `stores` table
- Same layout as privacy policy

#### [NEW] [iptal-iade/page.tsx](file:///home/gokhan/Masaüstü/hlwlikit/frontend/app/sozlesmeler/iptal-iade/page.tsx)
- Fetch return/refund policy from `stores` table (if exists) or use static content
- Same layout pattern

---

### Frontend - Facebook Login

#### [MODIFY] [giris/page.tsx](file:///home/gokhan/Masaüstü/hlwlikit/frontend/app/giris/page.tsx)
- Add Facebook login button alongside Google
- Use Supabase's `signInWithOAuth` with provider: 'facebook'
- Same redirect logic as Google

#### [MODIFY] [lib/auth.ts](file:///home/gokhan/Masaüstü/hlwlikit/frontend/lib/auth.ts)
- Add `signInWithFacebook` function (similar to Google)

## Verification Plan

### Legal Pages
- Visit `buhar.co/sozlesmeler/gizlilik-politikasi` - should show Buhar's privacy policy
- Visit `hlwlikit.com/sozlesmeler/kullanim-kosullari` - should show HLW's terms

### Facebook Login
- Click Facebook button on login page
- Should redirect to Facebook OAuth
- After approval, should return to site and log in successfully
