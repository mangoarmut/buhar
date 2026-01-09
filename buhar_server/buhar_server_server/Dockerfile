# Build stage - now runtime stage for JIT
FROM dart:3.8.0

# Set working directory
WORKDIR /app

# Copy the server package
COPY . .

# Install dependencies
RUN dart pub get

# Remove AOT compilation
# RUN export DART_VM_OPTIONS="--old_gen_heap_size=2048" && dart compile exe bin/main.dart -o bin/server

# Expose ports
EXPOSE 8080
EXPOSE 8081
EXPOSE 8082

# Define the entrypoint command
RUN chmod +x ./docker-entrypoint.sh
ENTRYPOINT ["./docker-entrypoint.sh"]
