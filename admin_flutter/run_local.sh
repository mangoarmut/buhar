#!/bin/bash
flutter run -d chrome \
  --dart-define=SUPABASE_URL=https://ocqekhxodmxaxuueiqcs.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9jcWVraHhvZG14YXh1dWVpcWNzIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjYwNzY5MDAsImV4cCI6MjA4MTY1MjkwMH0.74OusM193UP2YFAn_tusLYiexryh5AHDUgKsPH1vY-g \
  --dart-define=API_BASE_URL=http://localhost:3000
