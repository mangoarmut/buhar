#!/bin/sh

# Fail on error
set -e

echo "🚀 Starting Serverpod Entrypoint..."

# Default Values if not set
export DB_HOST=${DB_HOST:-"postgres"}
export DB_PORT=${DB_PORT:-"5432"}
export DB_USER=${DB_USER:-"postgres"}
export DB_NAME=${DB_NAME:-"buhar_server"}
export REDIS_HOST=${REDIS_HOST:-"redis"}
export REDIS_PORT=${REDIS_PORT:-"6379"}
export API_HOST=${API_HOST:-"api.buhar.co"}
export WEB_HOST=${WEB_HOST:-"app.buhar.co"}
export INSIGHTS_HOST=${INSIGHTS_HOST:-"insights.buhar.co"}

# Using DB_PASSWORD, REDIS_PASSWORD, SERVICE_SECRET, and AUTH_KEY environment variables (Standard method)
echo "Using standard environment variables for configuration."

SERVICE_SECRET=${SERVICE_SECRET:-"H7x8_SecureServiceSecret_!997_MustBeLongAndRandom"}
AUTH_KEY=${AUTH_KEY:-"SecureAuthKey_!883_ForJwtSigning_MustBeLongAndRandom"}
EMAIL_SECRET_HASH_PEPPER=${EMAIL_SECRET_HASH_PEPPER:-"DefaultPepper_ChangeMeInProd_!99382"}

echo "🔐 Generating passwords.yaml (Atomic Write)..."

# Atomic write using heredoc to prevent race conditions
cat <<EOF > config/passwords.yaml
development:
  database: '${DB_PASSWORD}'
  redis: '${REDIS_PASSWORD}'
  serviceSecret: '${SERVICE_SECRET}'
  authKey: '${AUTH_KEY}'
  emailSecretHashPepper: '${EMAIL_SECRET_HASH_PEPPER}'
  # Required by JwtConfigFromPasswords (Serverpod 3.1.1+)
  jwtHmacSha512PrivateKey: '${AUTH_KEY}' # Reusing AUTH_KEY for convenience
  jwtRefreshTokenHashPepper: '${EMAIL_SECRET_HASH_PEPPER}' # Reusing Pepper for convenience
staging:
  database: '${DB_PASSWORD}'
  redis: '${REDIS_PASSWORD}'
  serviceSecret: '${SERVICE_SECRET}'
  authKey: '${AUTH_KEY}'
  emailSecretHashPepper: '${EMAIL_SECRET_HASH_PEPPER}'
  jwtHmacSha512PrivateKey: '${AUTH_KEY}'
  jwtRefreshTokenHashPepper: '${EMAIL_SECRET_HASH_PEPPER}'
production:
  database: '${DB_PASSWORD}'
  redis: '${REDIS_PASSWORD}'
  serviceSecret: '${SERVICE_SECRET}'
  authKey: '${AUTH_KEY}'
  emailSecretHashPepper: '${EMAIL_SECRET_HASH_PEPPER}'
  jwtHmacSha512PrivateKey: '${AUTH_KEY}'
  jwtRefreshTokenHashPepper: '${EMAIL_SECRET_HASH_PEPPER}'
EOF

# Ensure data is physically written to disk (CRITICAL for slow I/O systems)
sync
sleep 3
sync
echo "✅ passwords.yaml is ready and synced (waited 3s)."

echo "--- DEBUG: Generated config/passwords.yaml (visually prefixed with '|') ---"
sed 's/^/| /' config/passwords.yaml
echo "--- DEBUG: END ---"

# 2. Update config/production.yaml
echo "⚙️  Updating production.yaml..."

# We use a temporary file to substitute values
# Note: This simply overwrites the file with a clean template injected with ENV vars.
# This is safer than sed replacement on an unknown file content.

cat > config/production.yaml <<EOF
apiServer:
  port: 8080
  publicHost: ${API_HOST}
  publicPort: 443
  publicScheme: https
  address: 0.0.0.0

insightsServer:
  port: 8081
  publicHost: ${INSIGHTS_HOST}
  publicPort: 443
  publicScheme: https
  address: 0.0.0.0

webServer:
  port: 8082
  publicHost: ${WEB_HOST}
  publicPort: 443
  publicScheme: https
  address: 0.0.0.0

database:
  host: ${DB_HOST}
  port: ${DB_PORT}
  name: ${DB_NAME}
  user: ${DB_USER}
  requireSsl: false # Change to true if using managed cloud DB requiring SSL

redis:
  enabled: true
  host: ${REDIS_HOST}
  port: ${REDIS_PORT}
  # password is loaded from passwords.yaml

maxRequestSize: 524288

sessionLogs:
  consoleEnabled: true
  persistentEnabled: true
  consoleLogFormat: json

auth:
  jwt:
    issuer: buhar.co
    audience: buhar.co
    tokenExpiration: 60m
    validationTime: 60m
EOF

# 3. Apply Migrations (Optional but recommended for auto-deploy)
if [ "$APPLY_MIGRATIONS" = "true" ]; then
    echo "📦 Applying database migrations..."
    dart bin/main.dart --mode=production --role=monolith --apply-migrations
fi

# 4. Start Server
echo "✅ Starting Server (JIT Mode)..."
exec dart bin/main.dart --mode=$runmode --server-id=$serverid --logging=$logging --role=$role
