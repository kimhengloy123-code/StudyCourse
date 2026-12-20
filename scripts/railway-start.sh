#!/usr/bin/env bash
set -e

cd /var/www/html

# Ensure APP_KEY exists (set APP_KEY in Railway Variables to persist across redeploys)
if [ -z "$APP_KEY" ]; then
  export APP_KEY="base64:$(php -r 'echo base64_encode(random_bytes(32));')"
  echo "[railway-start] Warning: APP_KEY was not set; generated an ephemeral key. Set APP_KEY in Railway Variables."
fi

# Auto-map Railway MySQL plugin variables when DB_HOST is not explicitly configured
if [ -z "$DB_HOST" ] && [ -n "$MYSQLHOST" ]; then
  export DB_CONNECTION="mysql"
  export DB_HOST="$MYSQLHOST"
  export DB_PORT="${MYSQLPORT:-3306}"
  export DB_DATABASE="${MYSQLDATABASE:-railway}"
  export DB_USERNAME="${MYSQLUSER:-root}"
  export DB_PASSWORD="${MYSQLPASSWORD:-}"
elif [ -z "$DB_HOST" ] && [ -n "$MYSQL_URL" ]; then
  export DB_CONNECTION="mysql"
  export DB_URL="$MYSQL_URL"
elif [ -z "$DB_CONNECTION" ]; then
  export DB_CONNECTION="sqlite"
  export DB_DATABASE="/var/www/html/database/database.sqlite"
  touch "$DB_DATABASE"
fi

# Ensure public storage symlink exists
php artisan storage:link >/dev/null 2>&1 || true

# Run migrations and seed the 10 built-in courses safely (idempotent)
php artisan config:clear >/dev/null 2>&1 || true
php artisan migrate --force
php artisan db:seed --force

echo "[railway-start] Starting StudyCourse on 0.0.0.0:${PORT:-8080} (DB_CONNECTION=${DB_CONNECTION})..."
exec php artisan serve --host=0.0.0.0 --port="${PORT:-8080}"
