# 01-gate-ergonomia

Exemplo isolado, só em Rust, de um **gate verificado em Verus com uma superfície ergonômica**.
Ele não faz parte da matriz 6 × 3: os sistemas completos aparecem em seis linguagens; este exemplo
prova um mecanismo em profundidade, com uma toolchain diferente.

## O sistema-alvo

Uma decisão de cancelamento de nota fiscal:

- a nota existe, não está cancelada e tem versão atual;
- o ator tem a autoridade `invoice.cancel`;
- o motivo tem entre 1 e 200 caracteres;
- a versão não está esgotada;
- `Pass` produz um `CancelPlan` com efeito `Consequential`; qualquer recusa produz `effect: none`.

## Dois crates, duas fronteiras

| Crate | Papel | Verificado? |
|---|---|---|
| `core` | Regra pura: `gate_spec` e `cancel_gate` | Sim, em Verus |
| `cli` | Superfície: argumentos, JSON, `SemanticNode`, relatório de gates | Não |

O núcleo não faz I/O, não lê relógio e não conhece o CLI. O CLI traduz HTTP/CLI para a decisão e a
decisão para uma superfície legível. Essa é a fronteira de confiança, declarada no README e na ADR.

## O que é verificado

Em `core/src/lib.rs`:

- `cancel_gate` refina `gate_spec` (`ensures v == gate_spec(inv, req)`);
- `Pass` implica nota existente, não cancelada, versão atual, ator autorizado e motivo válido;
- `Pass` implica `new_version == version + 1` e `effect == Consequential`;
- nota já cancelada tem prioridade e devolve `invoice.already_cancelled`;
- versão `u64::MAX` é recusada, sem overflow;
- três lemas: `Pass` tem nota, `Pass` tem autorização, cancelada nunca passa.

## O que não é verificado

O CLI, a serialização JSON, a projeção `SemanticNode`, a leitura de argumentos e o relatório não
passam pelo Verus. Eles são testados por `self-test` e pelo schema do relatório. A ergonomia humana
é declarada em `ergonomics.json` no nível **E1**: forma documentada, não uso real por pessoas.

## Como rodar

Requisitos: Rust 1.100, Verus `0.2026.12.13` (ou compatível) e `cargo-verus` no `PATH`.
Se o Verus estiver em outro lugar:

```bash
export VERUS_PATH=/caminho/para/verus
```

```bash
./run.sh all       # prova + build + self-test + demo
./run.sh verify    # prova Verus + relatório de gates
./run.sh test      # build + self-test
./run.sh demo      # um caso que passa
./run.sh ctx       # os cinco arquivos da unidade
./run.sh golden    # regenera golden e sidecars
./run.sh measure   # envelope de medição
```

## O que o gate relata

`./run.sh verify` imprime um `gate-report/1`:

- `invoice.cancel`: `pass` ou `fail`, com `claim` e `not_proven`;
- `evidence.semantic`: `not_verified`, com dono e próximo comando;
- `not_run`: gates de superfície de produto que não se aplicam a um gate puro;
- `summary` por estado.

O relatório é validado contra [`specs/gate-report.schema.json`](../../../specs/gate-report.schema.json).
O contrato da operação é [`boundary-contract.json`](boundary-contract.json), validado contra
[`specs/boundary-contract.schema.json`](../../../specs/boundary-contract.schema.json).

## Mapa

| Caminho | Papel |
|---|---|
| `MODULE.md` | Manifesto do módulo: dono, token, camada, comandos, invariantes |
| `boundary-contract.json` | Contrato de Fronteira de `invoice.cancel` |
| `ergonomics.json` | Declaração de ator, tarefa, meios, custo e nível E |
| `core/src/lib.rs` | Núcleo verificado |
| `cli/src/main.rs` | Superfície ergonômica |
| `tools/check-report.py` | Validação do relatório contra a spec |
| `golden/` | Saídas normalizadas e sidecars |
| `decisions/0001-gate-verificado.md` | ADR ligada ao diff |

## Limites

Este exemplo prova um mecanismo, não um produto. Não prova correção contábil do estorno, uso por
populações diversas, segurança de implantação ou que a política de negócio seja a correta. O teto
está no contrato e no relatório.
