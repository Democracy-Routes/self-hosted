#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
env_file=${COMPOSE_ENV_FILES:-.env}
export COMPOSE_ENV_FILES="$env_file"
email=${1:-}
if [ -z "$email" ]; then printf 'Email of the Polis account: '; read -r email; fi
dummy="$(printf '%s' "$email" | tr -d '[:space:]' | tr 'A-Z' 'a-z' | md5sum | cut -d' ' -f1)@dummy.net"
key=$(docker compose exec -T polis-server node -e '
const crypto = require("crypto");
let s = crypto.randomBytes(24).toString("base64").replace(/[+/=]/g, "")
  .replace(/[lIO0]/g, "x").toLowerCase();
process.stdout.write("pkey_" + s.slice(0, 17));')
inserted=$(docker compose exec -T polis-postgres sh -c \
  'psql -U "$POSTGRES_USER" -d "$POSTGRES_DB" -At -v ON_ERROR_STOP=1 -v email="$1" -v key="$2"' \
  sh "$dummy" "$key" <<'SQL'
INSERT INTO apikeysndvweifu (uid, apikey)
SELECT u.uid, :'key' FROM users u
JOIN jianiuevyew p ON p.uid = u.uid
WHERE LOWER(u.email) = LOWER(:'email')
ORDER BY u.uid LIMIT 1
RETURNING uid;
SQL
)
if [ -z "$inserted" ]; then
  echo "No account with that email." >&2
  exit 1
fi
printf 'API key for %s (shown once):\n%s\n' "$email" "$key"
printf 'Store it in Citizens Settings -> AI -> Polis; do not commit it.\n'
