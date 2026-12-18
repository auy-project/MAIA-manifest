# 28 — Ergonomia

Ergonomia é o **custo medido, para um ator nomeado, de chegar à ação correta em uma superfície
nomeada, pelos meios declarados, sem adaptação imposta**. Ela não pergunta se a interface é bonita
ou se "parece simples": pergunta quanto tempo, quantos passos, quantos erros, quanta assistência e
quanta recuperação uma pessoa ou agente paga para fazer o que precisa ser feito.

É o segundo eixo transversal do manifesto, equiparável à segurança em status e distinto em
natureza: segurança restringe o que não pode acontecer; ergonomia compara quanto custa acontecer o
que deve. Não é terceiro pilar e não é décimo terceiro princípio: é a leitura dos dois pilares e dos
doze princípios pelo custo do ator ([02](02-principios.md), [06](06-universalidade.md)).

## 1. A unidade

```text
Ergonomia = (Ator, Tarefa, Superfície, Meios, Custo, Resultado)
```

| Elemento | Pergunta | Exemplo |
|---|---|---|
| Ator | Quem age, com qual corpo, contexto e conhecimento? | Agente em contexto limpo; operador; pessoa que usa NVDA e teclado alternativo |
| Tarefa | O que ele quer realizar, não o que o sistema quer que ele faça? | Cancelar uma nota; encontrar a prova de um gate; recuperar acesso |
| Superfície | Onde a ação existe? | CLI, envelope JSON, erro, produto gerado, relatório, documentação |
| Meios | Como ele percebe e opera? | Teclado, ponteiro, voz, leitor de tela, ampliador, Braille, switch, CLI |
| Custo | O que ele paga para chegar à ação? | Tempo, passos, erros, assistência, recuperação, adaptação |
| Resultado | Ele chegou à ação correta? O que ficou fora? | Sucesso com baseline; falha; abandono; `not_verified` |

Atores não são intercambiáveis. O custo do agente é contexto por decisão correta; o custo do
integrador é descobrir a fronteira; o custo do operador é diagnosticar e recuperar; o custo da
pessoa usuária é realizar a tarefa com os meios que ela tem. Uma melhoria para um pode ser piora
para outro: por isso a população e quem paga o custo são declarados.

## 2. O que não é

- **Não é estética.** Preferência visual não é custo medido.
- **Não é "intuitivo".** Intuição sem tarefa, ator e número é adjetivo.
- **Não é média.** A média esconde quem ficou de fora; use mediana, variância e estratos.
- **Não é só caminho feliz.** Recuperação, erro e abandono contam.
- **Não é só ponteiro.** Um fluxo que existe apenas no mouse não é ergonômico para teclado, voz ou CLI.
- **Não é checklist de acessibilidade.** Contraste e alvo são piso; não provam tarefa concluída.
- **Não é gate isolado.** Nenhum gate prova que a experiência é boa; ele prova forma declarada.
- **Não é culpa do usuário.** Se a pessoa precisa se adaptar para participar, o ônus é do sistema.

## 3. Custo: o que medir

| Dimensão | Pergunta | Sinal ou instrumento |
|---|---|---|
| Passos | Quantas ações extras até a ação correta? | `steps_added` |
| Tempo | Quanto tempo até a primeira ação correta? | `time_ms`, com baseline e variância |
| Erros | Quantas tentativas erradas, e de que tipo? | `errors`, `barrier_codes` |
| Assistência | Quanta ajuda humana foi necessária? | `assistance_needed` |
| Recuperação | Depois do erro, quanto custa voltar? | Passos de recuperação; estado `recovery-available` |
| Ambiguidade | Duas leituras competentes divergem? | Casos de aceite/recusa; erro de escolha |
| Adaptação imposta | Quem mudou: o sistema ou a pessoa? | Mudança no contrato versus esforço do ator |
| Carga de memória | O ator precisa lembrar o que o sistema poderia mostrar? | `turns`, `files_opened`, `ctx_bytes` |
| Abandono | Ele desistiu? | `success: false`, `logged-out`, tarefa incompleta |

Medição vem de execução real, no mesmo `git_sha`, com baseline declarado. Número sem instrumento,
população e commit é opinião. A tabela não é um gate: é o que o registro de evidência precisa
carregar para que a comparação seja possível ([21](21-medicao-do-agente.md)).

## 4. Meios e equivalência

A mesma operação deve poder ser percebida, operada e provada por mais de um meio, sem modo
separado. Teclado, ponteiro, voz e CLI projetam a mesma `operations`; `visual`, `voice` e `cli`
derivam de `semantic` ([06](06-universalidade.md) §4, [22](22-universalidade-em-produto.md) §2).

Equivalência não é identidade de pixels nem de gesto: é a mesma operação, com o mesmo id, o mesmo
efeito declarado e o mesmo resultado observável. Um handler paralelo de teclado que reimplementa a
regra do ponteiro não é equivalência; é segunda verdade.

Meios considerados: teclado, ponteiro, toque, voz, leitor de tela, ampliador, Braille, switch,
controle por olhar quando declarado, CLI e saída textual. Preferências de idioma, contraste, escala,
movimento e meio são dados determinísticos resolvidos no composition root antes da primeira
pintura. `--brief` nunca remove informação necessária a um meio.

Renunciar a um meio considerado padrão é exceção: população afetada, alternativas descartadas e
decisão ligada ao diff. Nunca opção silenciosa.

## 5. O ônus da adaptação

**O ônus da adaptação é do sistema.** Quando a superfície precisa mudar para uma pessoa participar,
a mudança é visível, inspecionável e reversível; a pessoa não é obrigada a justificar a adaptação
nem a manter o custo dela ([06](06-universalidade.md) §7).

Isso rejeita:

- "modo acessível" como segunda verdade;
- formulário de exceção para ter direito ao básico;
- configuração que a pessoa precisa descobrir e sustentar sozinha;
- correção que só existe no adaptador, depois que a semântica foi decidida tarde.

Acomodação razoável é direito individual com limite de ônus demonstrável, não favor. O sistema
adapta; o ator não paga a manutenção.

## 6. Níveis de evidência

O nível E mede o que a afirmação de ergonomia já provou. Ele é declarado, nunca presumido
([22](22-universalidade-em-produto.md) §8):

| Nível | Quem verificou | O que acrescenta | O que não prova |
|---|---|---|---|
| E0 | Ninguém | Sem superfície de produto | Nada sobre uso |
| E1 | Automação | `SemanticNode`, projeções exaustivas, contraste, alvos, foco, ordem e `lang` | Que uma pessoa consegue operar |
| E2 | Especialista em tecnologia assistiva | Tarefa fixa com NVDA/VoiceOver/TalkBack, divergência registrada e dono do achado | Diversidade de corpos e contextos |
| E3 | Pessoas afetadas | Dataset pré-registrado, estrato nomeado, facilitador externo, sucesso/tempo/erros/assistência, baseline, mediana e variância | Generalização além da amostra |
| E4 | Estudo longitudinal | Estratos múltiplos, reexecução em releases, delta publicado e achados reabertos | Que "todos" conseguem |

Chamar E1 de universal é a falha que o nível existe para impedir.

## 7. Forma declarada

Toda superfície pública declara, no contrato ou no registro de evidência:

```json
{
  "actor": "opaco:ator-01",
  "task": "cancelar nota paga",
  "surface": "produto-final/formulario-cancelamento",
  "means": ["teclado", "leitor-de-tela", "voz"],
  "cost": {"time_ms": 42000, "steps_added": 0, "errors": 0, "assistance_needed": 0},
  "baseline": {"version": "v0.9.3", "time_ms": 61000, "success": false},
  "level": "E3",
  "ceiling": "não prova conforto nem equidade entre corpos",
  "evidence": "exclusion-evidence/1:checkout/teclado-01",
  "revalidate_at": "2027-06-30"
}
```

Campos mínimos: ator, tarefa, superfície, meios, custo, baseline, nível E, teto e revalidação.
Sem evidência, o estado é `not_verified`, com dono e próximo comando; nunca verde. Referências a
pessoas são opacas, sem PII ([specs/exclusion-evidence.schema.json](../specs/exclusion-evidence.schema.json)).

## 8. Relação com os gates

Não existe gate `ergonomics.*`. Um gate que contasse campos ergonômicos mediria vocabulário, não
custo. O que já existe:

| Gate ou mecanismo | Ângulo ergonômico |
|---|---|
| `semantic.contract` | A operação tem contrato de meio? Nó com campos, alternativa de mídia, estado não só por cor |
| `semantic.exhaustive` | As projeções derivam da mesma árvore, sem segunda verdade por meio |
| `evidence.semantic` | O registro de exclusão existe, está pré-registrado e declara nível E |
| `ctx.always_verifies` | O custo do agente termina com o comando de prova, não com uma varredura |
| `errors.structured` | O erro diz onde, por quê e qual é o próximo passo |
| `commands.live` | O `reproduce` existe e roda |
| Waiver e `not_verified` | A exceção e a falta de prova ficam visíveis, com dono e validade |

O gate prova a forma declarada. A experiência humana continua em amostragem e verificação humana
([25](25-limites-e-verificacao-humana.md)).

## 9. Anti-padrões

| Anti-padrão | Por que falha | Correção |
|---|---|---|
| "É intuitivo" | Sem ator, tarefa ou número | Nomear ator, tarefa, meios e custo |
| Média de tempo | Esconde cauda e quem precisa de assistência | Mediana, variância e estratos |
| Teste só com especialista | Não representa a população afetada | E2 para forma; E3 para pessoas afetadas |
| Só caminho feliz | Não mede erro nem recuperação | Incluir falha, abandono e retorno |
| Um único meio | A operação não existe para os outros | Projetar a mesma `operations` por mais de um meio |
| Adaptação imposta | Transfere o custo para quem já está excluído | Mudar o contrato e o gerador |
| Gate verde como ergonomia | Prova forma, não experiência | Declarar teto; manter amostragem |
| Velocidade sem recuperação | Rápido e sem saída não é melhor | Medir recuperação e abandono |
| "Modo acessível" | Cria duas verdades | Uma semântica, várias projeções |

## 10. Critério de saúde

Uma superfície é ergonomicamente saudável quando:

1. ator, tarefa, superfície e meios estão nomeados;
2. o custo foi medido com baseline, mediana e variância;
3. o nível E declarado corresponde ao que foi executado;
4. não há adaptação imposta ao ator;
5. o caminho de erro e recuperação é operável sem assistência não declarada;
6. a falha não exclui: há alternativa de meio ou recuperação;
7. teto e `not_verified` estão impressos, com dono e próximo comando;
8. o achado está ligado ao diff que muda contrato ou gerador.

Ela está bloqueada quando o ator não alcança a ação, alcança só com ajuda não declarada, ou paga
custo acima do teto sem waiver e ADR de liberação.

## 11. Limites

Ergonomia medida não prova que a experiência é agradável, eficiente ou equitativa para todos. Uma
amostra não generaliza; um especialista não substitui as pessoas afetadas; um número não substitui
julgamento. O que se ganha é mais honesto: custo comparável, população nomeada, nível declarado e
falha que volta ao contrato em vez de virar preferência.

O horizonte continua sendo universal, e universal é horizonte, nunca selo.

---

[02 — Princípios de forma](02-principios.md) · [06 — Universalidade](06-universalidade.md) ·
[21 — Medição do agente](21-medicao-do-agente.md) · [22 — Universalidade em produto](22-universalidade-em-produto.md) ·
[25 — Limites e verificação humana](25-limites-e-verificacao-humana.md)
