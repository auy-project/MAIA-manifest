# 27 — O que é um gate

Um gate é uma **afirmação executável sobre um artefato**, com sinal observável, erro acionável,
teto declarado e dono nomeado. Ele existe para falhar antes do erro que evita, não para carimbar
um resultado. O catálogo fechado e a ordem estão em [19](19-catalogo-de-gates.md); este capítulo
define o conceito que o catálogo instancia.

## 1. Definição

```text
Gate      = (id, claim, artifact, signal, verdict, not_proven, owner, version)
Gate      : Artifact × Context → Verdict
Verdict   = Pass | Fail(Failure) | NotVerified(Reason) | Waived(Waiver)
NotRun    ∉ Verdict
```

As consequências dessa forma:

- **Não é booleano.** `Pass` não é `true`; é a observação de que a `claim` vale para aquele
  artefato, naquele oráculo, com o teto declarado.
- **Não é um teste.** Um teste pode ser a testemunha de um gate; o gate é a afirmação com
  população, teto e dono. Vários testes podem sustentar um gate; um teste verde isolado não o
  substitui.
- **Não é um item de checklist.** Se desligar o gate não muda diff, erro ou custo, ele é cerimônia
  e sai da matriz.
- **Não é selo.** Verde é observação no teto, não certificado de correção, segurança ou uso real.

## 2. O que ele resolve

| Problema | O que o gate faz |
|---|---|
| Filosofia fica em prosa | Converte a invariante em sinal observável e comando reproduzível |
| Falha distante do diff | Localiza em `file`/`line`, com `hint` e `reproduce` |
| Agente varre o repositório | O erro é o próximo passo, não uma pista |
| Boa intenção vira exceção oral | Waiver é dado no relatório, com dono, validade e risco residual |
| Verde vira falsa completude | `not_proven` e teto são impressos por gate |
| Gate apodrece sem ninguém | Dono, versão, ciclo de vida e métricas do catálogo |
| População excluída fica invisível | O gate nomeia quem deixa de ser excluído e a que custo |

O gate não decide o que é correto no domínio. Ele torna barato descobrir que algo deixou de ser
observável, reproduzível ou honesto.

## 3. Anatomia

Cinco grupos, treze campos. Nenhum é decorativo.

| Grupo | Campo | Regra |
|---|---|---|
| Identidade | `id` | Token estável, `grep`-friendly, único no catálogo |
| Identidade | `claim` | Uma asserção atômica normalizada; se precisa de "e", são duas |
| Identidade | `not_proven` | O que nenhuma execução prova, mesmo verde; texto do catálogo, não do autor do diff |
| Semântica | `artifact` | O que é julgado: arquivo, módulo, índice, golden, relatório, diff |
| Semântica | `signal` | O que muda quando a regra é violada; se nada muda, é opinião |
| Semântica | `verdict` | O estado fechado da seção 4 |
| Prova | `oracle` | Quem decide: `derived`, `expert` ou `requester` |
| Prova | `counterexample` | Caso versionado que **deve** falhar, com `bad`/`good` |
| Prova | `ceiling` | O que o oráculo não alcança; obrigatório |
| Governança | `owner` | Quem responde por falso positivo, falso negativo e mudança |
| Governança | `version` | Versão do gate no catálogo versionado |
| Governança | `layer` / `trigger` | Onde é exigido: `core`, `system`, `critical`; sempre, condicional ou superfície |
| Economia | `population` / `cost_avoided` | Quem deixa de ser excluído e qual custo some |

O Contrato de Fronteira de [04](04-contrato-e-cli.md) §1.1 é a fonte de `claim` e `not_proven`
para operações e invariantes. O catálogo não inventa uma segunda descrição da mesma verdade.

## 4. O veredito

| Estado | Quando | É verde? |
|---|---|---|
| `pass` | A `claim` foi observada e o contraexemplo não apareceu | Sim |
| `fail` | A regra foi violada; há origem localizável ou razão nomeada | Não |
| `not_verified` | O oráculo não decide ou a evidência falta; só em gate de evidência | Não |
| `waived` | Exceção registrada, com dono, motivo, validade e risco residual | Não em `--strict` |
| `not_run` | Não executado nesta camada ou neste gatilho; impresso com motivo | Não; nem é veredito |

Regras do relatório:

- `fail` exige `file` e `line` quando a origem é localizável; `null` caso contrário.
- `not_verified` carrega dono e próximo comando. Nunca é promovido a verde.
- `waived` mantém o achado visível. `manifest.valid` e `verify.only_gate` não aceitam waiver.
- `not_run` aparece com `required_at` e motivo; nunca conta como `pass`.
- O resumo conta por estado, e a afirmação composta não excede o teto do gate mais fraco que a
  sustenta.
- O relatório é dado, não verdade: quem libera é uma ADR humana, não um gate.

## 5. Três estágios, um comando

| Estágio | Gates | Como encerra |
|---|---|---|
| Forma | 14 de base, `secrets.absent`, `semantic.contract`, `semantic.exhaustive` | Correção ou waiver registrado |
| Evidência | `evidence.semantic` | Nível E declarado ou `not_verified` com dono |
| Liberação | Nenhum gate | ADR com riscos residuais, validade e responsável |

Liberação não é gate: risco assumido não se automatiza. Ela é exigida quando há `not_verified` ou
`waived`, e não transforma o relatório em verde.

## 6. Anti-Goodhart

Um gate fechado convida a "passar no gate" em vez de resolver o problema. O desenho se defende
com sete mecanismos, não com confiança:

1. **Par `bad`/`good`.** O `bad` é plausível e errado e deve falhar; o `good` deve passar. Gate que
   aceita o `bad` não entra na matriz.
2. **Mutação.** O artefato é perturbado de forma que deve mudar o veredito; mutação sobrevivente é
   gate fraco.
3. **Teste de remoção.** Desligar o gate precisa mudar diff, erro ou custo. Se não muda, é
   cerimônia.
4. **Independência.** O verificador lê o artefato selado por caminho próprio; não reusa a função
   que o gerou.
5. **Canário adversarial.** Em diff de fronteira, uma revisão amostrada tenta passar o gate sem
   resolver o problema. Sucesso vira fixture `bad`; o autor do diff não executa o próprio canário.
6. **Nenhum afrouxamento no diff que precisa do gate.** Mudança do gate e do artefato fiscalizado
   no mesmo diff exige revisão do dono do gate, separada do autor.
7. **Contraexemplo executável.** Falso positivo ou negativo se contesta com caso reproduzível,
   nunca com desligamento silencioso.

Métricas do processo — waivers ativos e sua idade, sobrevivência à mutação, canários bem-sucedidos
e idade de `not_verified` — orientam a revisão. Nenhuma vira gate por si.

## 7. Governança

- **Dono.** O dono do módulo responde pela aplicação; o dono da ferramenta, pela regra global.
- **Versão.** O catálogo tem `catalog_version`, impressa no relatório, e é versionado com o
  manifesto que o publica.
- **Ciclo de vida.** `active → deprecated → removed`, com `deprecated_at`, `replaced_by` e
  `removed_at`. Gate deprecado continua rodando e emite aviso em `warnings[]`.
- **Mudança.** Sinal, erro ou estado de gate é decisão registrada em
  [18](18-decisoes-registradas.md), com teste de remoção e mutação.
- **Waiver.** `{gate, owner, reason, expires, residual, next}` em `MODULE.md`; vencido, sem dono ou
  de gate fora do catálogo falha `manifest.valid`.
- **Camada.** `core`, `system` ou `critical` é declarada no `MODULE.md`; `--strict` exige o que a
  camada cobre e imprime `not_run` para o resto. Superfície de produto e afirmação E2+ forçam o
  gate acima da camada.

## 8. Implementação em Rust

O próprio sistema de gates deve obedecer ao manifesto: conjunto fechado, despacho por dado,
falha alta, erro tipado, sem ferramenta aberta. Um `trait Gate` com `Box<dyn Gate>` seria um
registro aberto e esconderia o conjunto; o catálogo é fechado, então o tipo também é.

```rust
use std::path::PathBuf;

/// Conjunto fechado: um gate novo é uma variante nova, decidida no diff.
#[derive(Clone, Copy, PartialEq, Eq, PartialOrd, Ord, Hash, Debug)]
pub enum GateId {
    ManifestValid,
    TokenUnique,
    // ...
    SecretsAbsent,
    SemanticContract,
    SemanticExhaustive,
    EvidenceSemantic,
}

impl GateId {
    pub const fn as_str(self) -> &'static str {
        match self {
            Self::ManifestValid => "manifest.valid",
            Self::TokenUnique => "token.unique",
            // ...
            Self::SecretsAbsent => "secrets.absent",
            Self::SemanticContract => "semantic.contract",
            Self::SemanticExhaustive => "semantic.exhaustive",
            Self::EvidenceSemantic => "evidence.semantic",
        }
    }
}

/// Metadado estático: a tabela é a autoridade do catálogo.
pub struct GateMeta {
    pub id: GateId,
    pub claim: &'static str,
    pub not_proven: &'static str,
    pub owner: &'static str,
    pub version: u16,
    pub layer: Layer,
    pub trigger: Trigger,
    pub deprecated_at: Option<&'static str>,
    pub replaced_by: Option<GateId>,
    pub removed_at: Option<&'static str>,
}

#[derive(Clone, Copy, PartialEq, Eq)]
pub enum Layer { Core, System, Critical }

#[derive(Clone, Copy, PartialEq, Eq)]
pub enum Trigger { Always, CliAndGolden, ProductSurface }

/// A ordem do array é parte do contrato do relatório.
pub static CATALOG: &[GateMeta] = &[
    // manifest.valid, token.unique, ... na ordem congelada de 19.
];

#[derive(Clone, Copy, PartialEq, Eq)]
pub enum Status { Pass, Fail, NotVerified, Waived }

impl Status {
    pub const fn is_green(self) -> bool { matches!(self, Self::Pass) }
}

pub struct GateFailure {
    pub code: GateCode,
    pub message: String,
    pub reproduce: String,
    pub hint: String,
    pub retryable: bool,
    pub file: Option<PathBuf>,
    pub line: Option<u32>,
}

pub enum Verdict {
    Pass,
    Fail(GateFailure),
    NotVerified { reason: String, owner: String, next: String },
    Waived(Waiver),
}

pub struct GateResult {
    pub id: GateId,
    pub status: Status,
    pub claim: &'static str,
    pub not_proven: &'static str,
    pub file: Option<PathBuf>,
    pub line: Option<u32>,
    pub hint: String,
    pub ms: u64,
}

pub struct GateReport {
    pub schema: &'static str,          // "gate-report/1"
    pub catalog_version: &'static str, // versão do manifesto/catálogo
    pub adoption: Layer,
    pub gates: Vec<GateResult>,
    pub not_run: Vec<NotRun>,
    pub waivers: Vec<Waiver>,
    pub summary: Summary,
}

pub type Check = fn(&Artifact, &GateContext<'_>) -> Verdict;

/// Registro de funções: o `match` é exaustivo por construção.
pub fn check(id: GateId) -> Check {
    match id {
        GateId::ManifestValid => manifest_valid,
        GateId::TokenUnique => token_unique,
        // ...
        GateId::EvidenceSemantic => evidence_semantic,
    }
}
```

O executor é um único caminho, com ordem fixa e falhas acumuladas:

```rust
pub fn run(artifact: &Artifact, ctx: &GateContext<'_>) -> GateReport {
    let mut gates = Vec::with_capacity(CATALOG.len());
    let mut not_run = Vec::new();
    for meta in CATALOG {
        if meta.removed_at.is_some() {
            continue; // histórico: só aparece em 26
        }
        if !ctx.requires(meta) {
            not_run.push(NotRun {
                gate: meta.id,
                required_at: meta.layer,
                reason: "acima da camada declarada".into(),
            });
            continue;
        }
        let started = std::time::Instant::now();
        let verdict = (check(meta.id))(artifact, ctx);
        gates.push(GateResult::from_meta(meta, verdict, started.elapsed()));
    }
    GateReport::new(ctx.adoption, gates, not_run)
}
```

Um gate concreto mantém a mesma forma: afirma, localiza, ensina.

```rust
fn manifest_valid(artifact: &Artifact, _ctx: &GateContext<'_>) -> Verdict {
    let Some(module) = artifact.module() else {
        return Verdict::Fail(GateFailure {
            code: GateCode::ManifestMissing,
            message: "MODULE.md ausente".into(),
            reproduce: "repo verify module=X".into(),
            hint: "declare o módulo antes de verificar".into(),
            retryable: false,
            file: None,
            line: None,
        });
    };
    for field in REQUIRED_FIELDS {
        if module.missing(field) {
            return Verdict::Fail(GateFailure::at(
                module.path(),
                field.line(),
                format!("campo obrigatório ausente: {field}"),
            ));
        }
    }
    Verdict::Pass
}
```

O auto-teste é parte do gate, não do relatório:

```rust
pub fn self_test() -> Result<(), Vec<SelfTestFailure>> {
    let mut failures = Vec::new();
    for meta in CATALOG {
        let fixture = Fixture::load(meta.id);
        let bad = (check(meta.id))(&fixture.bad, &fixture.ctx);
        let good = (check(meta.id))(&fixture.good, &fixture.ctx);
        if !matches!(bad, Verdict::Fail(_)) {
            failures.push(SelfTestFailure::accepted_bad(meta.id));
        }
        if !matches!(good, Verdict::Pass) {
            failures.push(SelfTestFailure::rejected_good(meta.id));
        }
        let mutated = fixture.mutate();
        if matches!((check(meta.id))(&mutated, &fixture.ctx), Verdict::Pass) {
            failures.push(SelfTestFailure::mutation_survived(meta.id));
        }
    }
    if failures.is_empty() { Ok(()) } else { Err(failures) }
}
```

Pontos de implementação que não são estilo:

- `Status` não tem `NotRun`; `not_run` é lista separada, como no schema.
- `is_green()` só é verdadeiro para `Pass`; `Waived` e `NotVerified` não são verde.
- O relatório é serializado por um adaptador (`serde`), não pelo contrato. O schema
  [`specs/gate-report.schema.json`](../specs/gate-report.schema.json) é a forma aceita.
- `ms` é a única medida não determinística; ela não entra em golden.
- O artefato entra por referência (`&Artifact`); nenhum gate clona a árvore.
- Nenhum gate escreve. O runner relata; o efeito é de outro papel.
- Um teste de totalidade garante que todo `GateId` tem exatamente um `GateMeta`, sem duplicata e
  sem gate fora da ordem.
- `GateId` e `CATALOG` são a mesma decisão em dois lugares; o teste os mantém juntos.

Layout de módulo compatível com [03](03-modelo-de-modulo.md):

```text
gate/
├── MODULE.md
├── contract.rs              # GateId, GateMeta, Status, Verdict, GateReport
├── catalog.rs               # CATALOG ordenado + teste de totalidade
├── run_gates.rs             # o único run()
├── self_test.rs             # bad/good + mutação
├── check_manifest_valid.rs
├── check_boundary_imports.rs
└── ...
```

## 9. Critério de existência

Um gate novo entra com oito artefatos:

1. sinal observável;
2. erro acionável com arquivo, linha e próximo passo;
3. população beneficiada;
4. teste de remoção;
5. medição de linha de base;
6. contraexemplo versionado (`bad`/`good`);
7. teto de afirmação (`not_proven` e `ceiling`);
8. dono e versão.

Além deles: decisão em [18](18-decisoes-registradas.md) ligada ao diff, camada e gatilho
declarados, e custo dentro do orçamento de `verify --strict`. Faltando qualquer um, o gate não está
pronto; ele não vira verde por ausência de pergunta.

## 10. O que ele nunca prova

- que a regra de domínio é a correta para o mundo;
- que todas as populações usam o produto;
- que o sistema resiste a ataque real;
- que a ergonomia é boa para todos;
- que a intenção do requisitante foi cumprida;
- que o próprio gate cobre todos os modos de falha.

O que ele prova: a afirmação declarada, no artefato declarado, sob o oráculo declarado, com o teto
declarado. O resto continua em [25](25-limites-e-verificacao-humana.md) e na liberação humana.

---

[02 — Princípios de forma](02-principios.md) · [04 — Contrato e CLI](04-contrato-e-cli.md) ·
[19 — Catálogo de gates](19-catalogo-de-gates.md) · [20 — CLI e operação](20-cli-e-operacao.md) ·
[25 — Limites e verificação humana](25-limites-e-verificacao-humana.md) · [28 — Ergonomia](28-ergonomia.md)
