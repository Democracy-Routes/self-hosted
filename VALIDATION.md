# Validation record

Local test project: `drstack20261209`, using only synthetic data, dedicated volumes, and loopback ports `18080` and `18192`. No Nextcloud runtime, production service, real assembly data, paid AI provider, or load test was used.

## Passed

- `docker compose config` with the canonical Compose file and private test environment.
- Remote immutable source builds for Citizens, Polis server and Polis file-server. Public math/PostgreSQL images tagged `1.5.0` were pulled successfully.
- Clean startup and health checks for Citizens, Polis server, file-server, PostgreSQL and Nginx. Math runs without a defined health check.
- Citizens administrator creation and login; Polis administrator creation through the loopback admin port; bridge API-key creation.
- Cross-service secret check: Citizens does not receive PostgreSQL/math passwords and Polis server does not receive `APP_SECRET`.
- Public Polis sign-up and `/api/v3/prune` return HTTP 403. `PRUNE_ENABLED=false` is forced.
- Synthetic Citizens audio: join, consent notice, recorder start, SHA-256-checked WebM chunk upload, completion, audio assembly, report progress and session ZIP export. Audio size was 10,407 bytes. Transcription was not configured and no external provider was called.
- Polis conversation creation through the Citizens import API, two seed statements, a participant-submitted statement, 17 recorded votes in the retained test conversation, and computed results with two opinion groups.
- Direct Polis `/api/v3/citizens/results/<id>` returns HTTP 200 with `calculation.status=ready`.
- Full-stack restart preserved accounts, assemblies, audio bytes, conversations, votes and opinion groups.
- Backup/restore round trip passed using `backups/democracyroutes-20261209T062344Z`: checksum verification, consistent SQLite snapshot, PostgreSQL dump/restore and file restoration. Post-backup marker assemblies/conversations disappeared after restore; original accounts, audio, votes and groups returned.
- Website production build: 56 static pages, five installation-page languages, canonical URLs and sitemap.
- Browser checks with Chromium/Playwright: full-YAML copy, command copy, downloads matching canonical bytes, keyboard access, YAML expansion, mobile width 390 px, reduced motion, no-JavaScript content, and no browser console errors.
- Temporary production Nginx checks: all five legacy multilingual URLs return 301, `/install/` returns 200, security headers are present, and downloadable Compose/env bytes match the canonical files.

## Deployment issues found and corrected during validation

- The math image resolves Maven dependencies at first startup. Its network was changed from internal-only to edge + internal backend, while PostgreSQL stayed internal-only.
- Nginx now resolves application container addresses at runtime, avoiding stale upstream IPs after container recreation.
- File-server health check uses `/index.html`; `/` intentionally returns 404.
- Polis `DOMAIN_OVERRIDE` uses the hostname without a port, fixing invalid local cookie domains.
- `MATH_ENV=prod` is explicitly set on both API and math services, aligning result reads and writes.
- Shared `.env` was removed from application containers; required variables are explicitly allow-listed to avoid cross-service secret exposure.

## Confirmed application blocker (not modified)

Citizens rejects real ready Polis results as `Polis returned an invalid results payload`. Polis returns `p_test` values greater than 1, including `2`, `2.449489742783178`, and `1.6666666666666667`. Citizens `_Representative.p_test` and `_ConsensusEntry.p_test` currently require values `<= 1`. Exact Pydantic validation errors were reproduced against the container's `ResultsPayload`. Direct Polis voting, math and result retrieval pass, but the Citizens ready-snapshot refresh remains blocked. Changing this application contract requires separate approval.

## Resource sample

During the synthetic voting/math scenario, `docker stats --no-stream` reported approximately: Citizens 248 MiB, Polis server 91 MiB, math 578 MiB, PostgreSQL 46 MiB, file-server 30 MiB and Nginx 13 MiB: about 1.0 GiB total. This is a single sample, not a startup peak, load-test result or published hardware requirement. See `standalone-resources-active.txt` in the local evidence directory.

## Still pending or not tested

- Fresh Debian 13 and Ubuntu 24.04 VPS acceptance, physical Android/iOS recording, external HTTPS/certificate validation, extended sessions and load testing.
- Public application images were unavailable at the checked tags. The bundle remains an experimental source build and `public_distribution_ready` remains false.
- Citizens transcription/analysis with a mock provider was not configured; audio assembly and report/export were tested without external AI.
- Nextcloud commands were checked against the existing documentation only and were not executed on the X13.
- The external host-Nginx HTTPS example is provided but not acceptance-tested.
