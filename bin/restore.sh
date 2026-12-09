#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
backup=${1:-}
if [ -z "$backup" ] || [ ! -d "$backup" ]; then
  echo "Usage: $0 BACKUP_DIRECTORY" >&2
  exit 2
fi
backup=$(cd "$backup" && pwd)
if [ "${RESTORE_CONFIRM:-}" != "YES" ]; then
  printf 'This replaces Citizens and Polis data in the current Compose project. Type RESTORE: '
  read -r answer
  [ "$answer" = "RESTORE" ] || { echo 'Cancelled.'; exit 1; }
fi
(cd "$backup" && sha256sum -c SHA256SUMS)
old_secret=$(sed -n 's/^APP_SECRET=//p' "$backup/environment" | tail -n 1)
new_secret=$(sed -n 's/^APP_SECRET=//p' .env | tail -n 1)
[ -n "$old_secret" ] && [ "$old_secret" = "$new_secret" ] || {
  echo 'APP_SECRET differs. Restore the backed-up .env values before restoring the database.' >&2
  exit 1
}
project=$(sed -n 's/^COMPOSE_PROJECT_NAME=//p' .env | tail -n 1)
project=${project:-democracyroutes}
volume="${project}_citizens_data"
docker volume inspect "$volume" >/dev/null

docker compose stop proxy citizens polis-server polis-math polis-file-server
docker compose up -d polis-postgres
docker run --rm -v "$volume":/data -v "$backup":/restore:ro alpine:3.22 sh -c '
  find /data -mindepth 1 -maxdepth 1 -exec rm -rf -- {} +
  tar xzf /restore/citizens-files.tar.gz -C /data
  cp /restore/citizens.db /data/citizens.db
  chown -R 10001:10001 /data
'
docker compose exec -T polis-postgres sh -c \
  'dropdb -U "$POSTGRES_USER" --if-exists --force "$POSTGRES_DB" && createdb -U "$POSTGRES_USER" "$POSTGRES_DB" && pg_restore -U "$POSTGRES_USER" -d "$POSTGRES_DB" -Fc --no-owner' \
  < "$backup/polis.dump"
sh bin/migrate.sh
docker compose up -d
printf 'Restore completed from %s\n' "$backup"
