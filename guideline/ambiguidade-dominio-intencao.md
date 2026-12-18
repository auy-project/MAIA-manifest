# Ambiguidade, domínio e intenção

**Pergunta:** os três problemas caros têm oráculo, testemunha e contraexemplo, ou continuam como contexto?

O manifesto reduz o custo de encontrar, decidir e provar a **forma**. Estes três problemas são da relação entre artefato, mundo e pessoa. Nenhum gate lê o mundo; o que se pode fazer é dar a cada afirmação um oráculo que possa discordar e um caso que deva falhar.

## A estrutura comum

```
claim → contrato → oracle → witness/counterexample → ceiling → revalidate
```

| Campo | Pergunta | Valores |
|---|---|---|
| `claim` | O que se afirma, em uma frase atômica? | Texto normalizado |
| `oracle` | Quem pode julgar? | `derived`, `expert`, `requester` |
| `witness` | Que caso sustenta? | Teste que passa |
| `counterexample` | Que caso deve refutar? | Teste que **falha** (`runtime` ou `compile_fail`) |
| `ceiling` | O que nem esse oráculo prova? | Texto obrigatório |
| `revalidate_at` | Quando reabre? | Data ou gatilho |

`oracle` diferente de `derived` exige referência opaca, sem PII. Acima do teto, o estado é
`not_verified`, nunca verde.

## Ambiguidade de especificação

**Sinal de saúde:** duas leituras competentes do contrato produzem os mesmos aceites e as mesmas
recusas.

**Mecanismos que a reduzem por construção:**

- uma asserção por unidade: se o texto precisa de "e", são duas afirmações;
- normalização canônica antes de comparar (NFC, trim, colapso) e id derivado do conteúdo;
- busca antes de escrever: a nova afirmação cita a mais próxima e diz se cria, estende, substitui ou contradiz;
- relação explícita (`extends`, `contradicts`, `replaces`, `same_as`) em vez de coexistência silenciosa;
- conjunto fechado para tipo, erro e estado, com sugestão determinística.

**Teste:** duas leituras independentes, com o contrato apenas, respondem os mesmos N casos. Divergência é ambiguidade medida; a resolução volta ao contrato e vira caso de teste.

**Atenção:** normalização é sintática, não semântica. Atomicidade não garante significado único; garante que a dúvida fica localizada.

## Julgamento de domínio

**Sinal de saúde:** o especialista de domínio é oráculo nomeado, não uma linha na tabela de limites.

**Mecanismos:**

- invariante de domínio com `owner` de domínio e `oracle: expert/<opaco>`;
- casos de aceite e recusa pré-registrados pelo especialista, antes de ver o resultado;
- divergência entre especialista e implementação é achado, não discussão;
- separar regra determinística (teste derivado) de julgamento (oráculo humano com gatilho de reavaliação);
- nenhuma invariante de julgamento finge certeza com um teste verde.

**Atenção:** o especialista também erra. O valor está em tornar o erro registrado, contestável e reabrível, não em emprestar autoridade infinita.

## Intenção

**Sinal de saúde:** o requisitante reconhece no diff o que pediu, sem retrabalho.

**Mecanismos:**

- pré-registro no ADR: pedido citado, critério de sucesso (`ensures`), não-objetivos (`rejects`), população;
- reformulação do pedido pelo agente antes da edição, aceita pelo requisitante;
- revisão do diff contra o pedido, não só contra o gate;
- oráculo `requester` para a afirmação de valor; o agente não se autodeclara correto.

**Atenção:** o requisitante pode mudar de ideia. O `revalidate_at` e o ADR existem para que a mudança seja decisão, não reescrita silenciosa.

## Leitura conjunta

| Situação | Leitura | Próximo passo |
|---|---|---|
| Todos os campos, oráculo `derived` | O problema caro foi tratado como barato | Nomear expert ou requester para a afirmação |
| Oráculo humano sem testemunha | Há autoridade, não evidência | Pré-registrar casos e rodar a sessão |
| Contraexemplo que passa | O limite não existe | Corrigir contrato ou teste |
| `ceiling` vazio | O teto não foi pensado | Declarar o que não se prova |
| Waiver antigo no oráculo | A exceção virou costume | Dono, validade, risco residual |
