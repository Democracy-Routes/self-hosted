#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
env_file=${COMPOSE_ENV_FILES:-.env}
export COMPOSE_ENV_FILES="$env_file"
port=$(sed -n 's/^POLIS_ADMIN_PORT=//p' "$env_file" | tail -n 1)
public_url=$(sed -n 's/^POLIS_PUBLIC_URL=//p' "$env_file" | tail -n 1)
port=${port:-18192}
printf 'Name: '; read -r name
printf 'Email: '; read -r email
stty -echo 2>/dev/null || true
printf 'Password (8+ characters): '; read -r password
stty echo 2>/dev/null || true
echo
body=$(NAME="$name" EMAIL="$email" PASSWORD="$password" python3 -c '
import hashlib, json, os
dummy = hashlib.md5(os.environ["EMAIL"].strip().lower().encode()).hexdigest() + "@dummy.net"
print(json.dumps({"hname": os.environ["NAME"], "email": dummy,
                  "password": os.environ["PASSWORD"], "gatekeeperTosPrivacy": True}))')
code=$(printf '%s' "$body" | curl -sS -o /dev/null -w '%{http_code}' \
  -H "Origin: $public_url" -H 'Content-Type: application/json' \
  --data-binary @- "http://127.0.0.1:$port/api/v3/auth/new")
if [ "$code" = 200 ]; then
  echo "Created. Sign in at $public_url/signin"
else
  echo "Failed (HTTP $code). Check docker compose logs polis-server." >&2
  exit 1
fi
