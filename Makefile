# Same gate targets as every BTWL repo (Engineering standards §2), for a dbt project: nothing here
# connects to Snowflake. `make parse` uses the placeholder profile in ci/; runs against the
# warehouse use your own profile (profiles.example.yml) or dbt Cloud.
.PHONY: setup lint typecheck parse test build ci clean

export DBT_SEND_ANONYMOUS_USAGE_STATS := false
DBT := uv run dbt
CI_PROFILE := --profiles-dir ci --target ci
# Every warning is an error except MFConverterIssue: dbt 1.12 raises it for any cumulative metric
# (revenue_mtd) because its OSI export (target/osi_document.json) cannot carry the cumulative
# window. It is about that export, not about this project's YAML.
WARN_ERROR := --warn-error-options '{"error": "all", "warn": ["MFConverterIssue"]}'

setup:
	uv sync --frozen

# sqlfluff (jinja templater with dbt builtins, .sqlfluff) on models and tests; ruff on the checks.
lint:
	uv run sqlfluff lint models tests
	uv run ruff check .
	uv run ruff format --check .

typecheck:
	uv run mypy

# Parses the project and validates the semantic layer; writes target/manifest.json. Fails on any
# deprecation or warning (see WARN_ERROR).
parse:
	$(DBT) parse $(CI_PROFILE) $(WARN_ERROR)

# Convention checks over the manifest; JUnit XML to reports/junit.xml.
test: parse
	uv run pytest

# Nothing to build without a warehouse: the build artefact is the manifest (dbt build runs in
# dbt Cloud).
build: parse
	@echo "manifest: target/manifest.json"

ci:
	@test -d .venv || uv sync --frozen
	$(MAKE) lint typecheck test build

clean:
	rm -rf target dbt_packages logs reports
