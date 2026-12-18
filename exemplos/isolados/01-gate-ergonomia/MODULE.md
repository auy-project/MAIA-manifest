---
id: gate-ergonomia
token: gate
name: Gate de cancelamento com superfície ergonômica
owner: auy-maia
adoption: system
summary: Decide cancelamento de nota com núcleo Rust verificado em Verus e superfície CLI/JSON ergonômica.
public:
  contracts: [CancelRequest, Invoice, Verdict, GateFailure, GateReport]
  events: []
data:
  tables: []
  migrations: null
commands:
  test: ./run.sh test
  verify: ./run.sh verify
  context: ./run.sh ctx
read_first: [MODULE.md, core/src/lib.rs, cli/src/main.rs, boundary-contract.json, README.md]
invariants:
  - id: gate.no-false-pass
    rule: "Pass implica nota existente, não cancelada, versão atual, ator autorizado e motivo válido."
    test: core/src/lib.rs::cancel_gate
    oracle: derived
    counterexample: cli self-test: cancel_twice_must_fail
  - id: gate.no-overflow
    rule: "Versão máxima é recusada; o plano nunca calcula version + 1 acima de u64::MAX."
    test: core/src/lib.rs::cancel_gate
    oracle: derived
    counterexample: cli self-test: cancel_exhausted_must_fail
  - id: gate.cancelled-priority
    rule: "Nota já cancelada é recusada com invoice.already_cancelled antes de qualquer outra checagem."
    test: core/src/lib.rs::lemma_cancelled_never_passes
    oracle: derived
    counterexample: cli self-test: cancel_twice_must_fail
  - id: gate.spec-matches-exec
    rule: "A execução refina gate_spec: mesmo veredito para toda entrada."
    test: core/src/lib.rs::cancel_gate
    oracle: derived
    counterexample: cli self-test: cancel_stale_must_fail
---

# Gate de cancelamento com superfície ergonômica

## Como mudar

- Nova regra de recusa: acrescente o caso em `gate_spec`, no `match` executável e no `self-test`; o contraexemplo deve falhar pelo motivo certo.
- Novo campo do contrato: atualize `CancelRequest`, `boundary-contract.json` e o teto em `README.md`.
- Novo meio de superfície: projete a mesma operação; não crie modo paralelo.
- Novo gate de relatório: entre com dono, versão, contraexemplo e `not_proven`; nunca afrouxe no diff que precisa dele.

## Não fazer

- Não mover a regra para o CLI: o CLI formata e traduz; não decide.
- Não usar `new`, `resolve`, relógio ou id direto no núcleo: o núcleo é puro.
- Não tratar `waived` ou `not_verified` como verde.
- Não representar estado só por cor, ícone ou posição.
- Não prometer universalidade: o nível E é declarado, não presumido.
