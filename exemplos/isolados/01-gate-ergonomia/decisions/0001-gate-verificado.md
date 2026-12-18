# 0001 — Gate de cancelamento verificado

**Gatilho:** o gate de cancelamento precisa de prova formal e de uma recusa ergonômica; um exemplo didático não pode ficar meio-implementado.

**População afetada:** quem mantém o gate, quem integra a recusa e quem opera o cancelamento.

**Alternativa real:**
- só testes de runtime: barato, mas não prova o espaço todo;
- só Verus: prova o núcleo, mas não exerce a superfície;
- gate aberto com `trait`: flexível, mas esconde o conjunto e permite extensão sem decisão.

**Escolha:** núcleo puro verificado em Verus, com `gate_spec` como fonte e `cancel_gate` refinando-a; superfície CLI não verificada, com erro estruturado, `SemanticNode` e relatório de gates.

**Consequência:** mais código e uma toolchain Verus; em troca, `Pass` tem prova de autorização, versão, estado e motivo, e o teto é declarado.

**Gatilho de reavaliação:** novo gate, novo meio de superfície ou evidência E2/E3 que mude o contrato.
