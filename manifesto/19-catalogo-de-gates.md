# 19 — Catálogo de gates

Este catálogo é a matriz fechada dos gates de `repo verify` e `./run.sh verify`. A ordem é parte do
contrato: falhas são acumuladas, não interrompem a execução no primeiro erro, e cada item traz
`id`, `status`, `file`, `line`, `hint` e `ms`
([04 — Contrato e CLI](04-contrato-e-cli.md), [14 — Implementação](14-implementacao.md)).
Nenhum ID de catálogo histórico entra em `verify` sem constar aqui; a decisão do corte está em
[18 — Decisões registradas](18-decisoes-registradas.md).

A definição conceitual do gate, a anatomia, o veredito e um esboço de implementação em Rust estão em [27](27-o-que-e-um-gate.md).

## 1. Como ler cada gate

| Coluna | Pergunta que responde |
|---|---|
| Sinal | O que muda no arquivo, no índice ou no diff quando a regra é violada |
| Arquivo/linha no erro | Onde o erro aponta; `file` e `line` são obrigatórios quando há origem localizável |
| Custo evitado | Volta, varredura, divergência, efeito indevido ou retrabalho que deixa de acontecer |
| População beneficiada | Quem deixa de ser excluído nesta camada — agente, integrador, operador ou pessoa que usa o produto |
| Comando de prova | Como observar o gate verde e a falha |
| Teste de remoção | O que muda quando o gate é desligado por um run isolado |

### Anatomia de um gate

Gate não é booleano e verde não é certificado. O registro de `verify` é
`{id, status, claim, not_proven, file, line, hint, ms}`:

| Campo | Regra |
|---|---|
| `claim` | Uma frase: a invariante observada neste artefato |
| `not_proven` | O que nenhuma execução deste gate prova, mesmo verde; texto do catálogo, não do autor do diff |
| `status` | Conjunto fechado: `pass`, `fail`, `not_verified`, `waived` |
| `file`, `line` | Obrigatórios quando `status` é `fail` e a origem é localizável; `null` caso contrário |
| `hint` | Próximo passo acionável, sem repetir valor sensível |
| `ms` | Tempo medido do gate |

`not_verified` só existe em gate de evidência. `waived` existe em qualquer gate, mantém o achado no
relatório e nunca conta como `pass` em `--strict`. O relatório termina com a lista dos `not_proven`
distintos: a afirmação composta não excede o teto do gate mais fraco que a sustenta.

Três estágios, um só comando:

| Estágio | Gates | Status possível | Como encerra |
|---|---|---|---|
| Forma | 14 de base, `secrets.absent`, `semantic.contract`, `semantic.exhaustive` | `pass`, `fail`, `waived` | Correção ou waiver registrado |
| Evidência | `evidence.semantic` | `pass`, `fail`, `not_verified`, `waived` | Nível E declarado, ou não verificado com dono |
| Liberação | Nenhum gate: é decisão | `accepted`, `refused` | ADR de liberação com dono, riscos residuais e validade |

A liberação não é gate: risco assumido não se automatiza. Ela é exigida quando o relatório tem
`not_verified` ou `waived` ([05 — Ciclo de decisão](05-ciclo-de-decisao.md)).

O conjunto obrigatório por camada de adoção está em [16](16-adocao-e-limites.md) §1. `--strict`
fiscaliza a camada declarada; gates acima dela aparecem em `data.not_run` com motivo e nunca como
`pass`.

O Contrato de Fronteira de [04](04-contrato-e-cli.md) §1.1 é a fonte de `claim` e `not_proven`;
`token.unique` inclui token ausente de artefato obrigatório, `test.located` inclui testemunha e
contraexemplo, e `errors.structured` inclui recusa nomeada com efeito nenhum. Nenhum gate novo: o
sinal existente fica mais estrito.

Gate que não muda diff, erro ou custo no teste de remoção sai da matriz. Gate de universalidade não
ganha valor ao virar checklist: a pergunta de exclusão precisa alterar contrato e gerador
([05 — Ciclo de decisão](05-ciclo-de-decisao.md), [06 — Universalidade](06-universalidade.md)).

## 2. Os 14 gates de base

| # | Gate | Sinal | Arquivo/linha no erro | Custo evitado | População beneficiada | Comando de prova | Teste de remoção |
|---|---|---|---|---|---|---|---|
| 1 | `manifest.valid` | `owner` ausente, chave obrigatória ausente, invariante não estruturada | `MODULE.md` na chave ausente | Agente para de inferir dono e volta a perguntar | Mantenedor, integrador, operador | `repo verify module=X` | Sem ele, manifesto sem dono passa e o comando de prova some do `ctx` |
| 2 | `token.unique` | Mesmo par `(id, token)` em dois donos; alias não declarado | `MODULE.md` no token duplicado | Busca por nome canônico deixa de ser ambígua | Quem lê em outro idioma, com leitor de tela ou sob carga cognitiva | `repo verify module=X`; `repo ctx module=X` | Sem ele, dois módulos respondem ao mesmo token e a decisão divergente só aparece em produção |
| 3 | `surface.exports` | Símbolo público fora do papel de contrato declarado | Arquivo de contrato na linha da exportação | Consumidor deixa de ler implementação alheia para descobrir a superfície | Integrador, mantenedor, agente em contexto limpo | `repo verify module=X` | Sem ele, export acidental vira contrato não declarado e a fronteira de propriedade some do diff |
| 4 | `boundary.imports` | Import direto entre módulos fora do contrato publicado | Arquivo de caso de uso na linha do import | Mudança interna deixa de propagar para outro módulo | Times que trabalham em paralelo; operador que precisa prever raio de explosão | `repo verify module=X` | Sem ele, acoplamento some do diff e a fronteira vira convenção oral |
| 5 | `boundary.data` | SQL ou ORM em tabela alheia | Arquivo adaptador na linha da consulta | Escrita em schema alheio deixa de corromper propriedade e jurisdição | Dono do dado, operador, pessoas sob residência fixada | `repo verify module=X` | Sem ele, leitura direta substitui contrato e o índice de dono perde efeito |
| 6 | `test.located` | Caso de uso sem teste declarado no manifesto/índice | Arquivo do caso de uso, quando ausente o teste | Prova deixa de ser descoberta no mesmo pacote | Agente, mantenedor, pessoa que depende do comportamento observado | `repo test module=X`; `repo verify module=X` | Sem ele, teste cerimonial em suíte distante passa e ninguém o encontra na unidade de mudança |
| 7 | `commands.live` | Comando do manifesto não resolve | `MODULE.md` na linha do comando | Erro deixa de aparecer só quando o operador digita o comando | Operador, agente que segue `reproduce` | `repo verify module=X`; executar cada `commands.*` | Sem ele, `reproduce` cita comando inexistente e a volta aumenta |
| 8 | `verify.only_gate` | Verde fora de `repo verify`; golden divergente sem decisão ligada ao diff | `MODULE.md` ou `golden/<módulo>/<verbo>.json` | Resultado deixa de depender de execução isolada | Quem precisa confiar em um único sinal de pronto | `./run.sh verify`; `repo verify module=X` | Sem ele, teste isolado é confundido com pronto e golden muda sem rastro |
| 9 | `ctx.always_verifies` | Saída de `ctx` sem comando de prova ou acima do orçamento | Envelope de `ctx`, campo `reason` | Pacote de contexto deixa de terminar sem como provar | Agente em contexto limpo, leitor com orçamento de atenção | `repo ctx module=X --brief` | Sem ele, `ctx` fica grande e o agente volta a varrer o repositório |
| 10 | `index.fresh` | Hash do índice diferente dos manifestos | `index.json` e `MODULE.md` | Decisão deixa de ser tomada a partir de índice desatualizado | Integrador, operador, leitor de tabela | `repo index --all --check`; `repo verify module=X` | Sem ele, token, comando e tabela mudam sem o índice acompanhar |
| 11 | `gen.only_path` | Arquivo gerado sem marcador, golden não normalizado ou sidecar ausente/divergente | Arquivo gerado no marcador; `golden/<verbo>.meta.json` | Derivado deixa de ser editado à mão e confundido com verdade | Mantenedor que compara hashes; operador que reproduz snapshot | `repo gen --check`; `./run.sh golden` | Sem ele, golden é editado diretamente e a divergência parece mudança de contrato |
| 12 | `determinism.injected` | `now()`, `rand()`, `new`, `resolve()`, `Instance()` ou SQL direto no caso de uso | Caso de uso na linha da chamada | Golden e trilha deixam de mudar entre execuções | Quem compara resultados, reexecuta replay ou integra em paralelo | `repo verify module=X`; `repo replay module=X trace=<id>` | Sem ele, teste passa uma vez e falha na próxima; raiz do caso de uso some no diff |
| 13 | `errors.structured` | Erro sem `code`, `message` ou `reproduce` | Ponto de emissão do erro | Agente deixa de voltar a explorar depois da falha | Operador, leitor de erro em outro idioma, usuário de leitor de tela | `repo run op=desconhecida --json 2>/dev/null` | Sem ele, erro diz "falhou" sem próximo passo e a mesma decisão é refeita |
| 14 | `dispatch.fail_loud` | Operação não declarada; pipeline sem passo terminal; evento sem emissor, listener ou ordem | Manifesto ou registro de funções na entrada ausente | Ação padrão silenciosa deixa de mascarar decisão não tomada | Integrador, operador, pessoa que depende de efeito previsível | `repo run op=desconhecida`; `repo verify module=X` | Sem ele, comando passivo-agressivo vira fato e cadeia engole pedido sem resposta |

Todo gate desta matriz traz, versionado com ele, um par de fixtures em
`verify/fixtures/<gate>/`: `bad/` deve falhar e `good/` deve passar. O par não substitui o teste de
remoção: remoção prova que o gate importa; o par prova que ele distingue um artefato plausível e
errado de um correto. Gate sem par não entra na matriz.

**Reconciliação de `root.owned`.** `determinism.injected` é o gate 12 e permanece o 12. Ele inclui,
sem criar um décimo quinto gate de base, a proibição explícita de `new`, `resolve()` e
`Instance()` no papel de caso de uso: a escolha de implementação concreta pertence ao composition
root ([03 — Modelo de módulo](03-modelo-de-modulo.md),
[09 — Padrões criacionais](09-padroes-criacionais.md),
[14 — Implementação](14-implementacao.md)). O erro acionável é
`now()/rand()/SQL em <verbo> (papel caso de uso); injete a porta do dono; veja MODULE.md → "Não
fazer"`; a mesma dica cobre `new`, `resolve()` e `Instance()`. Não existe gate `root.owned` separado:
ele não acrescentaria sinal, erro, população nem custo observável ao gate 12.

A ordem dos gates não é substituível por uma lista alfabética: relatórios acumulados são
comparáveis entre módulos e linguagens porque o gate *n* é sempre o mesmo.

## 3. Gate condicional de conteúdo: `secrets.absent`

| Campo | Registro |
|---|---|
| Gatilho | Existe CLI e `golden/<módulo>/<verbo>.json` no módulo |
| Sinal | E-mail, ator ou PII; marcador de chave privada, bearer/API token, `password=` ou `secret=` com valor não redigido; caminho absoluto; timestamp gerado; UUID; no golden, no `ctx` ou no sidecar `.meta.json` |
| Arquivo/linha no erro | `file` e `key` do valor detectado; a dica nunca repete o valor |
| Custo evitado | Credencial real deixa de ser versionada, comparada em golden e redistribuída em relatório |
| População beneficiada | Operador, pessoa cuja identidade apareceria em log, integrador que reproduz o snapshot |
| Comando de prova | `repo verify module=X`; `./run.sh verify` com CLI e golden presentes |
| Teste de remoção | Injetar e-mail e token falsos em cópia do `.json` ou do `.meta.json`: com o gate ativo `verify` falha; desligado, os 14 de base permanecem verdes. A falha registra `value_echoed:false`. |
| Teto | Prova classes de valor no golden, no sidecar e no `ctx`; não prova ausência de segredo no repositório inteiro. |
| Contraexemplo | E-mail e token falsos no par devem falhar com `value_echoed:false`; sem eles, o gate não distingue redação de omissão. |

O gate casa padrões de valor, não nomes legítimos de domínio (`billing.invoice`, `contract_schema`,
`input_fingerprint`). Sidecar fora das oito chaves prescritas, `input_fingerprint` fora de
`^sha256:[0-9a-f]{64}$`, `generator` ou `marker` divergentes do literal do gerador também falham.
Ator em golden aparece só como rótulo curto fixo sob política selada; `event_id` é hash canônico,
não dado de pessoa ([07 — Invariante de confiança](07-confianca.md)).

## 4. Gates condicionais de superfície de produto

Estes três entram quando o módulo entrega interface a pessoas e o contrato publica `SemanticNode` e
projeções. Não são checklist de acessibilidade: medem propriedades do produto gerado, e a
amostragem com pessoas continua necessária
([06 — Universalidade](06-universalidade.md), [22 — Universalidade em produto](22-universalidade-em-produto.md)).

| Gate | Sinal | Arquivo/linha no erro | Custo evitado | População beneficiada | Comando de prova | Teste de remoção |
|---|---|---|---|---|---|---|
| `semantic.contract` | Nó com significado sem `id`, `name`, `nature`, `value`, `lang`; mídia sem `alternative`; estado representado só por cor, ícone ou posição; operação sem contrato de meio | Contrato público no nó; produto gerado no elemento | Decisão deixa de ser tomada no adaptador, onde não aparece no diff | Leitor de tela, teclado, ampliação, voz, pessoa em outro idioma | `./run.sh demo`; `repo verify module=X` | Sem ele, `aria-label` fora da ordem de foco passa e a operação existe só por ponteiro |
| `semantic.exhaustive` | `kind` novo sem projetor; projeção que reconstrói regra em vez de ler a AST selada; `summary`, `json`, `trace`, `visual`, `voice` ou `cli` divergentes de `semantic` | Registro de projeções na entrada ausente | Várias saídas deixam de divergir na primeira mudança de contrato | Integrador, operador que usa CLI, pessoa que usa voz ou visualização | `./run.sh demo` comparado entre projeções; `repo verify module=X` | Sem ele, nova saída é implementada sem contrato e a divergência só aparece no produto |
| `evidence.semantic` | Registro de evidência ausente, incompleto, não pré-registrado, sem verificador externo ou sem baseline; `status` abaixo do nível E declarado | Registro `exclusion-evidence/1` no diff, com tarefa, estrato, AT, facilitador e `git_sha` | Achado de uso real deixa de ser tratado como relatório separado | Populações que usam NVDA, VoiceOver, TalkBack, Braille, teclado alternativo e ampliador | `repo verify module=X`; mutação com registro fabricado deve falhar | Sem ele, gate fica verde e o produto continua excluindo quem a amostragem identificou |

Teto de cada gate de produto: `semantic.contract` prova que a decisão semântica está no contrato,
não que a regra de domínio está correta; `semantic.exhaustive` prova que as projeções derivam da
mesma AST, não que a AST expressa a intenção; `evidence.semantic` prova uso no nível E declarado,
nunca "todos". Os três têm par `bad`/`good`; em `evidence.semantic`, o `bad` é um registro plausível
sem sessão e a mutação deve resultar em `not_verified` ou `fail`.

`evidence.semantic` não substitui pessoas: ele exige que o achado volta ao contrato e ao gerador
quando muda a fronteira. O manifesto não prova uso real por todas as populações
([25 — Limites e verificação humana](25-limites-e-verificacao-humana.md)).

`evidence.semantic` é tri-estado: `pass`, `fail` ou `not_verified`. `not_verified` nunca é verde e
carrega dono e próximo comando. O teste de remoção inclui mutação: fabricar um registro plausível sem
sessão; se o gate passar, o gate é fraco. Nível E0–E4 e protocolo em [22](22-universalidade-em-produto.md) §8. `semantic.contract` e `semantic.exhaustive` medem forma do produto; `evidence.semantic` mede o resultado declarado e é o único tri-estado.

**Dono, versão e mudança.** Cada gate tem dono: o dono do módulo responde pela aplicação; o dono da
ferramenta, pela regra global. O catálogo tem `catalog_version`, impressa no relatório, e é
versionado com o manifesto que o publica: mudança de sinal, erro ou estado de gate é decisão
registrada em [18](18-decisoes-registradas.md), com teste de remoção e mutação. Gate não sai em
silêncio: segue `active → deprecated → removed`, com `deprecated_at`, `replaced_by` e `removed_at`;
enquanto deprecado, continua rodando e o relatório emite aviso em `warnings[]`. Falso positivo ou
negativo se contesta com contraexemplo executável, nunca com desligamento silencioso.

**Waiver.** Waiver não desliga o gate: o achado continua no relatório como `waived`, com dono,
motivo, validade e risco residual declarados em `MODULE.md`. Waiver vencido, sem dono ou de gate
fora do catálogo falha `manifest.valid`. `manifest.valid` e `verify.only_gate` não aceitam waiver:
eles validam o próprio waiver e o único sinal de pronto. `--strict` não trata waiver como verde, e
waiver de `evidence.semantic` não eleva nível E.

**Auto-teste dos gates.** `repo verify --self-test` roda o par `bad`/`good` e a mutação de cada
gate. Um gate que aceita o `bad` falha o auto-teste e não pode ser usado para afirmar módulo pronto.

**Independência.** O verificador lê o artefato selado por caminho próprio; não reusa a função que
gerou o artefato. Reuso da projeção do gerador é erro de modo comum: o gate concorda com o bug.

**Canário adversarial.** Em diff que muda fronteira, uma revisão amostrada tenta passar o gate sem
resolver o problema. Sucesso vira fixture `bad` e o gate é corrigido antes do merge; o autor do diff
não executa o próprio canário.

**Nenhum gate é afrouxado no diff que precisa dele.** Mudança de gate e mudança do artefato
fiscalizado no mesmo diff exigem revisão do dono do gate, separada do autor.

**Métricas do catálogo.** Waivers ativos e sua idade, sobrevivência à mutação, canários bem-sucedidos
e idade de `not_verified` são medidas sobre o processo. Nenhuma vira gate por si: elas apontam onde
a revisão humana está pagando o que o gate deveria pagar.

## 5. Critério de entrada e saída

| Verificação | Resultado |
|---|---|
| O sinal muda quando a regra é violada? | Não: é opinião |
| O erro diz arquivo, linha e próximo passo? | Não: é ruído de contexto |
| Com o gate desligado, diff, erro ou custo mudam? | Não: é cerimônia; remova |
| Alguém deixa de ser excluído nesta camada, a que custo de interação? | Não: o gate prova forma, não resultado |
| Quem ganha poder com o gate, e o texto lido é dado ou autoridade? | Se o texto não mudar contrato ou permissão, é texto de segurança, não fronteira |
| Existe contraexemplo versionado que o gate reprova? | Não: o gate não distingue evidência de ficção |
| O teto de afirmação está declarado? | Não: verde será lido como certificado |
| Dono e versão do gate estão nomeados? | Não: ninguém responde por falso positivo |
| Há waiver ativo? | Sim: não conta como verde em `--strict`; exige dono, motivo, validade e risco residual |

Um gate novo entra com oito artefatos: sinal observável, erro acionável, população beneficiada,
teste de remoção, medição de linha de base, contraexemplo versionado, teto de afirmação e
dono/versão. A sequência é sinal → gate barato → erro com próximo passo → medição antes e depois
([02 — Princípios de forma](02-principios.md)). A decisão que cria o gate é registrada em
[18](18-decisoes-registradas.md) e viaja com o diff; gate que estoura o orçamento de 60 s de
`verify --strict` é fundido ou condicional, nunca aceito por acúmulo.

---

[04 — Contrato e CLI](04-contrato-e-cli.md) · [18 — Decisões registradas](18-decisoes-registradas.md) · [20 — CLI e operação](20-cli-e-operacao.md)
