# Democracy Routes standalone source-build preview

This bundle installs Democracy Routes (the Citizens application) with Nginx. Polis is not required. Version `0.3.0-dev.1` builds the application from an immutable source commit and remains an experimental integration artifact, not a public release with published application images. Fresh-VPS acceptance testing is still required.

## Components

- Democracy Routes `0.9.0-alpha.1`, standalone UX source at commit `1a45679f05e67c5e32f417a5ccff9256b8c8501b`.
- Nginx `1.27-alpine` and one persistent Citizens volume.
- Optional `compose.polis.yml`: Democracy Routes Polis based on PolisOrbis `1.5.0` at commit `b9d34aec3dd4d553d44ccce5cfba7abd8a3dca00`, with its server, math, file-server and PostgreSQL services.

No quick installer or Voxit profile is included. Nextcloud is a separate installation method and is not installed by this bundle.

## Requirements

- Debian 13 or Ubuntu 24.04 LTS on AMD64 are the acceptance targets.
- Docker Engine with the Compose plugin, Buildx, Git, curl, Python 3 and OpenSSL.
- Provisional engineering targets: at least 4 GB RAM and 2 vCPU; 8 GB RAM and 4 vCPU recommended. These are not measured production requirements.
- At least 40 GB free disk for evaluation, plus recordings and backups.
- One domain or subdomain for Democracy Routes. HTTPS is required for phone microphone access outside localhost. A second subdomain is needed only when the optional Polis extension is enabled.

Local AI inference is not included. Configure transcription and analysis providers after installation in **Settings**. Polis can also be configured there as an optional external integration without enabling the bundled Polis services.

## Configure standalone

Extract the ZIP, enter its directory, and create the private environment file:

```sh
cp .env.example .env
chmod 600 .env
openssl rand -hex 32
```

Use the random value for `APP_SECRET`. Edit `.env` and set `CITIZENS_HOST` and `CITIZENS_PUBLIC_URL`. The default `COMPOSE_FILE=compose.yml` does not require or create Polis containers, variables, networks or volumes.

If `172.31.254.0/24` conflicts with another Docker network, choose an unused `EDGE_SUBNET` and matching `PROXY_IP`.

Validate and start:

```sh
docker compose --env-file .env -f compose.yml config >/dev/null
docker compose config
docker compose up -d --build
docker compose ps
```

The first command validates interpolation only. The source build can take several minutes. The proxy listens on `127.0.0.1:18080`.

For local evaluation, use `CITIZENS_HOST=citizens.localhost` and `CITIZENS_PUBLIC_URL=http://citizens.localhost:18080`, then open `http://citizens.localhost:18080`.

For a public installation, keep `PROXY_BIND=127.0.0.1` and terminate HTTPS on an existing host reverse proxy. `proxy/external-https.example.conf` is an example for host Nginx; replace its domains and certificate paths, run `nginx -t`, and reload only after validation. The external TLS example has not been acceptance-tested locally.

## Administrator onboarding

Create the administrator interactively:

```sh
sh bin/create-citizens-admin.sh
```

Sign in, configure transcription and analysis providers, and create a synthetic test assembly before an actual event. Creating an organized assembly does not start recording automatically.

## Recording during the Public Alpha

- Use at least two independent phones per table. Add the second through the table's recorder QR flow; do not assume this protects against a shared server, storage, power or venue-network failure.
- Keep each recorder page visible and the screen active. Disable auto-lock where the venue permits, charge the devices, and verify microphone permission and free storage before participants arrive.
- Watch capture, connection and synchronization separately. A disconnected phone may still be recording locally; a connected phone is not necessarily capturing.
- Keep an independent audio backup for important or irreplaceable events.
- Before participants leave, check both devices and verify that recovered audio can be played. If the server is unreachable, use the recorder's recovery download: it creates a ZIP containing the original audio segments and a checksum/completeness manifest, not a falsely combined audio file.
- Locked-screen and background recording are not guaranteed by mobile browsers. Test the exact Android/iOS devices and browser versions at the venue; physical-device acceptance remains outstanding.

## Optional external Polis integration

Generate an API key on a compatible external Polis instance and enter its public HTTPS URL and key in **Settings → AI → Polis**. The ordinary discussion, recording, transcription, analysis and report workflows do not require Polis. Review statements in Citizens before exporting them. Agenda polls are activated manually; no poll is published during assembly creation.

## Optional bundled Polis extension

The full stack remains available for experimental development. Set this in `.env`:

```sh
COMPOSE_FILE=compose.yml:compose.polis.yml
```

Uncomment and complete the Polis values in `.env.example`, including separate random hexadecimal values for `POSTGRES_PASSWORD` and `WEBSERVER_PASS`. Keep database passwords hexadecimal unless you URL-encode `DATABASE_URL` yourself. Then run:

```sh
docker compose --env-file .env -f compose.yml -f compose.polis.yml config
docker compose config
docker compose up -d --build
```

Create a Polis organizer and issue the bridge key through the loopback-only admin port:

```sh
sh bin/create-polis-account.sh
sh bin/create-polis-api-key.sh organizer@example.org
```

Within this optional bundle use `http://polis-server:5000` as the Citizens Polis base URL; participants still receive the configured public URL. Use a dedicated Polis account for each Citizens installation and do not share administrator accounts between organizations. Public account registration and `/api/v3/prune` are blocked by Nginx, and `PRUNE_ENABLED=false` is forced.

The current Polis math image resolves Maven dependencies on its first start. Math therefore has outbound network access while PostgreSQL remains on an internal-only network. This runtime dependency is a release-hardening concern for restricted installations.

## Backups

```sh
sh bin/backup.sh
```

Backups go to `BACKUP_ROOT` (default `./backups`) and contain a transaction-consistent Citizens SQLite database, Citizens files, Compose provenance and the private environment file. When the Polis extension is active, they also contain its PostgreSQL dump and override file. The directory is created with restricted permissions. Copy backups off the host and encrypt them.

`BACKUP_KEEP` defaults to seven snapshots. Align backup retention with audio and transcript deletion policies: deleting data in the application does not delete it from existing backups. Zero-retention commitments may require shorter retention or selective backup procedures.

The scripts honor the standard `COMPOSE_ENV_FILES` setting when a non-default environment filename is used.

## Restore

Restoration replaces the current project's Citizens volume and any Polis database included in the backup. Stop user activity first and rehearse with disposable data.

```sh
sh bin/restore.sh backups/democracyroutes-YYYYMMDDTHHMMSSZ
```

The script verifies checksums and requires `APP_SECRET` to match. Type `RESTORE` when prompted. `RESTORE_CONFIRM=YES` is intended only for automated disposable tests. A backup containing Polis data cannot be restored into a standalone-only Compose configuration; enable the override first.

## Updates and rollback

1. Install the new bundle separately and compare `version.json` and `.env.example` with the current deployment.
2. Run `sh bin/backup.sh` and verify completion.
3. Review changed variables before copying the existing environment values.
4. Run `docker compose up -d --build`, `sh bin/migrate.sh` and `docker compose ps`.
5. Exercise login, assembly access, recording and report export; test Polis only when configured.

There is no automatic updater. Reverting containers does not revert database migrations. Rollback may require restoring the pre-update backup into the matching Compose project.

## Operations

```sh
docker compose ps
docker compose logs --tail=100 citizens proxy
docker compose restart
docker compose down
```

With the optional extension, use `docker compose logs --tail=100 polis-server polis-math polis-postgres` for Polis diagnostics. `down` preserves named volumes. Never use `down --volumes` as a routine stop or update operation.

## Validation boundary

See `version.json` for machine-readable status and `VALIDATION.md` for executed checks and limitations. Local success does not replace fresh-server, physical-phone, accessibility or real-event acceptance tests. `public_distribution_ready` remains false.
