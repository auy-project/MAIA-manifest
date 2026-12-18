#!/usr/bin/env python3
"""name-check: o token canônico aparece em todos os artefatos declarados.

Regra: manifesto/04-contrato-e-cli.md §1.1. O token é comparado sem
separador fixo: kebab, snake, dot, camel e Pascal coincidem. Não é
prefixo de palavra: `lat` não casa `latencia`.
"""
from __future__ import annotations

import argparse
import json
import re
import sys
import tempfile
from pathlib import Path

DEFAULT_REQUIRED = "contract,use_case,test,error,adr"


def token_regex(token: str) -> re.Pattern[str]:
    chunks = re.findall(r"[A-Za-z0-9]+", token)
    if not chunks:
        raise ValueError("token vazio")
    return re.compile(r"[-_. ]?".join(re.escape(c) for c in chunks), re.IGNORECASE)


def check(
    token: str, artifacts: dict[str, str], required: list[str]
) -> tuple[bool, list[dict[str, object]]]:
    pattern = token_regex(token)
    rows: list[dict[str, object]] = []
    ok = True

    def visit(role: str, path: str | None) -> None:
        nonlocal ok
        if path is None:
            rows.append({"role": role, "path": None, "state": "missing_role"})
            ok = False
            return
        p = Path(path)
        if not p.is_file():
            rows.append({"role": role, "path": str(p), "state": "missing_file"})
            ok = False
            return
        text = p.read_text(encoding="utf-8", errors="replace")
        if pattern.search(text):
            rows.append({"role": role, "path": str(p), "state": "ok"})
        else:
            rows.append({"role": role, "path": str(p), "state": "missing_token"})
            ok = False

    for role in required:
        visit(role, artifacts.get(role))
    for role, path in artifacts.items():
        if role not in required:
            visit(role, path)
    return ok, rows


def self_test() -> int:
    with tempfile.TemporaryDirectory() as tmp:
        root = Path(tmp)
        texts = {
            "contract": "CancelInvoice contract",
            "use_case": "fn cancel_invoice()",
            "test": "cancel-invoice rejects",
            "error": "// cancel-invoice: AlreadyCancelled",
            "adr": "ADR cancelInvoice",
        }
        good: dict[str, str] = {}
        for role, text in texts.items():
            p = root / f"good-{role}.md"
            p.write_text(text, encoding="utf-8")
            good[role] = str(p)
        ok, rows = check("cancel-invoice", good, DEFAULT_REQUIRED.split(","))
        if not ok:
            print(f"autoteste: caso bom falhou: {rows}", file=sys.stderr)
            return 1
        bad = dict(good)
        p = root / "bad-adr.md"
        p.write_text("ADR sem token", encoding="utf-8")
        bad["adr"] = str(p)
        ok, rows = check("cancel-invoice", bad, DEFAULT_REQUIRED.split(","))
        if ok:
            print(f"autoteste: caso ruim passou: {rows}", file=sys.stderr)
            return 1
    print("name-check: autoteste ok")
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(description="Verifica rastreabilidade do token canônico.")
    parser.add_argument("--token", help="token canônico, em qualquer separador")
    parser.add_argument("--require", default=DEFAULT_REQUIRED, help="papéis obrigatórios, por vírgula")
    parser.add_argument("--json", action="store_true", help="envelope JSON em stdout")
    parser.add_argument("--self-test", action="store_true", help="testa o próprio verificador")
    parser.add_argument("artifacts", nargs="*", metavar="PAPEL=CAMINHO")
    args = parser.parse_args()

    if args.self_test:
        return self_test()
    if not args.token:
        parser.error("--token é obrigatório fora de --self-test")
    if not args.artifacts:
        parser.error("declare ao menos um PAPEL=CAMINHO")

    artifacts: dict[str, str] = {}
    for item in args.artifacts:
        role, sep, path = item.partition("=")
        if not sep or not role or not path:
            parser.error(f"artefato inválido: {item!r}; use PAPEL=CAMINHO")
        if role in artifacts:
            parser.error(f"papel repetido: {role}")
        artifacts[role] = path

    required = [r.strip() for r in args.require.split(",") if r.strip()]
    ok, rows = check(args.token, artifacts, required)

    if args.json:
        envelope = {
            "success": ok,
            "command": "name-check",
            "data": {"token": args.token, "required": required, "artifacts": rows},
            "error": None if ok else {"code": "name.missing", "message": "token ausente em artefato obrigatório"},
            "warnings": [],
        }
        print(json.dumps(envelope, ensure_ascii=False))
    else:
        print(f"name-check: {args.token}")
        for row in rows:
            print(f"  {row['state']:<12} {row['role']:<10} {row['path']}")
    return 0 if ok else 2


if __name__ == "__main__":
    raise SystemExit(main())
