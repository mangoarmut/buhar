#!/bin/bash
flutter run -d chrome --web-port=45479 \
  --dart-define=SUPABASE_URL=https://api.buhar.co \
  --dart-define=SUPABASE_ANON_KEY=eyJ0eXAiOiJKV1QiLCJhbGciOiJIUzI1NiJ9.eyJpc3MiOiJzdXBhYmFzZSIsImlhdCI6MTc2NzY2MjQ2MCwiZXhwIjo0OTIzMzM2MDYwLCJyb2xlIjoiYW5vbiJ9.oRV5KrO-8-UwckB1ciPj0CHlIImX05RDUwafleR-CRk \
  --dart-define=API_BASE_URL=https://buhar.co
