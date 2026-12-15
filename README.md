# template-spring-postgres

[![CI](https://github.com/taiwoteni/template-spring-postgres/actions/workflows/ci.yml/badge.svg)](https://github.com/taiwoteni/template-spring-postgres/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

A Spring Boot and PostgreSQL service template, built on [repo-starter](https://github.com/taiwoteni/repo-starter). It starts with a small working API, a Flyway migration, integration tests against a real Postgres, OpenAPI docs, a formatter, static analysis and coverage, all checked in CI.

## Use it

```sh
gh repo create my-service --template taiwoteni/template-spring-postgres --public --clone
cd my-service
./scripts/init.sh     # name, description, owner, Maven groupId and Java package; deletes itself
pre-commit install
make test             # needs JDK 25 and Docker
make up               # app and Postgres in Compose, at http://localhost:8080
```

`init.sh` moves the sample code from `dev.starter.service` to your package (default `io.github.<owner>.<repo>`), renames the Maven artifact, and fills in the README and licence.

## What's inside

Everything in repo-starter, plus:

| Piece | Details |
| --- | --- |
| Service | Spring Boot 4.2, Java 25, virtual threads, `JdbcClient` |
| Sample API | `GET/POST /api/items`, `GET /api/items/{id}`, validation errors as RFC 9457 problem details |
| Database | PostgreSQL 18 with Flyway migrations in `src/main/resources/db/migration` |
| Tests | Integration tests against a real Postgres through Testcontainers |
| API docs | OpenAPI at `/v3/api-docs`, Swagger UI at `/docs` |
| Operations | Actuator health and readiness probes, structured JSON logs in Compose |
| Container | Multi-stage Dockerfile, layered jar, non-root JRE image |
| Quality | Spotless (Palantir Java Format), SpotBugs, JaCoCo coverage summary in CI |

## Commands

| Command | What it does |
| --- | --- |
| `make up` / `make down` | Build and start app and Postgres, waiting for health checks / stop them |
| `make test` | `./mvnw verify`: tests, format check, static analysis, coverage report |
| `make run` | Run the app locally against a throwaway Postgres container |
| `make lint` / `make format` | Check or apply formatting, plus the Definition of Done check |
| `make smoke` | Full stack in Compose, call the API, tear down |
| `make seed` / `make bench` | Load demo data / placeholder for the benchmark |

## CI

Three jobs on every push: a gitleaks scan of the full history; build and test, with the coverage figure in the run summary and the report as an artifact; and a Compose smoke test of the built image.

## Pinned versions

Checked against each project's latest release on 15 Dec 2026.

| Tool | Version |
| --- | --- |
| Spring Boot | 4.2.0 |
| Java (Temurin) | 25.0.5 |
| Maven (wrapper) | 3.10.2 |
| PostgreSQL | 18.7 (19.0 is days old; move up once Flyway supports it) |
| springdoc-openapi | 3.3.0 |
| Spotless / Palantir Java Format | 3.12.0 / 2.102.0 |
| SpotBugs plugin | 4.10.5.0 |
| JaCoCo | 0.8.16 |

Dependabot proposes Maven, Actions and image updates weekly. It leaves major upgrades of Java and Postgres to be done by hand.

## Built from it

- [ledger-escrow](https://github.com/taiwoteni/ledger-escrow): a double-entry ledger and escrow state machine, with idempotent writes and nightly reconciliation.
- [policy-engine](https://github.com/taiwoteni/policy-engine): multi-tenant authorization with policies as data and a tamper-evident audit log.

## Licence

[MIT](LICENSE)
