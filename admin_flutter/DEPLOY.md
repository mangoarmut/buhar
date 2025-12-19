# Flutter Admin Panel - Deployment Guide

## Build for Web (CanvasKit)

```bash
# Production build
flutter build web --release --web-renderer canvaskit

# Build output will be in: build/web/
```

## Deploy to Cloudflare Pages

### Option 1: Direct Upload
1. Go to Cloudflare Dashboard > Pages
2. Create new project > Direct Upload
3. Upload `build/web/` folder
4. Set custom domain: `yonetim.hlwlikit.com`

### Option 2: Git Integration
1. Push code to GitHub
2. Connect repo to Cloudflare Pages
3. Build command: `flutter build web --release --web-renderer canvaskit`
4. Build output directory: `build/web`
5. Set environment variable: `FLUTTER_VERSION=stable`

## Environment Variables (Cloudflare)
```
SUPABASE_URL=your_supabase_url
SUPABASE_ANON_KEY=your_anon_key
```

## Custom Domain Setup
1. Add CNAME record: `yonetim` → `<project>.pages.dev`
2. Enable SSL in Cloudflare

## Post-Deployment Checklist
- [ ] Verify authentication works
- [ ] Test order management
- [ ] Check product/customer screens
- [ ] Verify role-based access
