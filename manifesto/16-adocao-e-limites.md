# 16 — Adoção e limites

A adoção é incremental por decisão, não por reforma. Cada fase entrega um artefato verificável,
estabelece a condição de saída antes da próxima e nomeia quem paga o custo. Nenhuma fase introduz
gate órfão, camada global ou mecanismo que não mude diff, erro ou custo de contexto.

## 1. Três camadas de adoção

Camada de adoção é escopo declarado de rigor, não selo de qualidade. Ela decide o que
`repo verify --strict` exige no módulo e nada mais: artefato que aparece força o gate
correspondente em qualquer camada. Sem declaração em `MODULE.md` (`adoption: core|system|critical`),
vale `core`: o default é a afirmação mais fraca, não a licença mais ampla.

| Camada de adoção | Caso de uso | Teto de evidência | Alvo de maturidade | Contraindicação |
|---|---|---|---|---|
| C1 Núcleo (`core`) | Script pessoal, protótipo, módulo único, biblioteca pequena, uma pessoa, erro barato | E0–E1; E2+ só se declarado, pago e com `evidence.semantic` | L1–L2 | Usuários externos, dado de pessoa, efeito consequente, segundo contribuidor, obrigação regulatória ou superfície de produto: a camada não é licença |
| C2 Sistema (`system`) | Produto real, pequeno time, vários módulos, usuários externos, integração, dado de terceiros | E1–E2; E3 se declarado e pago | L3 | Custo de erro que exige auditoria, regulação, população vulnerável sem recrutamento possível ou contrato versionado entre times: suba para C3 ou declare `not_verified` |
| C3 Crítico (`critical`) | Domínio regulado, infraestrutura crítica, biblioteca muito consumida, vida longa, vários times, população vulnerável, auditoria | E2–E4 conforme a afirmação | L4 | Protótipo, script, domínio instável, time sem dono por módulo ou sem capacidade de recrutar: a cerimônia custa mais que a falha |

**C1 Núcleo exige** `MODULE.md` com dono, token e comandos; um caso de uso por verbo com teste
colocalizado; erro com `reproduce`; índice e golden gerados, nunca editados à mão; resposta de
exclusão no contrato, mesmo que a resposta seja "só integrador e operador". Gates obrigatórios:
`manifest.valid`, `token.unique`, `surface.exports`, `test.located`, `commands.live`,
`errors.structured`, `ctx.always_verifies`, `index.fresh`, `gen.only_path`, `verify.only_gate` e
`determinism.injected`;
`secrets.absent` quando há CLI e golden; `semantic.contract` quando há superfície de produto. Não
exige fronteira entre módulos, despacho por dado, AST com replay, amostragem com pessoas nem
auditoria.

**C2 Sistema exige** C1 mais `boundary.imports`, `boundary.data` quando há dado,
`dispatch.fail_loud` quando há variação, `semantic.exhaustive` quando há projeções e
`evidence.semantic` quando há superfície de produto; liberação assinada quando há `not_verified` ou
`waived`. Não exige estudo longitudinal, E3–E4 nem auditoria externa independente.

**C3 Crítico exige** C2 mais `evidence.semantic` com nível E declarado quando há superfície de
produto; E3+ com amostragem de [22](22-universalidade-em-produto.md) §8 quando a afirmação é sobre
população; AST, trilha e replay quando o gatilho existe; plano adversarial, runbook, rollback e
proveniência de dependência; liberação assinada em toda entrega. E4 só quando a afirmação exigir.

As três camadas não substituem as duas escadas já existentes. Cada escada responde uma pergunta
diferente:

| Escada | Pergunta | Quem declara |
|---|---|---|
| C1–C3 | Quanto rigor eu adoto agora? | `MODULE.md`, campo `adoption` |
| L0–L4 | Onde o módulo está hoje? | `repo verify` observa |
| E0–E4 | O que posso afirmar sobre uso real? | Registro de evidência, no nível declarado |

Regras que impedem a camada de virar escotilha:

- artefato que aparece força o gate, mesmo em C1: segundo módulo força `boundary.*`; despacho força `dispatch.fail_loud`; superfície de produto força `semantic.contract` e `evidence.semantic`; afirmação E2+ força `evidence.semantic`;
- rebaixar `adoption` no mesmo diff que removeria um gate exige decisão ligada ao diff e revisão do dono do gate;
- `--strict` fiscaliza a camada declarada e imprime `not_run` com `{gate, required_at, reason}` para o que ficou acima dela; gate exigido pela superfície nunca entra em `not_run`;
- `--self-test` não depende de camada: o par `bad`/`good` de cada gate é o mesmo em C1, C2 e C3.

## 2. Fases de adoção

| Fase | Dono | Artefato | Comando | Evidência de saída |
|---|---|---|---|---|
| 1. Contrato mínimo | Dono do módulo | `MODULE.md`, manifesto, papel de contrato, CLI com envelope único e códigos de saída congelados | `repo --json 2>/dev/null` | Saída parseia; `reproduce` existe; golden por verbo estável |
| 2. Caso de uso | Dono do caso de uso | Caso de uso por verbo, teste colocalizado, composition root, relógio/id injetados | `repo test module=X` | Agente sem memória responde entrada, operação, prova, comando, dono e fronteira de confiança em poucos arquivos |
| 3. Derivação e fronteira | Dono da ferramenta | Gerador, índice derivado, gates de fronteira, comando, dado e teste | `repo verify module=X` | `gen.only_path` e `index.fresh` verdes; falha aponta arquivo, linha e hint |
| 4. Vertical real | Time do produto | Um caso vertical com a pergunta de exclusão respondida no contrato e no gerador | `repo verify module=X` e amostragem com pessoas | Duas execuções seguidas sem flake; teclado, leitor de tela e escala de texto verificados |
| 5. Despacho por dado | Dono do módulo, se houver variação | Quatro tabelas, `edge.in/out` como sequência, `unmatched.error`, cadeia terminal, listeners declarados | `repo run op=<id>` e `repo verify module=X` | `unmatched.operation` é o único código de operação ausente; dupla emissão não gera segundo efeito |
| 6. AST e trilha | Dono da decisão, se houver gatilho | Schema `domain-ast/1`, política selada, projeções exaustivas, `hydrate` e `checkPolicy` | `repo replay module=X trace=<id>` | `policy.mismatch`, `ast.signature`, `ast.version` e PII barrado são testados |

Critério de aceite de toda adoção: `repo verify module=X --strict` verde duas vezes na camada de
adoção declarada, teste de remoção executado para cada gate nova, medição vinda de execução real e
produto gerado que responde em cada camada de produto quem ficaria de fora. Universalidade não ganha
fase própria: é construída nas fases 1 a 4.
A oitava pergunta do agente sem memória — dado versus autoridade, quem valida o efeito e qual a
proveniência do texto lido — é parte do critério da fase 2, não apêndice.

## 3. Decisões condicionais

Cada linha registra gatilho medido, decisão permitida, custo, quem paga e alternativa descartada.
Uma decisão condicional sem gatilho observável não entra. Regra de conversão: sinal observável →
gate barato → erro acionável → medição antes e depois. Sem a última etapa, o gate pode ficar verde
sem mudar o resultado.

| Gatilho medido | Decisão permitida | Custo e quem paga | Alternativa descartada | Evidência exigida |
|---|---|---|---|---|
| Nova porta ou export público | Sim | Uma costura, um fake, um teste; paga o dono do módulo | Interface por adaptador sem troca | Troca, fake determinístico ou falha real; `seam` nomeado; ADR ligada ao diff |
| Persistência, telemetria, fila ou cache | Sim | Costura nomeada, ADR e fake; paga o dono da integração | Telemetria por omissão | Comportamento muda com troca/fake/falha; projeção `scalar\|null` sem PII para observar |
| Domínio rico com agregado | Sim | Teste e dono da invariante; paga o time do domínio | Agregado por dogma | Invariante nomeada, testada e com dono |
| Regra repetida em segundo caso de uso | Condicional | `rules` com `id`, `owner`, `test` e gate que aponta o dono; paga quem move a regra | Segunda implementação silenciosa | Mutação intencional mostra voltas antes/depois; entra só então |
| Modelo de leitura reutilizado | Condicional | `read_models` derivados com `read_model → fonte` no índice; paga o dono da fonte | Leitura direta de tabela alheia | `derived.generated` proíbe edição manual; `boundary.data` continua proibindo leitura direta |
| Kernel de despacho | Sim, se houver variação | Tabelas, `ctx`, exaustividade; paga o dono do módulo | `if` de opção no caso de uso | Mais de uma operação, política auditável ou integração entre módulos; orçamento por tabela |
| AST com projeções e trilha | Sim | Schema, walker, matriz de projeções, replay; paga o dono da decisão | Builder simples com `build()` | Explicação, auditoria, replay ou múltiplas saídas do mesmo dado |
| Handoff e memória persistente | Sim | Contexto orçado e retomada 1:1; paga quem retoma | Reabsorbir verdade em cada sessão | Produto real que precise retomar trabalho entre sessões |
| Extração de microsserviço | Exceção | Runbook, e2e, jurisdição; paga quem extrai e opera | Monólito modular | Escala autônoma, propriedade organizacional, isolamento de falha ou residência de dados, com ADR e contrato versionado |
| Renúncia a meio, idioma ou contexto padrão | Exceção | Perda de população medida; paga quem renuncia | Acomodação razoável | ADR com população afetada, alternativas descartadas e consequência no contrato |

Toda ADR é uma página anexada ao diff: gatilho, evidência, alternativa testável com custo estimado,
consequência para integrador, operador e pessoa usuária, e quem paga. Decisão exigida sem arquivo no
diff falha com código, caminho esperado e gatilho que a tornou obrigatória.

## 4. Maturidade L0–L4 e o monólito transitório

| Nível | Estado observável | Comando de evidência | O que ainda não promete |
|---|---|---|---|
| L0 | Código sem contrato verificável; descoberta depende de memória oral | Nenhum gates verde | Reprodutibilidade e localidade |
| L1 | `MODULE.md`, manifesto, envelope, exits congelados | `repo --json 2>/dev/null` parseia | Testes determinísticos e fronteira fiscalizada |
| L2 | Caso de uso por verbo, root, relógio/id injetados, teste colocalizado | `repo test module=X` verde duas vezes | Derivação e verificação de fronteira |
| L3 | Gerador, índice, gates de fronteira, `ctx` orçado | `repo verify module=X` aponta arquivo e linha | Variação declarada e trilha reidratável |
| L4 | Despacho por dado e AST com projeções exaustivas quando há gatilho | `repo run`, `repo replay` e matriz de projeções | Auditoria humana dispensável: nunca prometida |

O perfil declarado fixa o alvo de rigor; este estado observado diz onde o módulo está. Um módulo C1
pode chegar a L4, e um módulo C3 pode estar em L1: a camada é promessa de escopo, o nível é leitura
do presente.

O monólito clássico é forma transitória de L0 para L1: sem dono de contrato e sem fronteira
fiscalizada, serve como ponto de partida, não como meta. A meta é o monólito modular: deploy único,
transação única, módulos com dono e verificação em segundos. A maturidade é ferramenta de leitura
do estado atual, não escala de prestígio: subir de nível sem ganho medido em voltas, arquivos ou
erros acionáveis é cerimônia.

O monólito modular deixa de bastar quando a evidência mostra um destes quatro gatilhos: escala
autônoma de uma parte do sistema, propriedade organizacional distinta com contrato estável,
isolamento de falha impossível dentro do mesmo deploy, ou exigência de residência e jurisdição de
dados que separa responsabilidades. A extração é consequência medida, não pré-condição de
qualidade.

| Sinal medido | Interpretação | Ação |
|---|---|---|
| Um módulo com dono e contrato estável, sem pressão externa | O monólito ainda paga | Manter fronteira interna e gate de fronteira |
| Dois times precisam fazer deploy em ritmos incompatíveis | Propriedade separada com evidência | ADR de extração com contrato versionado e runbook |
| Falha em uma área derruba operação alheia com frequência medida | Isolamento real necessário | ADR com medição de incidentes e custo operacional |
| Região exige dado local e jurisdição própria | Residência de dados | ADR com fronteira e consequência para integradores |
| "Microsserviço é a arquitetura correta" sem evidência | Preferência estética | Rejeitar; registrar decisão apenas se houver gatilho |

Cada extração acrescenta descoberta de contrato, superfície de falha, verificação ponta a ponta e
jurisdições operacionais. A ADR torna esse custo explícito e nomeia quem o paga; vai anexada ao
diff que cria o serviço, não a um relatório posterior.

## 5. Riscos e limites honestos

| Limite | O que o manifesto não faz | Plano de verificação | Consequência prática |
|---|---|---|---|
| Complexidade de domínio | Não a elimina nem substitui modelagem | Invariante nomeada, testada e revisada por especialista | Decisão e teste continuam exigindo dono |
| Efeito consequente | Não substitui apreciação humana | Plano adversarial: ameaça, comando, resultado esperado, ADR quando muda fronteira; análise de permissões por requisição | Publicar, cobrar, apagar, alterar permissão e deploy exigem nome, `dry-run`, diff e confirmação; destino autoriza |
| Universalidade | Não concede selo nem dispensa tecnologia assistiva | Amostragem com pessoas usando NVDA/Chrome, VoiceOver/Safari e TalkBack; divergência volta ao contrato e ao golden semântico | Leitor de tela, Braille, voz, teclado e escala de texto continuam verificados com pessoas |
| Segurança | Não garante proteção sem sandbox, permissões mínimas e fronteiras declaradas | Teste de remoção de gate, varredura de template e dica com `value_echoed:false` | Linguagem é dado; nenhum prompt, descritor ou saída de modelo autoriza ação |
| Sistemas distribuídos | Não resolve consistência, particionamento e latência de rede | Contrato versionado, testes de consumidor, runbook de rollback | Extração adiciona problemas que exigem engenharia própria |
| Portas e abstrações | Não remove custo de indireção | Teste de remoção por costura | Porta sem troca, fake ou falha real é cerimônia e sai |
| Medição | Não transforma número em verdade sobre valor do produto | Contagens geradas pelo runner, não literais escritos à mão | Métrica informa custo de agente; resultado gerado é julgado por uso real |
| Golden e índice | Não são verdade | `index.fresh` e `gen.only_path`; mudança intencional atualiza os dois com ADR | Derivados não viram segunda fonte de verdade |
| Humanos e automação | Não substitui julgamento por cobertura automática | Amostragem registrada com participante, tarefa, tecnologia, divergência e decisão | Gate verde prova forma; resultado de uso precisa de pessoas |

## 6. O que não copiar

| Item | Por que não copiar | Critério para reconsiderar |
|---|---|---|
| Quinze verbos de CLI sem os testes que os sustentam | Superfície sem golden, matriz de aceite e exits congelados vira promessa não cumprida | Cada verbo entra com matriz verbo × canal × envelope × erro × exit × estado |
| `strict` global por projeto | Aviso vira ruído e desliga gates úteis | Modo estrito por comando com população e erro nomeados |
| Doc-comentários e contrato duplicado em código | Duas fontes divergem; contrato vivo é `MODULE.md` | Gerador deriva documentação; nenhuma edição manual de derivado |
| Nomes históricos como gate oficial | `dispatch.declared`, `strategies` e `edge` como tabela criam duplo vocabulário | Mapear para `dispatch.fail_loud`, `policies` e `edge.in/out`; nomes antigos só como legenda |
| Aparelho de padrões por elegância | Mônada, hierarquia preventiva, cache mutável e Interpretador com laço acrescenta custo sem novo comportamento | Gatilho medido, contraexemplo e teste de remoção |
| Auditoria humana dispensável por selo automático | Assinatura prova integridade de forma, não uso real nem autorização de efeito | Evidência de amostragem com pessoas e análise de permissões |

O manifesto reduz o custo de encontrar, decidir e provar. Ele estreita o caminho para quem entra depois e
obriga a decisão a aparecer no diff. O que continua fora dele continua sendo engenharia: modelar o
domínio, autorizar efeito, verificar com pessoas e operar sistema distribuído.

Os detalhes executáveis estão em [14-implementacao.md](14-implementacao.md); a base de medição, em
[15-medicao.md](15-medicao.md); o vocabulário, em [17-glossario.md](17-glossario.md).

## 7. Quando não usar

O manifesto não é universal como selo de aplicabilidade. Universal é horizonte do produto; adoção é
decisão econômica, não prova de lealdade.

| Situação | Por que não | Alternativa |
|---|---|---|
| Protótipo, exploração ou script pessoal | Contrato, golden e ADR custam mais que a falha que evitam | Núcleo só: `MODULE.md` curto, erro com `reproduce`, teste colocalizado |
| Domínio instável, contrato muda a cada semana | Golden e gates viram manutenção de algo que vai mudar | L0–L1; congele o contrato quando houver segundo consumidor |
| Time pequeno sem dono por módulo | Não há quem pague a decisão; a cerimônia vira burocracia | Um módulo, um dono, sem catálogo completo |
| Erro barato e feedback em segundos | A verificação já custa mais que o erro | Teste comum e revisão |
| Sistema descartável ou de uma sessão | Nada a preservar; derivados e handoff não pagam | Nenhum gate do manifesto |
| Não há como recrutar a população afetada nem especialista em tecnologia assistiva | `evidence.semantic` fica `not_verified`; não há selo | Declare E1, o dono da lacuna e o próximo comando |

O caso oposto é o da adoção plena: domínio regulado ou de vida longa, vários contribuidores (humanos e
agentes), erro caro e auditoria exigida. Mesmo aí a subida é por fase; cada fase estabelece a condição
de saída antes da próxima. Adoção parcial é o default, não uma falha.

O nível E é custo de adoção, não troféu: E2 exige especialista em AT; E3 exige pessoas, consentimento e
baseline; E4 é longitudinal. Declare o nível atingido e não o ultrapasse sem evidência; nenhuma fase
obriga E4.

---

[15 — Medição](15-medicao.md) · [17 — Glossário](17-glossario.md) · [25 — Limites e verificação humana](25-limites-e-verificacao-humana.md)
