#!/usr/bin/env bash
# Quick live check for MySQL database + Laravel API on port 8001.
set -e
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT/backend"

echo "=== 1. Database Connection & Table Counts ==="
php artisan db:show --counts

echo ""
echo "=== 2. Laravel API Health (http://127.0.0.1:8001) ==="
if curl -fsS -m 3 http://127.0.0.1:8001/up >/dev/null 2>&1; then
  echo "OK: /up is reachable"
else
  echo "FAIL: Laravel server is NOT running on port 8001."
  echo "      Start it with: cd backend && php artisan serve --port=8001"
  exit 1
fi

COURSE_COUNT=$(curl -fsS -m 5 http://127.0.0.1:8001/api/courses | python3 -c "import sys,json; print(len(json.load(sys.stdin)))")
echo "OK: GET /api/courses returned $COURSE_COUNT courses"

ADMIN_EMAIL=$(grep -E "^ADMIN_EMAIL=" .env | head -n1 | cut -d= -f2-)
ADMIN_PASSWORD=$(grep -E "^ADMIN_PASSWORD=" .env | head -n1 | cut -d= -f2-)
LOGIN_JSON=$(curl -fsS -m 5 -X POST http://127.0.0.1:8001/api/admin/login \
  -H "Content-Type: application/json" \
  -d "{\"email\":\"$ADMIN_EMAIL\",\"password\":\"$ADMIN_PASSWORD\"}")
TOKEN=$(echo "$LOGIN_JSON" | python3 -c "import sys,json; print(json.load(sys.stdin).get('token',''))")

if [ -n "$TOKEN" ]; then
  REG_COUNT=$(curl -fsS -m 5 http://127.0.0.1:8001/api/admin/registrations \
    -H "Authorization: Bearer $TOKEN" | python3 -c "import sys,json; print(len(json.load(sys.stdin)))")
  echo "OK: POST /api/admin/login succeeded ($ADMIN_EMAIL)"
  echo "OK: GET /api/admin/registrations returned $REG_COUNT student registrations"
else
  echo "FAIL: Admin login did not return a token"
  exit 1
fi
