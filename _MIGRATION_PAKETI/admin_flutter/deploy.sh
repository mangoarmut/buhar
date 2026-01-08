#!/bin/bash

echo "🚀 Başlıyor: Flutter Admin Panel Deployment (Hardcoded Credentials)"

# Hata oluşursa dur
set -e

echo "🧹 Temizlik yapılıyor..."
flutter clean

echo "📦 Web sürümü derleniyor..."
# Read .env file (handle both locations)
if [ -f ".env" ]; then
    ENV_FILE=".env"
elif [ -f "assets/env" ]; then
    ENV_FILE="assets/env"
else
    echo "❌ Hata: .env dosyası bulunamadı!"
    exit 1
fi

echo "🔧 Yapılandırma okunuyor: $ENV_FILE"

# Extract variables (careful quoting for shell)
SUPABASE_URL=$(grep SUPABASE_URL $ENV_FILE | cut -d '=' -f2)
SUPABASE_ANON_KEY=$(grep SUPABASE_ANON_KEY $ENV_FILE | cut -d '=' -f2)

# Standart build (web-renderer flag'i bu sürümde desteklenmiyor olabilir)
flutter build web --release \
  --dart-define=SUPABASE_URL=$SUPABASE_URL \
  --dart-define=SUPABASE_ANON_KEY=$SUPABASE_ANON_KEY \
  --dart-define=API_BASE_URL=https://hlwlikit.com

echo "✅ Derleme tamamlandı."

echo "🔥 Firebase'e yükleniyor..."
npx firebase-tools deploy --only hosting --project admin-59b98

echo "🎉 İşlem Başarılı! Siteye gidip Ctrl+F5 yapmayı unutmayın."
