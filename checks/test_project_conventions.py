"""Conventions of btwl-data-dbt, checked on the manifest `dbt parse` writes (no warehouse).

Each check names the rule it holds the project to; a failure lists every node that breaks it.
"""

import re
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parents[1]

# Squads of the org service catalog (prizmatoo/.github service-catalog.schema.json).
CATALOG_TEAMS = {
    "Platform",
    "Order-to-Cash",
    "Procurement & Spend",
    "Warehouse Systems",
    "Quality",
    "Application Support",
}
LOGIN = re.compile(r"^[A-Za-z0-9-]+-prizmato$")
LAYER_MATERIALIZATIONS = {
    "staging": {"view"},
    "intermediate": {"view", "ephemeral"},
    "marts": {"table", "incremental"},
    "utilities": {"table"},
}
# Source tables that change too rarely for a freshness check, each with the reason in its YAML.
NO_FRESHNESS = {"source.btwl_data.ledgerline.cost_centres"}
EMAIL = re.compile(r"[A-Za-z0-9._%+-]+@([A-Za-z0-9.-]+\.[A-Za-z]{2,})")
URL_HOST = re.compile(r"https?://([A-Za-z0-9.-]+)")
# Real hosts the project may link to; every example host is on .invalid.
ALLOWED_HOSTS = {"github.com", "docs.getdbt.com", "prizmato.atlassian.net"}
# Generated or git-ignored directories the host check skips.
NOT_SOURCE = {
    "target",
    "dbt_packages",
    "logs",
    "reports",
    ".venv",
    ".pytest_cache",
    ".mypy_cache",
    ".ruff_cache",
    "__pycache__",
}


def layer(node: dict[str, Any]) -> str:
    return str(node["fqn"][1])


def test_every_model_and_column_has_a_description(models: list[dict[str, Any]]) -> None:
    missing = [m["name"] for m in models if not m["description"].strip()]
    missing += [
        f"{m['name']}.{c}"
        for m in models
        for c, col in m["columns"].items()
        if not col["description"].strip()
    ]
    assert missing == []


def test_every_model_documents_at_least_one_column(models: list[dict[str, Any]]) -> None:
    assert [m["name"] for m in models if not m["columns"]] == []


def test_every_model_has_an_owner_team_from_the_service_catalog(
    models: list[dict[str, Any]],
) -> None:
    wrong = [
        m["name"]
        for m in models
        if m["config"]["meta"].get("owner_team") not in CATALOG_TEAMS
        or not LOGIN.match(str(m["config"]["meta"].get("owner", "")))
    ]
    assert wrong == []


def test_models_are_materialized_as_their_layer_says(models: list[dict[str, Any]]) -> None:
    wrong = [
        f"{m['name']} ({m['config']['materialized']})"
        for m in models
        if m["config"]["materialized"] not in LAYER_MATERIALIZATIONS[layer(m)]
    ]
    assert wrong == []


def test_models_carry_their_layer_tag(models: list[dict[str, Any]]) -> None:
    assert [m["name"] for m in models if layer(m) not in m["tags"]] == []


def test_staging_models_read_exactly_one_source_and_no_models(
    models: list[dict[str, Any]],
) -> None:
    wrong = [
        m["name"]
        for m in models
        if layer(m) == "staging"
        and (len(m["sources"]) != 1 or m["refs"] or not m["name"].startswith("stg_"))
    ]
    assert wrong == []


def test_every_source_table_has_one_staging_model(
    manifest: dict[str, Any], models: list[dict[str, Any]]
) -> None:
    staged = {dep for m in models for dep in m["depends_on"]["nodes"] if layer(m) == "staging"}
    assert sorted(set(manifest["sources"]) - staged) == []


def test_marts_belong_to_a_group(models: list[dict[str, Any]]) -> None:
    assert [m["name"] for m in models if layer(m) == "marts" and not m["group"]] == []


def test_every_source_table_has_loaded_at_and_freshness(manifest: dict[str, Any]) -> None:
    wrong = []
    for uid, source in manifest["sources"].items():
        if not source["loaded_at_field"]:
            wrong.append(f"{uid}: no loaded_at_field")
        freshness = source["freshness"] or {}
        has_check = bool(freshness.get("warn_after", {}).get("count")) and bool(
            freshness.get("error_after", {}).get("count")
        )
        if has_check == (uid in NO_FRESHNESS):
            wrong.append(f"{uid}: freshness {'missing' if not has_check else 'not expected'}")
        if not source["description"].strip():
            wrong.append(f"{uid}: no description")
    assert wrong == []


def test_contact_data_is_tagged_and_never_leaves_raw(
    manifest: dict[str, Any], models: list[dict[str, Any]]
) -> None:
    pii_columns = {
        name
        for source in manifest["sources"].values()
        for name, col in source["columns"].items()
        if col["meta"].get("contains_pii")
    }
    untagged = [
        f"{uid}.{name}"
        for uid, source in manifest["sources"].items()
        for name, col in source["columns"].items()
        if col["meta"].get("contains_pii") and "pii" not in col["tags"]
    ]
    assert pii_columns, "the sources document their contact columns"
    assert untagged == []
    leaked = [f"{m['name']}.{c}" for m in models for c in m["columns"] if c in pii_columns]
    assert leaked == []


def test_no_seeds(manifest: dict[str, Any]) -> None:
    seeds = [n for n in manifest["nodes"].values() if n["resource_type"] == "seed"]
    assert seeds == []


def test_every_metric_and_semantic_model_is_described_and_owned(
    manifest: dict[str, Any],
) -> None:
    nodes = list(manifest["metrics"].values()) + list(manifest["semantic_models"].values())
    wrong = [
        n["unique_id"]
        for n in nodes
        if not n["description"].strip()
        or n["config"]["meta"].get("owner_team") not in CATALOG_TEAMS
    ]
    assert len(manifest["metrics"]) >= 3
    assert wrong == []


def test_the_semantic_layer_has_a_daily_time_spine(models: list[dict[str, Any]]) -> None:
    spines = [m for m in models if m.get("time_spine")]
    assert [s["time_spine"]["standard_granularity_column"] for s in spines] == ["date_day"]


def test_example_emails_and_hosts_are_on_invalid_domains() -> None:
    wrong = []
    for path in ROOT.rglob("*"):
        parts = set(path.relative_to(ROOT).parts)
        if parts & NOT_SOURCE or not path.is_file():
            continue
        if path.suffix not in {".yml", ".yaml", ".sql", ".md", ".toml", ".py", ".cfg"}:
            continue
        text = path.read_text(encoding="utf-8")
        for host in EMAIL.findall(text) + URL_HOST.findall(text):
            host = host.lower().rstrip(".")
            if host.endswith(".invalid") or host in ALLOWED_HOSTS:
                continue
            if host.endswith((".github.com", ".snowflakecomputing.com", ".getdbt.com")):
                continue
            wrong.append(f"{path.relative_to(ROOT)}: {host}")
    assert wrong == []
