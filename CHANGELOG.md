# Changelog

All notable changes to this template are recorded here. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and the project uses [Semantic Versioning](https://semver.org/).

## [Unreleased]

### Fixed

- `init.sh` reads the owner and repository from a GitHub remote whose name contains a dot, instead of stopping with "OWNER is empty".

### Changed

- The README lists the projects built from this template.

## [0.1.0] - 2026-12-15

### Added

- Spring Boot 4.2 service on Java 25 with a sample items API, validation and problem-detail errors.
- PostgreSQL 18 with Flyway migrations; integration tests through Testcontainers.
- OpenAPI docs and Swagger UI, Actuator health and readiness probes, structured logs in Compose.
- Multi-stage Dockerfile with a layered jar on a non-root JRE image.
- Spotless, SpotBugs and JaCoCo, with a coverage summary in CI and a Compose smoke test.
- `init.sh` moves the sample code to the project's package and renames the Maven artifact.
- Everything from repo-starter v0.1.0.
