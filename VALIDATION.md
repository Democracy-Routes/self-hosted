# Validation record

## Alpha 2 recovery distribution — 2026-12-18

Release identity:

- Application commit `2f08169e2f4bb159e1dbbf9dc8bc852ccb1068f6`, tag `v1.0.0-alpha.2`.
- Distribution version `0.3.0-alpha.3`, image `ghcr.io/democracy-routes/citizens:1.0.0-alpha.2`.
- Canonical CI run `50316491506` passed lint/tests, reproducible bundles, runtime startup and `info.xml` validation. Release run `50320167705` builds only AMD64 and does not move `latest`.

Application verification:

- Full standard suite: 1,500 Python tests and 682 frontend tests. Final focused verification: 80 relevant Python tests and 683 frontend tests.
- Seven final-image Chromium/Firefox checks passed for reload, accidental closure, missing chunks and revoked-session recovery.
- Interrupted provenance remains visible in organizer Files after local and server audio cleanup. Device-ID-only spoofing cannot rebind without valid original proof; completed recordings retain attribution.
- Host FFmpeg 8 Opus warnings were isolated from Citizens: container FFmpeg 7.1.6 decoded all candidate artifacts cleanly; no media architecture changed.

Distribution verification:

- Anonymous manifest and image pull matched `sha256:8fb1c6b787a68c4309f15226a276785b2386bbeed027f20f0089b08b5a5b036f`; image labels identify commit `2f08169` and `linux/amd64`.
- `docker compose config` passed with synthetic values. The default project contains only Citizens and Nginx; no Polis service was started.
- Isolated project `dr-alpha2-release` used a dedicated network, volume and loopback port `18084`. Published-image startup and health passed, administrator login worked, and `TEST Alpha 2 distribution health` was created through the real API.
- Clean shutdown completed. `standalone_restart_persistence` is not claimed for this release because restart persistence was not repeated.

Outstanding: independent Codex review, physical Android/iOS testing, fresh-VPS/HTTPS acceptance and full backup/restore acceptance remain incomplete. `public_distribution_ready` remains false. The overnight reliability campaign was not repeated.

## Public Alpha distribution release — 2026-12-17

Release preparation checks:

- Deployment-only subtree history contains five commits and no website source.
- Default Compose resolves exactly `citizens` and `proxy`, uses
  `ghcr.io/democracy-routes/citizens:1.0.0-alpha.1` and contains no Citizens build.
- `compose.source.yml` alone restores the developer source build. Shell syntax and
  `version.json` validation passed. Gitleaks found no secrets in the five-commit
  history or release worktree.
- Disposable local Compose project `dr-alpha-local-249` used a synthetic secret,
  unused subnet and persistent named volume. Startup, health, administrator
  creation, real login, synthetic assembly creation, restart persistence and clean
  shutdown passed. This used the locally built release image, not public-artifact
  proof.
- The distribution ZIP excludes `.git`, private environments and backup data.

Public anonymous manifest and image pull, public tagged-clone installation,
administrator onboarding, restart persistence and clean shutdown passed with an
empty Docker credential configuration. The pulled manifest is
`sha256:476c1205ce464de4246ce709263cc5544e6c09b99007284884aabd93822caf73`.
Website publication follows these checks. Fresh-VPS, public HTTPS, physical-device,
independent-review and full backup/restore acceptance remain outstanding.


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

## Public Alpha candidate — 2026-12-17

Candidate application commit: `29c66db24010d21b91c475232f5d32c8cde6589d`. This is a local, independently reviewable stabilization branch, not a published release. The runtime was first exercised at `70c8bd4`; documentation and one enqueue-guard correction followed. The final `29c66db` image was built, started, authenticated and used to retrieve the persisted assembly successfully.

Passed on an isolated Compose project (`dr-alpha-70c8bd4`, loopback port `18083`, dedicated subnet/volume):

- Local image build and healthy Citizens/Nginx startup using the canonical `compose.yml` with image overrides.
- The service account can read but cannot write `/app`, `start.sh` or `healthcheck.sh`; `/data` is writable. The image refuses the formerly published `CHANGE_ME…` secret at startup.
- Bootstrap administrator login and synthetic assembly creation through the real API.
- Container restart followed by login and retrieval of the same assembly.
- The default stack remains Citizens + Nginx only; Polis was not started.

Application regression evidence is preserved in the independent-review directory under `alpha-stabilization/`: 681 frontend tests passed, type checking passed, and targeted real FastAPI/SQLite/FFmpeg suites passed for recording completion, recovery, deletion, two-device redundancy, consent, import, account recovery, publication and provider recipients.

Not verified for this candidate:

- A fresh public-VPS installation, external HTTPS, physical Android/iOS behavior, long-session capacity, power loss, browser storage eviction or real participant use.
- Backup/restore was not rerun for this candidate because the disposable runtime lacked the literal private `.env` required by the scripts and the audit tool blocked creating credential files. This remains a release blocker until executed in an authorized disposable environment.
- Published versioned images and a public deployment-bundle URL do not exist. The source commit is local until separately pushed and reviewed.

`public_distribution_ready` remains `false`.
