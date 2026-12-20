#!/usr/bin/env bash
# Creates the MySQL database + user defined in backend/.env (run once).
# Usage (from the project root or backend folder):  bash scripts/setup_mysql.sh
set -e
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
ENV_FILE="$ROOT/backend/.env"

get_env() { grep -E "^$1=" "$ENV_FILE" | head -n1 | cut -d= -f2- | sed -e 's/^"//' -e 's/"$//'; }

DB_NAME="$(get_env DB_DATABASE)"
DB_USER="$(get_env DB_USERNAME)"
DB_PASS="$(get_env DB_PASSWORD)"

echo "Creating database '$DB_NAME' and user '$DB_USER' (sudo password may be asked)..."
sudo mysql <<SQL
CREATE DATABASE IF NOT EXISTS \`$DB_NAME\` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS '$DB_USER'@'localhost' IDENTIFIED BY '$DB_PASS';
ALTER USER '$DB_USER'@'localhost' IDENTIFIED BY '$DB_PASS';
GRANT ALL PRIVILEGES ON \`$DB_NAME\`.* TO '$DB_USER'@'localhost';
FLUSH PRIVILEGES;
SQL

echo "MySQL ready. Running migrations and seeding courses..."
cd "$ROOT/backend"
php artisan config:clear >/dev/null
php artisan migrate --seed --force
echo "Done! All courses are in the '$DB_NAME' database."
