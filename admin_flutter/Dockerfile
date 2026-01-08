# Stage 1: Build the Flutter Web Application
FROM ghcr.io/cirruslabs/flutter:stable AS build

WORKDIR /app

# Copy the shared client package (Required for ../buhar_server/buhar_server_client dependency)
COPY buhar_server/buhar_server_client /app/buhar_server/buhar_server_client

# Copy the admin application
COPY admin_flutter /app/admin_flutter

# Set working directory to the admin app
WORKDIR /app/admin_flutter

# Force clean install to avoid lockfile conflicts from host
RUN rm -f pubspec.lock
RUN flutter clean

# Get dependencies
RUN flutter pub get

# Build args
ARG API_BASE_URL

# Build for web
# Pass the build args as dart-define
RUN echo "Building with API_BASE_URL=$API_BASE_URL"
RUN flutter build web --release \
    --dart-define=API_BASE_URL=$API_BASE_URL

# Stage 2: Serve with Nginx
FROM nginx:alpine

# Copy the build output to Nginx's html directory
COPY --from=build /app/admin_flutter/build/web /usr/share/nginx/html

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
