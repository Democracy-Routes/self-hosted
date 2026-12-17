# Components and licensing

## Citizens

- Repository: https://github.com/Democracy-Routes/citizens
- Version: `1.0.0-alpha.1`
- Image: `ghcr.io/democracy-routes/citizens:1.0.0-alpha.1`
- Architecture in this release: `linux/amd64`
- License: AGPL-3.0-or-later
- Runtime: FastAPI/Python, SQLite and committed frontend bundles

The application source is not duplicated in this distribution repository.
`compose.source.yml` references the canonical repository for deliberate developer
builds.

## Nginx

- Image: `nginx:1.27-alpine`
- Purpose: loopback HTTP proxy and health checks; public HTTPS is terminated by
  the operator's external reverse proxy
- License: BSD 2-Clause, with third-party components documented in the image

## Optional Polis components

- Repository: https://github.com/Democracy-Routes/polisorbis
- Base: PolisOrbis 1.5.0 with Democracy Routes integrations
- Source commit used by the optional override:
  `b9d34aec3dd4d553d44ccce5cfba7abd8a3dca00`
- License: AGPL-3.0, preserving Polis and PolisOrbis lineage and notices
- Components: Node/TypeScript server, Clojure math service, file server and
  PostgreSQL

The optional `4469ae7` Underscore update is documented but excluded pending
compatibility validation. No Polis containers or volumes are created by the
default installation.

## Distribution files

Compose files, scripts, configuration templates and original Democracy Routes
documentation in this repository are distributed under AGPL-3.0-or-later; see
`LICENSE`. Third-party component licenses remain with those components.
