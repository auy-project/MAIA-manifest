#!/usr/bin/env python3
"""Valida o gate-report do exemplo contra specs/gate-report.schema.json."""
from __future__ import annotations

import json
import sys
from pathlib import Path

try:
    from jsonschema.validators import validator_for
except ImportError:  # pragma: no cover - depende do ambiente
    print("aviso: jsonschema ausente; relatório não validado", file=sys.stderr)
    raise SystemExit(0)

ROOT = Path(__file__).resolve().parents[4]
schema = json.loads((ROOT / "specs" / "gate-report.schema.json").read_text(encoding="utf-8"))
report = json.load(sys.stdin)
cls = validator_for(schema)
cls.check_schema(schema)
errors = sorted(cls(schema).iter_errors(report), key=lambda e: list(e.absolute_path))
if errors:
    for error in errors[:5]:
        where = "/".join(map(str, error.absolute_path)) or "<root>"
        print(f"FALHA {where}: {error.message}", file=sys.stderr)
    raise SystemExit(1)
print("gate-report: conforme", file=sys.stderr)
