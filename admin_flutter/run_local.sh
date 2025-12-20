#!/bin/bash

# Check if .env file exists
if [ ! -f .env ]; then
    echo "❌ .env file not found!"
    exit 1
fi

echo "🚀 Başlatılıyor: Flutter Admin (Local)"
echo "🔧 .env dosyası okunuyor..."

# Read .env file and export variables
export $(grep -v '^#' .env | xargs)

# Run flutter with dart-define
flutter run -d chrome \
  --dart-define=SUPABASE_URL=$SUPABASE_URL \
  --dart-define=SUPABASE_ANON_KEY=$SUPABASE_ANON_KEY
