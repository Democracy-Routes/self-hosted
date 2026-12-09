#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
umask 077
root=$(sed -n 's/^BACKUP_ROOT=//p' .env | tail -n 1)
keep=$(sed -n 's/^BACKUP_KEEP=//p' .env | tail -n 1)
root=${root:-./backups}
keep=${keep:-7}
stamp=$(date -u +%Y%m%dT%H%M%SZ)
dest="$root/democracyroutes-$stamp"
snapshot="/.citizens-backup-$stamp.db"
mkdir -p "$dest"

cleanup() {
  docker compose exec -T citizens rm -f "$snapshot" >/dev/null 2>&1 || true
}
trap cleanup EXIT INT TERM

docker compose exec -T citizens python - "$snapshot" <<'PY'
import sqlite3, sys
source = sqlite3.connect("file:/data/citizens.db?mode=ro", uri=True)
target = sqlite3.connect(sys.argv[1])
with target:
    source.backup(target)
result = target.execute("PRAGMA integrity_check").fetchone()[0]
if result != "ok":
    raise SystemExit(f"Citizens backup integrity check failed: {result}")
target.close()
source.close()
PY
docker compose cp "citizens:$snapshot" "$dest/citizens.db"
docker compose exec -T citizens tar czf - -C /data \
  --exclude='./citizens.db' --exclude='./citizens.db-wal' --exclude='./citizens.db-shm' \
  --exclude='./temp' --exclude='./exports' --exclude='.citizens-backup-*.db' \
  . > "$dest/citizens-files.tar.gz"
docker compose exec -T polis-postgres sh -c \
  'pg_dump -U "$POSTGRES_USER" -d "$POSTGRES_DB" -Fc' > "$dest/polis.dump"
cp .env "$dest/environment"
cp compose.yml version.json "$dest/"
(cd "$dest" && sha256sum citizens.db citizens-files.tar.gz polis.dump environment compose.yml version.json > SHA256SUMS)
printf 'Backup created: %s\n' "$dest"

ls -1d "$root"/democracyroutes-* 2>/dev/null | sort | head -n "-$keep" | while read -r old; do
  case "$old" in "$root"/democracyroutes-*) rm -rf -- "$old"; printf 'Pruned %s\n' "$old" ;; esac
done
