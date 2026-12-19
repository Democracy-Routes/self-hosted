# Democracy Routes self-hosted

Docker Compose distribution for **Citizens 1.0.0-alpha.2** and optional Democracy
Routes components. Citizens is a functioning open-source MVP in **Public Alpha**:
use it for evaluation, experimentation, development and carefully supervised
pilots, not as the only safeguard for critical recordings.

The default installation pulls a public, versioned AMD64 Citizens image. It does
not build application source and does not install Polis, Nextcloud or a database
server. Citizens stores its data in a persistent volume.

## Components

- Citizens `1.0.0-alpha.2` from [Democracy-Routes/citizens](https://github.com/Democracy-Routes/citizens).
- Nginx `1.27-alpine` and the persistent `citizens_data` volume.
- Optional `compose.polis.yml`: Democracy Routes Polis based on PolisOrbis `1.5.0`
  at commit `b9d34aec3dd4d553d44ccce5cfba7abd8a3dca00`.
- `compose.source.yml`: a separate developer override for building Citizens.

The optional Polis Underscore update at `4469ae7` was reviewed but is not included
in this distribution. It changes only the server dependency manifest/lockfile, but
optional Polis voting/math compatibility has not been revalidated for this release.
Polis remains optional and is not required for recording, transcription, analysis
or reports. For an existing Polis-only installation, use the
[PolisOrbis deployment documentation](https://github.com/Democracy-Routes/polisorbis#running-it).

## Requirements

- An AMD64 Linux server. Debian 13 and Ubuntu 24.04 LTS are the acceptance targets;
  fresh-VPS acceptance remains outstanding.
- Docker Engine with the Docker Compose plugin, Git and OpenSSL. Buildx is needed
  only for source builds or the optional Polis override.
- Provisional engineering targets, not measured production requirements: at least
  4 GB RAM and 2 vCPU; 8 GB RAM and 4 vCPU recommended.
- At least 40 GB free disk for evaluation, plus recordings and backups.
- A domain and HTTPS for real phone recording outside localhost.

Local AI inference is not included. Configure transcription and analysis providers
in **Settings** after installation. Local and external AI services have different
privacy, retention and resource implications.

## Install Citizens standalone

Create and enter an installation directory:

```sh
mkdir -p democracy-routes
cd democracy-routes
```

Clone the canonical distribution and select the immutable release:

```sh
git clone https://github.com/Democracy-Routes/self-hosted.git .
git checkout v0.3.0-alpha.3
```

Create the private configuration and generate an application secret:

```sh
cp .env.example .env
chmod 600 .env
openssl rand -hex 32
```

Put the generated value in `APP_SECRET`, and set `CITIZENS_HOST` and
`CITIZENS_PUBLIC_URL` in `.env`. For local evaluation use
`CITIZENS_HOST=citizens.localhost` and
`CITIZENS_PUBLIC_URL=http://citizens.localhost:18080`.
If `172.31.254.0/24` conflicts with another Docker network, choose an unused
`EDGE_SUBNET` and matching `PROXY_IP`.

Validate, pull and start:

```sh
docker compose config >/dev/null
docker compose pull
docker compose up -d
docker compose ps
```

Create the first administrator interactively:

```sh
sh bin/create-citizens-admin.sh
```

Open `CITIZENS_PUBLIC_URL`, sign in, configure providers and create a synthetic
test assembly before a real event. For local evaluation open
`http://citizens.localhost:18080`.

For a public installation, keep `PROXY_BIND=127.0.0.1` and terminate HTTPS on an
existing host reverse proxy. `proxy/external-https.example.conf` is an example;
replace its domains and certificate paths, run `nginx -t`, and reload only after
validation. External HTTPS acceptance has not been completed.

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

## Developer source build

The ordinary installation never builds Citizens. To build the same release from
source deliberately, use the separate override:

```sh
docker compose -f compose.yml -f compose.source.yml config
docker compose -f compose.yml -f compose.source.yml up -d --build
```

`CITIZENS_SOURCE` selects the source repository and immutable tag or commit.
This is an advanced development path, not the recommended installation.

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

The scripts honor the standard `COMPOSE_ENV_FILES` setting when a non-default environment filename is used. Full current-release backup and restore acceptance is **outstanding**; these procedures are provided for operator evaluation and must be rehearsed with disposable data before relying on them.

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
4. Run `docker compose pull`, `docker compose up -d`, `sh bin/migrate.sh` and `docker compose ps`. Use `--build` only with the deliberate source-build or optional Polis configuration.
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

See `version.json` for machine-readable status and `VALIDATION.md` for executed checks and limitations. Local success does not replace fresh-server, physical-phone, accessibility or real-event acceptance tests. `public_alpha_available` indicates experimental availability; `public_distribution_ready` remains false.
