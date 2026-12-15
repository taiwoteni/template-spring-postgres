# The same commands as every repo built from repo-starter.

-include .env
export

.PHONY: help up down test lint format smoke bench seed run

help: ## List the commands
	@grep -E '^[a-z]+:.*## ' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*## "}; {printf "  make %-7s %s\n", $$1, $$2}'

up: ## Build the app, start app and Postgres, wait until healthy
	docker compose up -d --build --wait

down: ## Stop the stack (data is kept; `docker compose down -v` drops it)
	docker compose down

test: ## Unit and integration tests (Testcontainers), format, static analysis, coverage
	./mvnw -B verify

lint: ## Format check plus the Definition of Done check
	./mvnw -B -q spotless:check
	./scripts/check-dod.sh

format: ## Apply the formatter
	./mvnw -B -q spotless:apply

smoke: ## Start the full stack, call the API, stop it
	./scripts/smoke.sh

run: ## Run locally against a throwaway Postgres container
	./mvnw spring-boot:test-run

bench: ## Run the benchmark behind the README's number
	@echo "No benchmark yet. Add one and record the result in the README."

seed: ## Load demo data into the running stack
	docker compose exec -T db sh -c 'psql -v ON_ERROR_STOP=1 -U "$$POSTGRES_USER" -d "$$POSTGRES_DB"' < seed/seed.sql
