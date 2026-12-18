# specs/ — padrões normativos

`specs/` contém o que uma implementação **deve** cumprir para dizer que segue o MAIA. É a forma
executável da filosofia: cada padrão tem identificador, versão, dono, esquema de máquina e comando
de validação.

`guideline/` é o irmão consultivo deste diretório: ele ajuda a ler a saúde da implementação, mas
não cria obrigação. A regra de conversão continua a de
[`02 — Princípios de forma`](../manifesto/02-principios.md): sinal observável → gate barato → erro
acionável → medição. Um guideline só vira spec quando tem sinal, erro, população e contraexemplo.

## Regras

1. **Normativo é o que está aqui.** O manifesto explica o porquê; a spec fixa a forma aceita.
2. **Um padrão, um id, uma versão.** O id aparece no artefato validado, no erro e no índice.
3. **Máquina primeiro.** Todo padrão tem esquema JSON ou comando executável; prosa sozinha é
   guideline, não spec.
4. **Quebra exige decisão.** Mudança incompatível em spec é decisão registrada em
   [`18`](../manifesto/18-decisoes-registradas.md) e migração declarada.
5. **Contraexemplo obrigatório.** Spec que não reprova um artefato plausível e errado não está
   pronta ([`19`](../manifesto/19-catalogo-de-gates.md) §5).
6. **Sem PII.** Campos de oráculo, facilitador e consentimento usam referência opaca.

## Índice

| Spec | Versão | O que fixa | Validação |
|---|---|---|---|
| [`boundary-contract.schema.json`](boundary-contract.schema.json) | `boundary-contract/1` | Contrato de Fronteira de uma operação ou invariante: identidade, forma, limites, evidência e oráculo | `repo verify module=X`; [`manifest.valid`](../manifesto/19-catalogo-de-gates.md) |
| [`gate-report.schema.json`](gate-report.schema.json) | `gate-report/1` | Relatório de `repo verify`: gates, `not_run`, waivers e resumo por estado | `repo verify module=X --json` |
| [`exclusion-evidence.schema.json`](exclusion-evidence.schema.json) | `exclusion-evidence/1` | Registro de amostragem com pessoas, nível E e estado tri-estado | `evidence.semantic` |

## Exemplos canônicos

Cada schema tem um exemplo em [`examples/`](examples/): `<spec>.example.json`. O validador carrega
esses arquivos; o exemplo é a instância mínima aceita, não um caso de produção.

## Ciclo de vida

| Estado | Significado | Efeito |
|---|---|---|
| `draft` | Em discussão; não obriga | Só leitura |
| `active` | Obriga quem declara a camada ou o artefato | `manifest.valid` |
| `deprecated` | Ainda aceito, com data de saída | Aviso com substituto |
| `removed` | Fora do catálogo | Só histórico |

O estado e a versão vivem no índice acima. Nenhuma spec muda de estado em silêncio.

Protocolos normativos sem schema próprio — normalização de `claim`, dedup com relação explícita,
duas leituras do contrato e golden de contrato — estão em
[`04`](../manifesto/04-contrato-e-cli.md) §1.1 e §3.

## Ferramentas

| Ferramenta | O que faz | Comando |
|---|---|---|
| [`name-check.py`](name-check.py) | Verifica que o token canônico aparece em contrato, caso de uso, teste, erro e ADR, com separadores e caixa normalizados | `python3 specs/name-check.py --token <token> contract=<p> ...`; `--self-test` |
| [`validate-schemas.py`](validate-schemas.py) | Valida os schemas contra o meta-schema 2020-12 e o exemplo canônico de cada | `python3 specs/validate-schemas.py` |

`validate-schemas.py` usa `jsonschema`; sem ele, avisa e não bloqueia, salvo `--strict`.
