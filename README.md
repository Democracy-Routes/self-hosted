# Democracy Routes standalone source-build preview

This bundle runs Citizens and Polis together with Nginx. Version `0.1.0-dev.1` builds the application images from immutable public source commits. It is an experimental integration artifact, not a public release with published application images. Fresh-VPS acceptance testing is still required.

## Components

- Citizens `0.9.0-alpha.1` integration source at commit `68ee36bf45ce976602cde4b1258d17ebef8e489f`.
- Democracy Routes Polis, based on PolisOrbis `1.5.0`, at commit `b9d34aec3dd4d553d44ccce5cfba7abd8a3dca00`.
- Public Polis math and PostgreSQL images tagged `1.5.0`.
- Nginx `1.27-alpine`, with the existing public signup and purge restrictions.
- Isolated named volumes and an internal-only Polis database network.

Citizens-only and Polis-only profiles are intentionally not provided. No quick installer is included.

## Requirements

- Debian 13 or Ubuntu 24.04 LTS on AMD64 are the acceptance targets.
- Docker Engine with the Compose plugin, Buildx, Git, curl, Python 3 and OpenSSL.
- Provisional engineering targets: at least 4 GB RAM and 2 vCPU; 8 GB RAM and 4 vCPU recommended. These are not measured production requirements.
- At least 40 GB free disk for the initial evaluation, plus recordings and backups. Measure usage before choosing a production server.
- Two domains or subdomains. HTTPS is required for phone microphone access outside localhost.

Local AI inference is not part of this bundle. Transcription and analysis remain unconfigured until an administrator selects providers in Citizens Settings.

## Configure

Extract the ZIP, enter its directory, and create the private environment file:

```sh
cp .env.example .env
chmod 600 .env
openssl rand -hex 32
openssl rand -hex 24
openssl rand -hex 24
```

Use the first random value for `APP_SECRET`, the second for `POSTGRES_PASSWORD`, and the third for `WEBSERVER_PASS`. Edit `.env` and replace every `CHANGE_ME` value. Set the two public URLs, hostnames and operator details. Keep passwords hexadecimal unless you also URL-encode `DATABASE_URL` yourself.

The default subnet is `172.31.254.0/24`. If it conflicts with another Docker network, choose a different unused `EDGE_SUBNET` and a matching `PROXY_IP`.

Validate before building:

```sh
docker compose --env-file .env.example -f compose.yml config >/dev/null
docker compose config
```

The first command validates variable interpolation only; `.env` is still required before startup.

## Start

```sh
docker compose up -d --build
docker compose ps
```

The source builds can take several minutes. On its first start the current Polis math image resolves Maven dependencies from Maven Central; the math service therefore has outbound network access and initial results can be delayed. This runtime dependency resolution is a release-hardening concern for offline or tightly restricted installations. PostgreSQL remains on the internal-only network.

The internal proxy listens on `127.0.0.1:18080`. For local evaluation, use hostnames such as `citizens.localhost` and `polis.localhost`, set both public URLs and `POLIS_EXTERNAL_HOST` to include `:18080`, and open:

```text
http://citizens.localhost:18080
http://polis.localhost:18080
```

For a public installation, keep `PROXY_BIND=127.0.0.1` and terminate HTTPS on an existing host reverse proxy. `proxy/external-https.example.conf` is an example for host Nginx; replace its domains and certificate paths, run `nginx -t`, and reload only after validation. This external TLS example has not been acceptance-tested by the local Compose test.

## Administrators and the bridge

Create the Citizens administrator interactively:

```sh
sh bin/create-citizens-admin.sh
```

Create a Polis organizer account through the loopback-only admin port:

```sh
sh bin/create-polis-account.sh
```

Then issue the bridge API key:

```sh
sh bin/create-polis-api-key.sh organizer@example.org
```

Enter the key in **Citizens Settings → AI → Polis**. Within this integrated bundle use `http://polis-server:5000` as the internal base URL; participants still receive the public URL configured in `POLIS_PUBLIC_URL`. For a separate Polis installation, use its public HTTPS base URL instead. The key is shown once. Conversations created through it belong to that Polis account. Use a dedicated account for each Citizens installation; do not share an administrator account between organizations.

Public account registration and `/api/v3/prune` are blocked by Nginx. `PRUNE_ENABLED=false` is forced in Compose. Do not bypass those controls.

## Backups

```sh
sh bin/backup.sh
```

Backups go to `BACKUP_ROOT` (default `./backups`) and contain a transaction-consistent Citizens SQLite database, Citizens files, a PostgreSQL custom-format dump, Compose provenance, and the private `.env`. The directory is created with restricted permissions because it contains secrets and potentially sensitive participation data. Copy backups off the host and encrypt them.

`BACKUP_KEEP` defaults to seven snapshots. Backup retention must be aligned with the assembly's audio and transcript deletion policy: deleting data in the application does not remove it from existing backups. Shorter backup retention or selective backup procedures may be necessary for zero-retention commitments.

## Restore

Restoration replaces the current project's Citizens volume and Polis database. Stop user activity first. Use a disposable copy to rehearse before relying on a backup.

```sh
sh bin/restore.sh backups/democracyroutes-YYYYMMDDTHHMMSSZ
```

The script verifies checksums and requires `APP_SECRET` to match the backup. Type `RESTORE` when prompted. For an automated disposable test only, `RESTORE_CONFIRM=YES` may be set explicitly. The existing `.env` remains in place; restore its other backed-up values manually when moving to a new host.

## Updates and rollback

1. Install the new bundle in a separate directory and compare `version.json` and `.env.example` with the current deployment.
2. Run `sh bin/backup.sh` and verify that the backup completes.
3. Copy the current `.env` only after reviewing changed variables. Never carry over old immutable source or image values unintentionally.
4. Run `docker compose up -d --build`, `sh bin/migrate.sh`, and `docker compose ps`.
5. Exercise organizer login, assembly access, a Polis conversation and the bridge.

There is no automatic updater. Reverting containers does not revert database migrations. Rollback may require restoring the pre-update backup into the matching Compose project; test that procedure before an upgrade involving real data.

## Operations

```sh
docker compose ps
docker compose logs --tail=100 citizens polis-server polis-math polis-postgres
docker compose restart
docker compose down
```

`docker compose down` preserves named volumes. Never use `down --volumes` as a routine stop or update operation.

## Validation boundary

See `version.json` for machine-readable validation status and `VALIDATION.md` for executed checks and limitations. Local success does not replace fresh-server, physical-phone, accessibility or real-event acceptance tests. Nextcloud installation is a separate distribution method and is not installed or tested by this bundle.
