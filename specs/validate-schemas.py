#!/usr/bin/env python3
"""Valida os schemas de specs/ contra o meta-schema JSON Schema 2020-12.

Também valida o exemplo canônico de `examples/<spec>.example.json`, para
que o schema seja exercitado e não apenas parseado. Sem `jsonschema`,
avisa e sai 0; com `--strict`, ausência do validador é erro.
"""
from __future__ import annotations

import json
import sys
from pathlib import Path

try:
    from jsonschema.validators import validator_for
except ImportError:  # pragma: no cover - depende do ambiente
    print(
        "aviso: jsonschema ausente; meta-schema não validado (instale `jsonschema` para o check completo)",
        file=sys.stderr,
    )
    raise SystemExit(2 if "--strict" in sys.argv else 0)

ROOT = Path(__file__).resolve().parent
EXAMPLES = ROOT / "examples"


def main() -> int:
    failures = 0
    schemas = sorted(ROOT.glob("*.schema.json"))
    if not schemas:
        print("FALHA: nenhum schema em specs/", file=sys.stderr)
        return 1
    for schema_path in schemas:
        name = schema_path.name.removesuffix(".schema.json")
        try:
            schema = json.loads(schema_path.read_text(encoding="utf-8"))
            cls = validator_for(schema)
            cls.check_schema(schema)
        except Exception as exc:  # noqa: BLE001 - relatório de validação
            print(f"FALHA meta {schema_path.name}: {exc}", file=sys.stderr)
            failures += 1
            continue
        print(f"ok meta     {schema_path.name} ({cls.META_SCHEMA.get('$id', '?')})")
        example_path = EXAMPLES / f"{name}.example.json"
        if not example_path.is_file():
            print(
                f"aviso: sem exemplo para {schema_path.name} em {example_path.relative_to(ROOT)}",
                file=sys.stderr,
            )
            continue
        try:
            example = json.loads(example_path.read_text(encoding="utf-8"))
            cls(schema, format_checker=cls.FORMAT_CHECKER).validate(example)
        except Exception as exc:  # noqa: BLE001 - relatório de validação
            print(f"FALHA exemplo {schema_path.name}: {exc}", file=sys.stderr)
            failures += 1
            continue
        print(f"ok exemplo  {schema_path.name} ({example_path.name})")
    if failures:
        print(f"{failures} falha(s).", file=sys.stderr)
        return 1
    print("OK: schemas válidos.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
