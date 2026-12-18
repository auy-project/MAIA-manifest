<div align="center">

# MAIA

**Manifesto de Arquitetura Inclusiva para Agentes/IA**

[![License](https://img.shields.io/badge/license-Apache--2.0-009739?style=for-the-badge)](./LICENSE)
[![Manifesto](https://img.shields.io/badge/manifesto-00--26-2b3a42?style=for-the-badge)](manifesto/README.md)
[![Gates](https://img.shields.io/badge/gates-14%2B4-6E56CF?style=for-the-badge)](manifesto/19-catalogo-de-gates.md)
[![Linguagens](https://img.shields.io/badge/langs-Rust%20%7C%20TS%20%7C%20Go%20%7C%20PHP%20%7C%20Java-DEA584?style=for-the-badge)](exemplos/README.md)
[![LLM](https://img.shields.io/badge/LLM-llms.txt-4B5563?style=for-the-badge)](llms.txt)

</div>

Este repositório contém o manifesto oficial de uma arquitetura independente de linguagem e framework para
repositórios nos quais agentes de IA trabalham com autonomia e cujo produto precisa nascer utilizável
por quem difere de quem o escreveu. A unidade é o módulo; a verificação é executável; a disciplina é
convertida em invariantes que falham antes do erro.

> A arquitetura ótima torna o próximo passo correto o mais barato de descobrir, executar e provar —
> **e converte disciplina em invariantes que falham antes do agente errar**. Co-igualmente, constrói
> o produto gerado para quem o usa: pergunta, em cada camada, quem é excluído. O que não pode ser
> observado é contexto; o que não pode ser checado é esperança; o que exclui pessoas não está pronto.

O manifesto não é um framework nem uma coleção de recomendações. É um contrato de forma: módulo com dono,
token canônico, contrato público, caso de uso com prova colocalizada, derivados gerados, gates em
ordem fixa e uma resposta executada para a pergunta de exclusão em cada camada.

> **Termos precisos.** O rótulo "local-first" não é usado: o conceito é **localidade de verificação** —
> a unidade é o módulo e a prova roda sem contexto compartilhado; não significa offline nem
> sincronização de dados ([17 — Glossário](manifesto/17-glossario.md)). "Co-iguais" qualifica os dois
> pilares entre si; não afirma paridade de mecanismo entre agente e pessoa.

## Os dois pilares

| Pilar | Pergunta central | Mecanismo | Prova |
|---|---|---|---|
| **Otimizado para IA/LLM** | Qual é o custo de contexto por decisão correta? | Token canônico, contrato público, teste colocalizado, `ctx` orçado e erro com `reproduce` | `repo ctx module=X --brief` e `repo verify module=X --strict` |
| **Produto universal por construção** | Quem é excluído por esta decisão, nesta camada, para esta população? | `SemanticNode` no contrato, `semantic` como projeção-base, equivalência entre teclado, ponteiro, voz e CLI | `semantic.contract`, `semantic.exhaustive`, `evidence.semantic` e amostragem com pessoas |

A métrica do primeiro pilar é **critério e instrumento**, não resultado publicado: `medicoes.jsonl`
mede sinais componentes do runner, e nenhum valor de tokens por decisão correta existe até a execução
do protocolo de [21 — Medição do agente](manifesto/21-medicao-do-agente.md). O segundo pilar tem
gates de forma e continua dependendo de amostragem com pessoas.

Segurança não é terceiro pilar: é a condição dos dois. A frase normativa é exata — **contrato nomeia
a operação; adaptador valida; sistema de destino autoriza por requisição**. Prompt, documento
recuperado, descritor de ferramenta e saída de modelo são dados; nenhum deles escolhe verbo, destino
ou permissão.

Ergonomia é o segundo eixo transversal, equiparável à segurança em status e distinto em natureza:
segurança restringe o que não pode acontecer; ergonomia mede quanto custa ao ator nomeado chegar à
ação correta na superfície nomeada. Não é terceiro pilar: é a leitura dos dois por ator e superfície.

## Propriedades observáveis

As oito propriedades que definem se o resto não é prosa estão em
[`manifesto/README.md`](manifesto/README.md#propriedades-observáveis): módulo autocontido, um único
caminho, verdade mínima, falha antes do erro, erro que ensina, produto universal por construção,
confiança por construção e ergonomia declarada.

O catálogo tem 14 gates de base, `secrets.absent` quando há CLI e golden, e três condicionais de
superfície de produto (`semantic.contract`, `semantic.exhaustive`, `evidence.semantic`); o número
efetivo é até 18, e a camada declarada decide quais são exigidos ([19](manifesto/19-catalogo-de-gates.md)).

Critério de pronto: o agente responde as oito perguntas em no máximo cinco arquivos; `repo verify
module=X --strict` fica verde duas vezes seguidas, com o mesmo golden; cada camada tocada respondeu
quem fica de fora; nenhuma ferramenta aberta existe no registro de funções.

## Comece aqui

Para ler: [`manifesto/README.md`](manifesto/README.md) → [`00`](manifesto/00-resumo-executivo.md) →
[`01`](manifesto/01-manifesto.md) → [`02`](manifesto/02-principios.md). Para implementar:
[`AGENTS.md`](AGENTS.md) e [`SKILL.md`](SKILL.md). Para entregar o corpus a um modelo:
[`llms.txt`](llms.txt) ou [`llms-full.txt`](llms-full.txt).

Verificação:

```bash
# validar o manifesto, links, golden e sidecars
bash manifesto/validar.sh

# reproduzir as medições dos exemplos
cd exemplos && ./medir.sh
```

Não há instalação para ler o manifesto. O validador exige Python 3 e `jq` (`jsonschema` é opcional
para o check completo dos schemas); os exemplos exigem as toolchains que o `run.sh` detecta ou as
imagens fixadas de Go/PHP/Java.

## Quando não usar

O manifesto não é selo de aplicabilidade. Ele paga quando o custo de erro, de auditoria ou de entrada
de outra pessoa é alto; não paga em todo repositório.

| Situação | O que fazer |
|---|---|
| Protótipo, exploração, script pessoal ou sistema descartável | Não adote a cerimônia. Se precisar de algo, use C1 (núcleo): verdade/derivado, erro com `reproduce`, prova colocalizada e a pergunta de exclusão. |
| Domínio que muda toda semana, sem contrato estável | Fique em C1, estado L1: `MODULE.md` mínimo e envelope único, sem golden nem catálogo completo ([16](manifesto/16-adocao-e-limites.md)). |
| Time pequeno, sem dono por módulo | O contrato e a ADR não têm quem os pague; adote um módulo e um dono antes de generalizar. |
| Erro barato, feedback em segundos, uma pessoa no código | O gate custa mais que a falha que evita. |
| Domínio regulado, vida longa, vários contribuidores (humanos e agentes), erro caro, auditoria exigida | É o caso de adoção plena, por fases, com o critério de saída de [16](manifesto/16-adocao-e-limites.md). |

Adoção parcial é o default, não uma falha: C1 (núcleo) cabe em um módulo; C2 (sistema) entra com
produto e time; C3 (crítico) só com gatilho medido. A camada é declarada em `MODULE.md` e
`--strict` fiscaliza o que ela cobre ([16](manifesto/16-adocao-e-limites.md) §1).

## Mapa do repositório

| Caminho | Papel |
|---|---|
| [`manifesto/`](manifesto/README.md) | Manifesto oficial: capítulos 00–26, contrato dos exemplos e validador. |
| [`exemplos/`](exemplos/README.md) | Implementações comparativas e sistemas completos em cinco linguagens. |
| [`MANIFEST.md`](MANIFEST.md) | Ideia central do manifesto em uma página. |
| [`AGENTS.md`](AGENTS.md) | Instruções operacionais para agentes que implementam o manifesto. |
| [`SKILL.md`](SKILL.md) | Sequência densa de implementação de um sistema sob o manifesto. |
| [`specs/`](specs/README.md) | Padrões normativos em JSON Schema: Contrato de Fronteira, relatório de `verify` e evidência de exclusão. |
| [`guideline/`](guideline/README.md) | Leitura consultiva da saúde da implementação e dos problemas caros; não cria gate. |
| [`llms.txt`](llms.txt) | Índice compacto para LLMs. |
| [`llms-full.txt`](llms-full.txt) | Corpus expandido, concatenado dos documentos canônicos: manifesto, specs, guideline e instruções de agente. |
| [`LICENSE`](LICENSE) | Apache License 2.0. |

## Leitura recomendada

| Tema | Referência |
|---|---|
| Visão geral e mapa canônico | [`manifesto/README.md`](manifesto/README.md) |
| O manifesto em uma página | [`00-resumo-executivo.md`](manifesto/00-resumo-executivo.md) |
| Métrica, três custos e teste do agente | [`01-manifesto.md`](manifesto/01-manifesto.md) |
| Doze princípios de forma | [`02-principios.md`](manifesto/02-principios.md) |
| Módulo, papéis e propriedade | [`03-modelo-de-modulo.md`](manifesto/03-modelo-de-modulo.md) |
| `MODULE.md`, CLI, golden e gates | [`04-contrato-e-cli.md`](manifesto/04-contrato-e-cli.md) · [`20-cli-e-operacao.md`](manifesto/20-cli-e-operacao.md) |
| Ciclo de decisão e ADR ligada ao diff | [`05-ciclo-de-decisao.md`](manifesto/05-ciclo-de-decisao.md) · [`18-decisoes-registradas.md`](manifesto/18-decisoes-registradas.md) |
| Universalidade em código, produto e infraestrutura | [`06-universalidade.md`](manifesto/06-universalidade.md) · [`22-universalidade-em-produto.md`](manifesto/22-universalidade-em-produto.md) |
| Invariante de confiança e segurança operacional | [`07-confianca.md`](manifesto/07-confianca.md) · [`23-seguranca-operacional.md`](manifesto/23-seguranca-operacional.md) |
| Padrões de implementação | [`09`](manifesto/09-padroes-criacionais.md) · [`10`](manifesto/10-padroes-estruturais.md) · [`11`](manifesto/11-padroes-comportamentais.md) · [`12`](manifesto/12-construcao-como-ast.md) · [`13`](manifesto/13-despacho-por-dado.md) · [`14`](manifesto/14-implementacao.md) |
| Catálogo fechado de gates | [`19-catalogo-de-gates.md`](manifesto/19-catalogo-de-gates.md) |
| Medição de runner e do agente | [`15-medicao.md`](manifesto/15-medicao.md) · [`21-medicao-do-agente.md`](manifesto/21-medicao-do-agente.md) |
| O que o manifesto não prova | [`25-limites-e-verificacao-humana.md`](manifesto/25-limites-e-verificacao-humana.md) |
| Adoção, quando não usar e limites | [`16-adocao-e-limites.md`](manifesto/16-adocao-e-limites.md) |
| Vocabulário canônico | [`17-glossario.md`](manifesto/17-glossario.md) |
| Contrato de Fronteira e saúde da implementação | [`specs/README.md`](specs/README.md) · [`guideline/README.md`](guideline/README.md) |

## Exemplos

Os exemplos não são apêndice: provam que a decisão sobrevive à troca de linguagem, domínio e meio de
uso. Toda ideia aparece em **Rust, TypeScript, Go, PHP e Java**, sempre na mesma ordem, com o mesmo
comportamento observável.

A matriz de cinco linguagens é o instrumento de prova do manifesto, não requisito de adoção: um
sistema sob o manifesto pode ter uma implementação por módulo.

| Sistema | Domínio | O que prova |
|---|---|---|
| [`01-faturamento`](exemplos/sistemas/01-faturamento/README.md) | Emissão, desconto e cancelamento de nota fiscal | Módulo completo, evento publicado e 14 gates + `secrets.absent`. |
| [`02-pagamentos`](exemplos/sistemas/02-pagamentos/README.md) | Recebimento originado por evento de outro módulo | Fronteira intermodular, idempotência e ausência de PII. |
| [`03-calculo-universal`](exemplos/sistemas/03-calculo-universal/README.md) | Juros compostos com AST selada | Aritmética exata, projeções derivadas, política selada e replay. |

Os exemplos comparativos isolam mecanismos: contrato mínimo, builder root-owned, composite de dados,
despacho por dado, evento e projeção, segredos e golden. A norma está em
[`00-contrato-exemplos.md`](manifesto/00-contrato-exemplos.md); os resultados brutos em
[`medicoes.jsonl`](exemplos/medicoes.jsonl).

## Limites honestos

O manifesto reduz custo de encontrar, decidir e provar. Não elimina complexidade de domínio, não autoriza
efeito, não substitui pessoas, não concede selo de universalidade nem prova resistência a ataque real.
Gate verde é observação no teto declarado, não liberação: `waived` e `not_verified` não são verde,
e o relatório nomeia o que não foi provado; liberar com pendência é ADR com dono e validade, não
gate ([19](manifesto/19-catalogo-de-gates.md)). Incorreção de regra de negócio, uso real por
populações diversas, conformidade regulatória e engenharia social continuam sob responsabilidade
humana. Quando um achado muda fronteira, ele volta ao contrato e ao gerador — não para um relatório
separado.

A métrica-modelo do primeiro pilar continua sendo critério: nenhum número de tokens por decisão
correta é publicado sem o protocolo de [21](manifesto/21-medicao-do-agente.md), e `medicoes.jsonl`
não o substitui.

O nível de evidência de produto (E0–E4) é declarado, nunca presumido: E1 prova forma, E2 um
especialista em tecnologia assistiva, E3 pessoas afetadas, E4 acompanhamento no tempo. Nenhum gate
promove E1 a universal ([22](manifesto/22-universalidade-em-produto.md) §8).

## Licença

Licenciado sob **Apache License 2.0**. Uso livre nos termos do arquivo [`LICENSE`](./LICENSE).
