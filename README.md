# prizmatoo/btwl-data-dbt

Analytics for Beyond the Wall Logistics (BTWL) on Snowflake: the dbt project that turns the tables
landed from the BTWL services into staging views, domain marts (finance, operations, procurement)
and the semantic layer (semantic models and metrics) on top of them. dbt Cloud runs it; this
repository is what its project points at.

- **Owners:** Venkat (`@venkat-prizmato`, Order-to-Cash, lead), Krunal (`@krunal-prizmato`,
  Order-to-Cash, backup)
- **Jira:** project `BTWL`, component `btwl-data-dbt`
- **Confluence:** space `BTWL`, page "Service catalog"

## Run it locally

Python 3.12 (`.python-version`) and uv. Nothing below connects to Snowflake: `make parse` uses the
placeholder profile in `ci/`.

```bash
make setup   # uv sync --frozen: dbt-core 1.12, dbt-snowflake 1.12, sqlfluff, pytest
make ci      # lint, typecheck, parse, test
```

| target           | what it does                                                                 |
| ---------------- | ---------------------------------------------------------------------------- |
| `make lint`      | `sqlfluff lint` on models and tests (jinja templater), `ruff` on `checks/`   |
| `make typecheck` | `mypy` (strict) over `checks/`                                               |
| `make parse`     | `dbt parse`, every warning an error (one exception, see the Makefile): project, tests and semantic layer; writes the manifest |
| `make test`      | `make parse`, then the convention checks in `checks/`; JUnit to `reports/junit.xml` |
| `make build`     | nothing to build without a warehouse: the manifest is the artefact           |
| `make ci`        | installs if `.venv/` is missing, then all of the above                        |

**Against Snowflake.** Copy `profiles.example.yml` to `~/.dbt/profiles.yml`, set the variables it
lists (`.env.example` has the names; key-pair authentication, no passwords), then
`uv run dbt build --select <model>+` in your dev schema (`DBT_SCHEMA`). Custom schemas are
suffixes of your schema outside prod (`macros/generate_schema_name.sql`), so a dev build never
writes to `FINANCE`, `OPERATIONS` or `PROCUREMENT`.

## Layout

| folder                    | materialized | what                                                                 |
| ------------------------- | ------------ | -------------------------------------------------------------------- |
| `models/staging/<source>` | view         | one model per source table: renamed, typed, minor units to major, no contact data |
| `models/intermediate`     | view         | FX to the reporting currency, credits per invoice, fulfilment timing, stock flags, spend |
| `models/marts/finance`    | table        | `fct_invoices`, `fct_credit_memos`, `revenue_by_day`, `invoice_ageing` |
| `models/marts/operations` | table, incremental | `fct_order_fulfilment`, `fct_inventory_stock_health`, `dim_warehouses`, `dim_skus` |
| `models/marts/procurement`| table        | `fct_requisitions`, `spend_by_approval_band`                          |
| `models/utilities`        | table        | `metricflow_time_spine`, the daily time spine                         |
| `tests/`                  |              | singular tests, and the generic test `not_negative` in `tests/generic/` |
| `checks/`                 |              | pytest checks of the project's conventions, run on the manifest       |

Every model and column has a description. Owners are in `meta` (`owner_team`, `owner`) per folder
in `dbt_project.yml`, from the service catalog: Order-to-Cash for orders and finance, Warehouse
Systems for inventory, Procurement & Spend for procurement. Marts belong to the dbt groups
`finance`, `operations` and `procurement`.

## Sources

The loader lands each service's tables in the `RAW` database, one schema per service, and stamps
`_loaded_at`. Freshness is checked on every source (`dbt source freshness`).

| source                   | catalog entry            | tables                                              | freshness (warn / error) |
| ------------------------ | ------------------------ | --------------------------------------------------- | ------------------------ |
| `btwl_order_service`     | `btwl-order-service`     | `orders`, `order_lines`, `quotes`                    | 6 h / 24 h               |
| `btwl_inventory_service` | `btwl-inventory-service` | `warehouses`, `skus`, `stock_levels`, `reservations` | 6 h / 24 h (snapshots 26 h / 48 h) |
| `btwl_billing_service`   | `btwl-billing-service`   | `invoices`, `credit_memos`                           | 6 h / 24 h               |
| `btwl_procurement_api`   | `btwl-procurement-api`   | `requisitions`, `purchase_orders`                    | 6 h / 24 h               |
| `ravenpost`              | Ravenpost (external)     | `rate_cards`, `pricing_zones`                        | 8 d / 15 d (weekly refresh) |
| `ledgerline`             | Ledgerline (external)    | `fx_rates`, `cost_centres`                           | 30 h / 72 h; cost centres not checked |

**Contact data.** Columns that hold contact or employee data (`ship_to_contact_email`,
`billing_contact_email`, `requested_by_user_id`) are documented on the source with
`meta: {contains_pii: true}` and the tag `pii`, and are never selected into staging or marts
(`checks/` fails if one is). There are no seeds. Example e-mails and hosts use `.invalid`.

## Semantic layer

Semantic models on the marts, MetricFlow YAML next to each domain's models
(`_<domain>__semantic.yml`), and the daily time spine `metricflow_time_spine`. All amounts are in
the reporting currency (`var reporting_currency`, EUR).

| metric                      | type       | what                                                      |
| --------------------------- | ---------- | --------------------------------------------------------- |
| `revenue`                   | simple     | invoiced revenue before tax, void invoices left out        |
| `credited_revenue`          | simple     | approved credit memos before tax, on the approval day      |
| `net_revenue`               | derived    | `revenue - credited_revenue`                               |
| `revenue_mtd`               | cumulative | revenue month to date                                      |
| `invoice_count`             | simple     | invoices issued                                            |
| `orders_placed`             | simple     | confirmed orders, on the order day                         |
| `shipped_orders`            | simple     | orders shipped, on the ship day                            |
| `on_time_shipments`         | simple     | orders shipped by the promised ship date                   |
| `on_time_shipment_rate`     | ratio      | `on_time_shipments / shipped_orders`                       |
| `stock_out_count`           | simple     | positions with nothing available, last day of the period   |
| `below_reorder_point_count` | simple     | positions at or under their reorder point, last day        |
| `procurement_spend`         | simple     | amount on purchase orders                                  |
| `requisitions_submitted`    | simple     | requisitions submitted for approval                        |

Exposures: `btwl_console_order_dashboard` (btwl-console order dashboard) and
`finance_month_end_pack`.

## CI

`.github/workflows/ci.yml` calls the org's `ci-python.yml@main` (`make setup`, `make ci`, JUnit
for the Xray import) with `coverage-floor: 0`: SQL has no line coverage, so `dbt parse` and the
convention checks are the gate. `.github/workflows/pr.yml` runs `pr-check.yml` and `gitleaks.yml`;
`.gitleaks.toml` allows only `uv.lock`'s package hashes. The PR template is the org default.

dbt Cloud jobs (`dbt build`, `dbt source freshness`, `dbt docs generate`) run against Snowflake;
see `SETUP.md`.
