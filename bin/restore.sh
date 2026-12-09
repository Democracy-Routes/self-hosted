#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
env_file=${COMPOSE_ENV_FILES:-.env}
export COMPOSE_ENV_FILES="$env_file"
backup=${1:-}
if [ -z "$backup" ] || [ ! -d "$backup" ]; then
  echo "Usage: $0 BACKUP_DIRECTORY" >&2
  exit 2
fi
backup=$(cd "$backup" && pwd)
if [ "${RESTORE_CONFIRM:-}" != "YES" ]; then
  printf 'This replaces current Citizens data and any Polis data included in the backup. Type RESTORE: '
  read -r answer
  [ "$answer" = "RESTORE" ] || { echo 'Cancelled.'; exit 1; }
fi
(cd "$backup" && sha256sum -c SHA256SUMS)
old_secret=$(sed -n 's/^APP_SECRET=//p' "$backup/environment" | tail -n 1)
new_secret=$(sed -n 's/^APP_SECRET=//p' "$env_file" | tail -n 1)
[ -n "$old_secret" ] && [ "$old_secret" = "$new_secret" ] || {
  echo 'APP_SECRET differs. Restore the backed-up .env values before restoring the database.' >&2
  exit 1
}
if [ -f "$backup/polis.dump" ] && [ -z "$(docker compose config --services | sed -n '/^polis-postgres$/p')" ]; then
  echo 'This backup contains Polis data. Enable compose.polis.yml before restoring it.' >&2
  exit 1
fi
project=$(sed -n 's/^COMPOSE_PROJECT_NAME=//p' "$env_file" | tail -n 1)
project=${project:-democracyroutes}
volume="${project}_citizens_data"
docker volume inspect "$volume" >/dev/null

if [ -f "$backup/polis.dump" ]; then
  docker compose stop proxy citizens polis-server polis-math polis-file-server
  docker compose up -d polis-postgres
else
  docker compose stop proxy citizens
fi
docker run --rm -v "$volume":/data -v "$backup":/restore:ro alpine:3.22 sh -c '
  find /data -mindepth 1 -maxdepth 1 -exec rm -rf -- {} +
  tar xzf /restore/citizens-files.tar.gz -C /data
  cp /restore/citizens.db /data/citizens.db
  chown -R 10001:10001 /data
'
if [ -f "$backup/polis.dump" ]; then
  docker compose exec -T polis-postgres sh -c \
    'dropdb -U "$POSTGRES_USER" --if-exists --force "$POSTGRES_DB" && createdb -U "$POSTGRES_USER" "$POSTGRES_DB" && pg_restore -U "$POSTGRES_USER" -d "$POSTGRES_DB" -Fc --no-owner' \
    < "$backup/polis.dump"
fi
sh bin/migrate.sh
docker compose up -d
printf 'Restore completed from %s\n' "$backup"
