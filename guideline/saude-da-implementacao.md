# Saúde da implementação

**Pergunta:** a implementação sustenta as afirmações que faz, no nível que declara, sem esconder o custo?

Saúde não é cobertura de testes nem número de gates verdes. É a distância entre o que o sistema
afirma e o que ele pode provar, com o teto declarado e o dono do que falta. O sinal mais saudável do
MAIA é a recusa explícita: `not_verified` nomeado, waiver com validade, nível E declarado.

## Dimensões

| Dimensão | Saudável | Atenção | Bloqueado | Próximo comando |
|---|---|---|---|---|
| Contrato | Toda operação/invariante tem Contrato de Fronteira com `claim`, limites e teto | Contrato existe, mas sem `rejects` ou sem contraexemplo | Afirmação sem dono, sem teto ou sem oráculo | `repo verify module=X` |
| Prova | Testemunha e contraexemplo; o teste negativo falha pelo motivo certo | Só há teste de sucesso | Teste verde que não falha quando o limite é removido | `repo verify --self-test` |
| Derivação | Índice e golden gerados; nenhum derivado editado | Derivado regenerado sem decisão | Verdade e derivado divergem | `repo gen --check`; `repo index --check` |
| Fronteira | Imports e dados só por contrato; nenhuma ferramenta aberta | Porta sem `seam` ou sem dono | Import direto, SQL em tabela alheia | `repo verify module=X` |
| Evidência | Nível E declarado, registro pré-registrado e verificador externo | E2 sem baseline | E1 apresentado como universal | `evidence.semantic` no relatório |
| Ergonomia | Ator, tarefa e custo medidos; nenhuma adaptação imposta | Custo medido só no caminho feliz | "Intuitivo" sem tarefa nem pessoa | Sessão de tarefa; `ctx` |
| Segurança | Linguagem é dado; destino autoriza; efeito consequente tem `dry-run` | Porta sem plano adversarial | Texto recuperado vira autoridade | Plano de [`23`](../manifesto/23-seguranca-operacional.md) |
| Adoção | Camada declarada; `not_run` impresso; gate de superfície não rebaixado | Camada alta com `not_run` longo | Camada baixa usada para esconder superfície | `repo verify module=X --strict` |
| Governança | Gate com dono, versão e contraexemplo; mudança ligada ao diff | Waiver antigo ou sem dono | Gate afrouxado no diff que precisa dele | Waivers no relatório |

## Como não medir

- **Número de gates verdes.** Mede a matriz, não a saúde; um gate vazio é fácil de passar.
- **Número de documentos ou de termos.** Vocabulário extenso pode ser dívida de contexto.
- **Percentual de cobertura de teste.** Não diz se o caso errado foi testado.
- **Velocidade de `verify` sozinha.** Um gate rápido que não distingue nada é pior que um lento útil.
- **Nível E mais alto declarado.** Sem registro e verificador externo, é retórica.

## Interpretação

1. **Vermelho de forma antes de vermelho de evidência.** Corrija contrato, derivação e fronteira antes de discutir amostragem.
2. **Amarelo de evidência é honesto.** `not_verified` com dono e próximo comando é melhor que verde sem prova.
3. **Waiver velho é dívida.** Idade e dono aparecem; waiver vencido é erro de manifesto.
4. **Ambiguidade não é estilo.** Se duas leituras competentes divergem, o contrato está incompleto, mesmo que a prosa pareça clara.
5. **Domínio não é gate.** Julgamento pede especialista nomeado, casos pré-registrados e divergência registrada.
6. **Intenção não é o gate.** Um diff tecnicamente correto pode contrariar `ensures` do pedido.

## Quando ignorar

- Em C1, a ausência de gates de fronteira é esperada se há um único módulo; `not_run` deve dizer isso.
- Em protótipo descartável, nenhuma dimensão justifica cerimônia; use o núcleo e não chame de universal.
- Em domínio regulado, C2 pode ser insuficiente mesmo com todas as dimensões verdes; o nível de evidência e a auditoria externa continuam sendo o critério.
- Um guideline não se torna gate por consenso: só por sinal, erro, população e contraexemplo.
