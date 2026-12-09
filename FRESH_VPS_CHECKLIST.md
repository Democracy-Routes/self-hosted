# Fresh-VPS acceptance checklist

Run this after local validation, on a newly provisioned AMD64 server. Do not use the current production VPS.

## Environments

- [ ] Debian 13, clean supported installation.
- [ ] Ubuntu 24.04 LTS, clean supported installation.
- [ ] Record provider, instance size, kernel, Docker and Compose versions.
- [ ] Start with 4 GB RAM / 2 vCPU for the minimum engineering test; repeat at 8 GB / 4 vCPU if necessary.
- [ ] Record idle, startup, migration, transcription, report and Polis math resource peaks separately.

## Install and security

- [ ] Extract the exact versioned ZIP and verify its SHA-256.
- [ ] Copy `.env.example` to `.env`; generate unique secrets and confirm no `CHANGE_ME` remains.
- [ ] Validate `docker compose config` before startup.
- [ ] Build/pull the exact source commits and images in `version.json`.
- [ ] Confirm every container becomes healthy and remains stable after reboot.
- [ ] Confirm only the intended proxy and loopback admin ports are published.
- [ ] Confirm PostgreSQL and file-server cannot be reached from outside their Docker network.
- [ ] Confirm public Polis registration and `/api/v3/prune` are rejected.
- [ ] Confirm Citizens uploads through HTTPS accept valid audio chunks and reject oversized requests safely.
- [ ] Configure DNS and certificates; verify renewal without changing unrelated proxy configuration.

## User journeys with synthetic data

- [ ] Create Citizens and Polis administrators without shared credentials.
- [ ] Sign in, sign out, reset/revoke sessions and verify organizer authorization boundaries.
- [ ] Create an assembly, tables and participant QR access.
- [ ] Record synthetic audio on physical Android and iOS devices over HTTPS.
- [ ] Exercise refresh, offline/reconnection and device replacement.
- [ ] Process audio with a mocked or explicitly approved provider; consume no unapproved paid credits.
- [ ] Generate, review, edit, regenerate and export a report.
- [ ] Create a Polis conversation, submit statements, vote and calculate opinion groups.
- [ ] Send approved Citizens statements to Polis and retrieve voting/results data.
- [ ] Confirm conversation ownership and key revocation behavior.

## Persistence and recovery

- [ ] Restart the stack and verify all synthetic assemblies, files, accounts, conversations and votes remain.
- [ ] Create a backup, inspect its permissions and verify checksums.
- [ ] Restore into disposable volumes and compare application records and files.
- [ ] Verify an off-host encrypted copy can be restored.
- [ ] Verify retention behavior against the configured audio/transcript deletion policy.
- [ ] Rehearse an update and, where migrations are involved, a backup-based rollback.

## Release decision

- [ ] Record exact pass/fail/blocked evidence and commit hashes.
- [ ] Publish no readiness claim until public application image availability or supported source-build behavior is explicitly accepted.
- [ ] Obtain separate approval before deployment, release publication, image publication or production changes.
- [ ] Test the Citizens Nextcloud ExApp separately in an authorized Nextcloud environment; it is not covered by this standalone checklist.
