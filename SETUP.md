# Setting up btwl-data-dbt

One-time steps to publish this project and wire it to dbt Cloud. Run the commands from this folder.

1. **Create the private repo and push.** Check it first: `make setup && make ci` must pass.

   ```bash
   cd ~/Desktop/btwl-data-dbt
   git init -b main
   git add .
   git status --short        # no profiles.yml, .env, *.p8, target/ or .venv/ in the list
   git commit -m "Add the BTWL dbt project: sources, staging, marts, tests, semantic layer"
   gh repo create prizmatoo/btwl-data-dbt --private --source . --remote origin --push
   ```

   If you create the repo in the GitHub UI instead (private, no README, no .gitignore), push with:

   ```bash
   git remote add origin git@github.com:prizmatoo/btwl-data-dbt.git
   git push -u origin main
   ```

   Optional, write access for `rushikesh-arionix`:

   ```bash
   gh api -X PUT repos/prizmatoo/btwl-data-dbt/collaborators/rushikesh-arionix -f permission=push
   ```

   The workflows call `prizmatoo/.github`'s reusable workflows; if the first run says it cannot
   read them, allow access from org repositories in `prizmatoo/.github` → Settings → Actions →
   Access.

2. **Add the repo to the service catalog** with a PR to `prizmatoo/.github` (branch `BTWL-<n>`,
   title `[BTWL-<n>] Add btwl-data-dbt to the service catalog`). Append this entry to `repos:` in
   `service-catalog.yaml`. It is validated against `service-catalog.schema.json` (no errors), and
   everything it consumes by name is produced by another entry:

   ```yaml
     - name: btwl-data-dbt
       description: 'Analytics on Snowflake: dbt staging, intermediate and domain marts, tests, semantic models and metrics (revenue, on-time shipment rate, stock-outs, procurement spend) built from the tables landed from the services'
       owner_team: Order-to-Cash
       primary: venkat-prizmato
       backup: krunal-prizmato
       jira_component: btwl-data-dbt
       confluence_space: BTWL
       confluence_page: Service catalog
       language: SQL (dbt-core 1.12, Snowflake), Python 3.12 (pytest)
       paths: [models/**, macros/**, tests/**, checks/**, ci/**, dbt_project.yml, profiles.example.yml]
       produces: []
       consumes:
         - { kind: api, name: btwl-order-service } # orders, order lines, quotes, landed hourly to RAW
         - { kind: api, name: btwl-inventory-service } # warehouses, SKUs, stock snapshots, reservations
         - { kind: api, name: btwl-billing-service } # invoices, credit memos
         - { kind: api, name: btwl-procurement-api } # requisitions, purchase orders
         - { kind: external, name: Ravenpost } # weekly rate-card refresh: rate cards, pricing zones
         - { kind: external, name: Ledgerline } # FX rates file, cost centres
         - { kind: external, name: Snowflake }
         - { kind: external, name: dbt Cloud }
   ```

   In that repo, `make catalog` and `make test` must pass (`make test` fails while an org repo has
   no entry, so open this PR right after step 1). Update the ENG page "Service catalog v2" too.

3. **Optional: Jira and Confluence.** In Jira project `BTWL`, add the component `btwl-data-dbt`
   (lead `venkat-prizmato`'s Jira user). In Confluence space `BTWL`, add the repo to the page
   "Service catalog" (or a child page "Analytics: btwl-data-dbt" linking the README).

4. **Later, when a dbt Cloud account exists.**
   1. Create the project `btwl-data-dbt`, connection **Snowflake** (key-pair authentication), and
      connect the repository `prizmatoo/btwl-data-dbt` through the dbt Cloud GitHub app.
   2. Create a **deployment environment** `Production` (type production): dbt version **1.12**,
      not the Latest release track (the project requires `>=1.12.0,<2.0.0`, and dbt 1.12
      says dbt v2 is now the default for new installations; Arionix's connector reads manifest
      v10 to v12, which 1.12 writes), target name
      `prod` (the custom-schema macro reads it), database `ANALYTICS`, schema `analytics`, role `TRANSFORMER`, warehouse
      `TRANSFORMING_M`, deployment credentials: a Snowflake service user with its private key.
   3. Create the jobs (times in UTC):

      | job                      | trigger                  | commands                                                    |
      | ------------------------ | ------------------------ | ----------------------------------------------------------- |
      | `btwl - nightly build`   | cron `0 4 * * *`         | `dbt source freshness`, `dbt build`; tick "Generate docs on run" (`dbt docs generate`) |
      | `btwl - hourly freshness`| cron `15 * * * *`        | `dbt source freshness`                                      |
      | `btwl - weekly full refresh` | cron `0 5 * * 0`     | `dbt build --full-refresh --select fct_inventory_stock_health+` |
      | `btwl - CI`              | pull requests (CI job), defer to Production | `dbt build --select state:modified+`         |

   4. Give Arionix's dbt connector a **service token** (Account settings → API tokens → Service
      tokens), named `arionix-connector`, with the permission set **Job Viewer** on project
      `btwl-data-dbt`. Not **Metadata Only**: dbt's permission table gives Metadata Only no access
      to projects, jobs or runs. Hand the token over through the secret manager, never in a
      ticket or chat.

5. **Tell the AEH session when done**, so the dbt Cloud mirror's `btwl` world is built from this
   project:
   - the repo URL: `https://github.com/prizmatoo/btwl-data-dbt`
   - the commit SHA on `main`: `git rev-parse HEAD`
   - later, once step 4 is done: the dbt Cloud account ID, project ID, environment ID and the job
     IDs (no tokens).
