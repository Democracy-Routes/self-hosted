# Fresh-VPS acceptance checklist

Run this after local validation on newly provisioned AMD64 servers. Do not use the current production VPS.

## Environments

- [ ] Debian 13, clean supported installation.
- [ ] Ubuntu 24.04 LTS, clean supported installation.
- [ ] Record provider, instance size, kernel, Docker and Compose versions.
- [ ] Start with 4 GB RAM / 2 vCPU for the minimum engineering test; repeat at 8 GB / 4 vCPU if necessary.
- [ ] Record idle, startup, migration, transcription and report resource peaks. Measure optional Polis math separately.

## Standalone install and security

- [ ] Extract the exact versioned ZIP and verify its SHA-256.
- [ ] Copy `.env.example` to `.env`; generate a unique `APP_SECRET` and confirm no active `CHANGE_ME` remains.
- [ ] Confirm `COMPOSE_FILE=compose.yml` and validate `docker compose config` before startup.
- [ ] Build/pull the exact Democracy Routes source commit and images in `version.json`.
- [ ] Confirm only `citizens` and `proxy` start, with no Polis variables, containers, networks or volumes.
- [ ] Confirm every container becomes healthy and remains stable after reboot.
- [ ] Confirm only the intended proxy port is published and no database/admin port is public.
- [ ] Configure one subdomain and HTTPS; verify certificate renewal without changing unrelated proxy configuration.
- [ ] Confirm uploads through HTTPS accept valid audio chunks and reject oversized requests safely.

## Standalone user journeys with synthetic data

- [ ] Create the administrator and verify onboarding, sign-in, sign-out and session revocation.
- [ ] Create a one-discussion assembly at one table and verify invitations and explicit activation.
- [ ] Create a five-table assembly and a multi-round assembly; exercise every recording mode.
- [ ] Add tables and rounds during an assembly without disrupting active recorders.
- [ ] Record synthetic audio on physical Android and iOS devices over HTTPS.
- [ ] Exercise long sessions, refresh, offline/reconnection and device replacement.
- [ ] Process audio with a mocked or explicitly approved provider; consume no unapproved paid credits.
- [ ] Generate, review, edit, regenerate and export a report.
- [ ] Confirm all ordinary workflows remain functional with Polis unconfigured and unavailable.

## Optional Polis acceptance

- [ ] Enable `compose.polis.yml` with separate secrets and a second subdomain.
- [ ] Create separate Citizens and Polis administrators without shared credentials.
- [ ] Confirm PostgreSQL and file-server cannot be reached outside their Docker networks.
- [ ] Confirm public Polis registration and `/api/v3/prune` are rejected.
- [ ] Create a conversation, submit statements, vote and calculate opinion groups.
- [ ] Generate, review and export approved Citizens statements to Polis; verify ownership and key revocation.
- [ ] Add an opinion poll to an agenda and verify manual activation, voting links and QR codes.
- [ ] Verify advanced results ingestion with finite `p_test` values, including negative and greater-than-one values.

## Persistence and recovery

- [ ] Restart standalone and verify assemblies, files and accounts remain.
- [ ] Create a standalone backup, inspect permissions and verify it contains no Polis dump requirement.
- [ ] Restore standalone into disposable volumes and compare application records and files.
- [ ] Repeat restart, backup and restore with the optional Polis extension.
- [ ] Verify an off-host encrypted copy can be restored.
- [ ] Verify backup retention against the configured audio/transcript deletion policy.
- [ ] Rehearse an update and, where migrations are involved, a backup-based rollback.

## Release decision

- [ ] Record exact pass/fail/blocked evidence and commit hashes.
- [ ] Publish no readiness claim until public application image availability or supported source-build behavior is explicitly accepted.
- [ ] Obtain separate approval before deployment, release publication, image publication or production changes.
- [ ] Test the Citizens Nextcloud ExApp separately in an authorized Nextcloud environment; it is not covered by this standalone checklist.
