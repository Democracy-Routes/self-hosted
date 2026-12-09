#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
env_file=${COMPOSE_ENV_FILES:-.env}
export COMPOSE_ENV_FILES="$env_file"
if [ -n "$(docker compose config --services | sed -n '/^polis-postgres$/p')" ]; then
  docker compose exec -T polis-postgres sh -c \
    'psql -U "$POSTGRES_USER" -d "$POSTGRES_DB" -v ON_ERROR_STOP=1 -q' \
    < init/polis/001_is_listed.sql
else
  printf 'Citizens migrations run automatically at application startup.\n'
fi
