"""Jinja context for sqlfluff's jinja templater (see .sqlfluff).

sqlfluff's dbt builtins return a placeholder string for every `var()`; the models loop over and do
arithmetic with some project vars, so `var` here reads the real values from dbt_project.yml.
"""

from pathlib import Path
from typing import Any

import yaml

_PROJECT = Path(__file__).resolve().parents[2] / "dbt_project.yml"
_VARS: dict[str, Any] = yaml.safe_load(_PROJECT.read_text())["vars"]


def var(name: str, default: Any = None) -> Any:
    return _VARS.get(name, default)
