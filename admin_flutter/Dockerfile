# Stage 1: Build the Flutter Web Application
FROM ghcr.io/cirruslabs/flutter:3.27.1 AS build

WORKDIR /app

# Copy pubspec files
COPY pubspec.yaml pubspec.lock ./

# Get dependencies
RUN flutter pub get

# Copy the rest of the application code
COPY . .

# Build args
ARG SUPABASE_URL
ARG SUPABASE_ANON_KEY
ARG API_BASE_URL

# Build for web
# Pass the build args as dart-define
RUN flutter build web --release --web-renderer html \
    --dart-define=SUPABASE_URL=$SUPABASE_URL \
    --dart-define=SUPABASE_ANON_KEY=$SUPABASE_ANON_KEY \
    --dart-define=API_BASE_URL=$API_BASE_URL

# Stage 2: Serve with Nginx
FROM nginx:alpine

# Copy the build output to Nginx's html directory
COPY --from=build /app/build/web /usr/share/nginx/html

# Copy a custom Nginx configuration to handle SPA routing (Client-side routing)
# We will create next a simple default.conf and put it in /etc/nginx/conf.d/default.conf
RUN echo 'server { \
    listen 80; \
    server_name localhost; \
    root /usr/share/nginx/html; \
    index index.html index.htm; \
    location / { \
    try_files $uri $uri/ /index.html; \
    } \
    }' > /etc/nginx/conf.d/default.conf

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
