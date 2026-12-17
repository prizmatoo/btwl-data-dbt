"""Fixtures for the project convention checks: the manifest `dbt parse` writes."""

import json
from pathlib import Path
from typing import Any

import pytest

ROOT = Path(__file__).resolve().parents[1]
MANIFEST = ROOT / "target" / "manifest.json"


@pytest.fixture(scope="session")
def manifest() -> dict[str, Any]:
    if not MANIFEST.exists():
        pytest.fail("target/manifest.json is missing: run `make parse` first (make test does)")
    data: dict[str, Any] = json.loads(MANIFEST.read_text())
    return data


@pytest.fixture(scope="session")
def models(manifest: dict[str, Any]) -> list[dict[str, Any]]:
    return [
        node
        for node in manifest["nodes"].values()
        if node["resource_type"] == "model" and node["package_name"] == "btwl_data"
    ]
