# guideline/ — leitura consultiva

`guideline/` ajuda a interpretar a saúde de uma implementação frente à filosofia MAIA. Não obriga:
nenhum gate nasce daqui sem passar pela regra de conversão de
[`02`](../manifesto/02-principios.md) e pela matriz de
[`19`](../manifesto/19-catalogo-de-gates.md).

`specs/` é o irmão normativo: o que uma implementação **deve** cumprir. A separação é deliberada:

| Pasta | Natureza | Pergunta |
|---|---|---|
| `specs/` | Normativa | Isto está conforme a forma aceita? |
| `guideline/` | Consultiva | Isto está saudável frente ao que a filosofia quer? |

## Como ler um guideline

Cada guideline traz:

1. **Pergunta** — o que se quer saber.
2. **Sinais** — o que se observa, com comando quando existe.
3. **Interpretação** — o que o sinal costuma significar.
4. **Próximo passo** — a ação barata que reduz a dúvida.
5. **Quando ignorar** — o contexto em que o sinal não se aplica.

Guideline não produz selo. Um sinal amarelo pode ser o preço correto de um domínio; um sinal verde
pode conviver com exclusão não medida. A leitura é sempre qualificada pelo nível E declarado e pela
camada de adoção.

## Índice

| Guideline | Pergunta central |
|---|---|
| [`saude-da-implementacao.md`](saude-da-implementacao.md) | A implementação sustenta as afirmações que faz, no nível que declara? |
| [`ambiguidade-dominio-intencao.md`](ambiguidade-dominio-intencao.md) | Os problemas caros têm oráculo, testemunha e contraexemplo? |
