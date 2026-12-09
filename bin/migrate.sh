#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
docker compose exec -T polis-postgres sh -c \
  'psql -U "$POSTGRES_USER" -d "$POSTGRES_DB" -v ON_ERROR_STOP=1 -q' \
  < init/polis/001_is_listed.sql
