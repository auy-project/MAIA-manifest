<div align="center">

# MAIA

**Manifesto de Arquitetura Inclusiva para Agentes/IA**

[![License](https://img.shields.io/badge/license-Apache--2.0-009739?style=for-the-badge)](./LICENSE)
[![Manifesto](https://img.shields.io/badge/manifesto-00--28-2b3a42?style=for-the-badge)](manifesto/README.md)
[![Gates](https://img.shields.io/badge/gates-14%2B4-6E56CF?style=for-the-badge)](manifesto/19-catalogo-de-gates.md)
[![Linguagens](https://img.shields.io/badge/langs-Rust%20%7C%20TS%20%7C%20Go%20%7C%20PHP%20%7C%20Java%20%7C%20Dart-DEA584?style=for-the-badge)](exemplos/README.md)
[![LLM](https://img.shields.io/badge/LLM-llms.txt-4B5563?style=for-the-badge)](llms.txt)

</div>

Uma arquitetura independente de linguagem e framework para repositórios onde agentes de IA
trabalham com autonomia e o produto precisa nascer utilizável por quem difere de quem o escreveu.
A unidade é o módulo; a verificação é executável; a disciplina vira invariante que falha antes do
erro.

> A arquitetura ótima torna o próximo passo correto o mais barato de descobrir, executar e provar.
> O que não pode ser observado é contexto; o que não pode ser checado é esperança; o que exclui
> pessoas não está pronto.

Não é framework nem coleção de recomendações: é um **contrato de forma**. Módulo com dono, token
canônico, contrato público, prova colocalizada, derivados gerados, gates em ordem fixa e resposta
executada para a pergunta de exclusão em cada camada.

**Termos precisos.** Não há rótulo "local-first": o conceito é **localidade de verificação** — a
unidade é o módulo e a prova roda sem contexto compartilhado; não significa offline nem
sincronização de dados ([17](manifesto/17-glossario.md)). "Co-iguais" qualifica os dois pilares
entre si; não afirma paridade de mecanismo entre agente e pessoa.

## Dois pilares

| Pilar | Pergunta central | Mecanismo | Prova |
|---|---|---|---|
| **Otimizado para IA/LLM** | Qual é o custo de contexto por decisão correta? | Token canônico, contrato público, teste colocalizado, `ctx` orçado e erro com `reproduce` | `repo ctx module=X --brief`; `repo verify module=X --strict` |
| **Produto universal por construção** | Quem é excluído por esta decisão, nesta camada, para esta população? | `SemanticNode` no contrato, `semantic` como projeção-base, equivalência entre meios | `semantic.contract`, `semantic.exhaustive`, `evidence.semantic`; amostragem com pessoas |

A métrica do primeiro pilar é **critério e instrumento**, não resultado: `medicoes.jsonl` mede
sinais componentes, e tokens por decisão correta só existem após o protocolo de
[21](manifesto/21-medicao-do-agente.md). O segundo tem gates de forma e continua dependendo de
amostragem com pessoas.

Segurança é a condição dos dois: **contrato nomeia a operação; adaptador valida; destino autoriza
por requisição**. Prompt, documento recuperado, descritor e saída de modelo são dados. Ergonomia é
o segundo eixo: mede o custo do ator nomeado até a ação correta na superfície nomeada. Nenhum dos
dois é terceiro pilar ([28](manifesto/28-ergonomia.md)).

## Critério de pronto

O agente responde as oito perguntas em até cinco arquivos; `repo verify module=X --strict` fica
verde duas vezes seguidas com o mesmo golden; cada camada tocada respondeu quem fica de fora;
nenhuma ferramenta aberta existe no registro de funções. As oito propriedades observáveis estão em
[`manifesto/README.md`](manifesto/README.md#propriedades-observáveis).

O catálogo tem 14 gates de base, `secrets.absent` quando há CLI e golden, e três condicionais de
superfície de produto; o efetivo é até 18, conforme a camada declarada
([19](manifesto/19-catalogo-de-gates.md)).

## Comece aqui

Para ler: [`manifesto/README.md`](manifesto/README.md) → [`00`](manifesto/00-resumo-executivo.md) →
[`01`](manifesto/01-manifesto.md) → [`02`](manifesto/02-principios.md). Para implementar:
[`AGENTS.md`](AGENTS.md) e [`SKILL.md`](SKILL.md). Para entregar o corpus a um modelo:
[`llms.txt`](llms.txt) ou [`llms-full.txt`](llms-full.txt).

```bash
bash manifesto/validar.sh          # manifesto, links, golden e sidecars
cd exemplos && ./medir.sh         # reproduz as medições dos exemplos
```

O validador exige Python 3 e `jq` (`jsonschema` é opcional para o check completo dos schemas); os
exemplos exigem as toolchains que o `run.sh` detecta ou as imagens fixadas de Go/PHP/Java.

## Quando não usar

O manifesto não é selo de aplicabilidade. Ele paga quando o custo de erro, auditoria ou entrada de
outra pessoa é alto; não paga em todo repositório.

| Situação | O que fazer |
|---|---|
| Protótipo, exploração, script pessoal ou sistema descartável | Não adote a cerimônia. Se precisar de algo, use C1: verdade/derivado, erro com `reproduce`, prova colocalizada e pergunta de exclusão. |
| Domínio que muda toda semana, sem contrato estável | Fique em C1, estado L1: `MODULE.md` mínimo e envelope único, sem golden nem catálogo completo ([16](manifesto/16-adocao-e-limites.md)). |
| Time pequeno, sem dono por módulo | Contrato e ADR não têm quem os pague; adote um módulo e um dono antes de generalizar. |
| Erro barato, feedback em segundos, uma pessoa no código | O gate custa mais que a falha que evita. |
| Domínio regulado, vida longa, vários contribuidores, erro caro, auditoria exigida | Adoção plena, por fases, com o critério de saída de [16](manifesto/16-adocao-e-limites.md). |

Adoção parcial é o default, não uma falha: C1 cabe em um módulo; C2 entra com produto e time; C3 só
com gatilho medido. A camada é declarada em `MODULE.md` e `--strict` fiscaliza o que ela cobre
([16](manifesto/16-adocao-e-limites.md) §1).

## Mapa do repositório

| Caminho | Papel |
|---|---|
| [`manifesto/`](manifesto/README.md) | Manifesto oficial: capítulos 00–28, contrato dos exemplos e validador. |
| [`exemplos/`](exemplos/README.md) | Comparativos em cinco linguagens; sistemas completos em seis (18 implementações). |
| [`MANIFEST.md`](MANIFEST.md) | Ideia central em uma página. |
| [`AGENTS.md`](AGENTS.md) · [`SKILL.md`](SKILL.md) | Instruções operacionais e sequência de implementação. |
| [`specs/`](specs/README.md) · [`guideline/`](guideline/README.md) | Padrões normativos em JSON Schema e leitura consultiva da saúde. |
| [`llms.txt`](llms.txt) · [`llms-full.txt`](llms-full.txt) | Índice compacto e corpus expandido para modelos. |
| [`LICENSE`](LICENSE) | Apache License 2.0. |

## Exemplos

Os exemplos não são apêndice: provam que a decisão sobrevive à troca de linguagem, domínio e meio de
uso. Todo comparativo aparece em **Rust, TypeScript, Go, PHP e Java**; os três sistemas completos
acrescentam **Dart** como sexta implementação, com o mesmo comportamento observável. A matriz é
instrumento de prova, não requisito de adoção: um sistema sob o manifesto pode ter uma
implementação por módulo.

| Sistema | Domínio | O que prova |
|---|---|---|
| [`01-faturamento`](exemplos/sistemas/01-faturamento/README.md) | Emissão, desconto e cancelamento de nota fiscal | Módulo completo, evento publicado e 14 gates + `secrets.absent` |
| [`02-pagamentos`](exemplos/sistemas/02-pagamentos/README.md) | Recebimento originado por evento de outro módulo | Fronteira intermodular, idempotência e ausência de PII |
| [`03-calculo-universal`](exemplos/sistemas/03-calculo-universal/README.md) | Juros compostos com AST selada | Aritmética exata, projeções derivadas, política selada e replay |

Os comparativos isolam mecanismos: contrato mínimo, builder root-owned, composite de dados,
despacho por dado, evento e projeção, segredos e golden. A norma está em
[`00-contrato-exemplos.md`](manifesto/00-contrato-exemplos.md); os resultados brutos em
[`medicoes.jsonl`](exemplos/medicoes.jsonl).

## Limites

O manifesto reduz custo de encontrar, decidir e provar. Não elimina complexidade de domínio, não
autoriza efeito, não substitui pessoas, não concede selo de universalidade nem prova resistência a
ataque real. Gate verde é observação no teto declarado, não liberação: `waived` e `not_verified` não
são verde, e liberar com pendência é ADR com dono e validade ([19](manifesto/19-catalogo-de-gates.md)).

O nível de evidência de produto (E0–E4) é declarado, nunca presumido: E1 prova forma, E2 um
especialista em tecnologia assistiva, E3 pessoas afetadas, E4 acompanhamento no tempo. Nenhum gate
promove E1 a universal ([22](manifesto/22-universalidade-em-produto.md) §8).

## Licença

Licenciado sob **Apache License 2.0**. Uso livre nos termos do arquivo [`LICENSE`](./LICENSE).
