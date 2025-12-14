# HLWLikit E-Ticaret Platformu

## 🏗️ Proje Yapısı

```
hlwlikit/
├── backend/          # Admin Panel (Next.js)
│   ├── app/
│   │   ├── api/      # REST API endpoints
│   │   ├── dashboard/# Admin panel sayfaları
│   │   └── auth/     # Giriş/Kayıt sayfaları
│   ├── components/
│   └── lib/
│
├── frontend/         # Müşteri Sitesi (Next.js)
│   ├── app/
│   │   ├── urunler/  # Ürün listesi
│   │   ├── urun/     # Ürün detay
│   │   ├── sepet/    # Sepet
│   │   └── odeme/    # Ödeme
│   ├── components/
│   └── lib/
```

## 🚀 Deployment

| Servis | Platform | Domain |
|--------|----------|--------|
| Backend | Vercel | `admin.hlwlikit.com` |
| Frontend | Vercel | `hlwlikit.com` |
| Database | Supabase | - |
| Storage | Cloudflare R2 | `cdn.hlwlikit.com` |

## 🛠️ Lokalde Çalıştırma

### Backend (Admin Panel)
```bash
cd backend
pnpm install
pnpm dev
# http://localhost:3000
```

### Frontend (Müşteri Sitesi)
```bash
cd frontend
pnpm install
pnpm dev --port 3001
# http://localhost:3001
```

## 🔐 Environment Variables

### Backend (.env.local)
```env
NEXT_PUBLIC_SUPABASE_URL=https://xxx.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=eyJ...
SUPABASE_SERVICE_ROLE_KEY=eyJ...
```

### Frontend (.env.local)
```env
NEXT_PUBLIC_SUPABASE_URL=https://xxx.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=eyJ...
NEXT_PUBLIC_SITE_URL=https://hlwlikit.com
```

## 📝 Lisans
MIT
