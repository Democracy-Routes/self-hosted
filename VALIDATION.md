# Validation record

Validation projects: `drstandalone20261209` and `drfull20261209`, using synthetic data, dedicated networks/volumes and loopback ports `18080`, `18081` and `18193`. No production service, real assembly data, paid AI provider, Nextcloud runtime or load test was used. Containers were stopped after testing; synthetic volumes and backups were preserved.

## Standalone configuration and startup

Passed:

- `docker compose --env-file .env.example -f compose.yml config` and private-environment validation.
- The default project contains exactly `citizens` and `proxy`, and only the `citizens_data` volume. Its rendered configuration contains no Polis service, variable, network or volume.
- Local source build of Democracy Routes commit `580a77810e8094c2bb1c0a444289aca80c556146`; clean startup and healthy Citizens/Nginx containers.
- `bin/create-citizens-admin.sh` and browser sign-in with a synthetic administrator.
- Actual unified browser flow: standalone homepage, one-discussion/one-table creation, five-table/two-discussion creation, invitation handoff and no Polis action while unconfigured. Desktop/mobile screenshots and a 390 px overflow check passed with no post-login browser errors.
- Restart preserved the administrator, assemblies, audio and transcript.

## Standalone audio, mock transcription, report and export

Passed using `standalone2-audio-smoke.py` and a local synthetic Whisper-compatible HTTP container:

- Public join, consent notice and recorder start.
- SHA-256-checked WebM chunk upload, status retrieval and an idempotent duplicate upload of the same chunk.
- Completion with no missing chunks; 10,407 audio bytes assembled.
- Mock transcription returned and stored `Synthetic discussion about better public transport.` No external provider was called.
- Report progress reached one completed table; session ZIP export contained the manifest, audio and transcript.

Evidence is in `standalone2-audio-state.json`. `standalone2-persistence.py` verified these records after restart and restore.

## Standalone backup and restore

Passed with `backups/democracyroutes-20261209T153200Z`:

- Consistent SQLite snapshot, integrity and checksum verification, Citizens files, Compose provenance and environment backup.
- No `polis.dump` was required or produced.
- A post-backup marker assembly was created and disappeared after restore; the original account, assembly, audio bytes and mock transcript returned.

A deployment-script issue was found and corrected: `bin/migrate.sh` previously required `polis-postgres` even for standalone. It now runs Polis initialization only when configured; Citizens migrations remain an application-startup responsibility.

## Optional full-stack regression

Passed using `compose.yml` + `compose.polis.yml`:

- Compose validation and clean startup of Citizens, Polis server, file-server, math, PostgreSQL and Nginx. Math has no defined health check; all services with checks became healthy.
- Citizens administrator, Polis organizer and loopback-only API-key creation.
- Citizens assembly and Polis conversation creation through the statement-import API.
- Restart preserved both records.
- Full backup `backups-full/democracyroutes-20261209T154137Z` included a PostgreSQL dump and `compose.polis.yml`; checksum, database/file restoration and marker-removal checks passed for both applications. The backup is preserved outside the repository in the local `fullstack-backups` evidence directory.
- Public Polis sign-up and purge restrictions remain in the separate Nginx server block; PostgreSQL remains on an internal-only network.

The Polis wrapper now tolerates non-interactive shells when hiding the password, and all administration scripts honor `COMPOSE_ENV_FILES` where they read environment values.

Voting/math and Citizens result-snapshot ingestion were not repeated in this override regression. They were previously validated for the experimental full stack, except for the separately approved `p_test` correction, which is developed in its own Citizens branch and is not silently included here.

## Resource samples

One post-restore `docker stats --no-stream` sample:

- Standalone Citizens + Nginx: approximately 146 MiB, excluding the 12 MiB synthetic STT mock.
- Full stack: approximately 820 MiB across Citizens, Nginx, Polis server, math, file-server and PostgreSQL.
- Host reported approximately 9.2 GiB available RAM. Swap was already significantly used by unrelated host workloads.

These are single samples, not startup peaks, benchmarks or published requirements. Exact output is in `implementation-resources.txt`.

## Distribution limitations and release blockers

- The new UX commit was built from a local source path. It has not been pushed, independently reviewed or published as a public image. The default source reference is therefore not yet a verified public installation input.
- `public_distribution_ready` remains false. No public image, release, quick installer or production readiness is claimed.
- Fresh Debian 13 and Ubuntu 24.04 VPS acceptance, external HTTPS/certificate validation, physical Android/iOS recording, extended sessions and load testing remain pending.
- The external host-Nginx HTTPS example is provided but not acceptance-tested.
- Nextcloud commands remain documentation-verified only and were not executed on the X13.
- Final browser/build checks for the updated installation page are recorded separately with the website work.
