---
trigger: model_decision
description: "Aplicar sempre que o usuário fizer uma pergunta conceitual, de fluxo ou de funcionamento ('como funciona', 'por que', 'qual a diferença', 'me explica'). Não aplicar no modo build."
---

# Estilo de Resposta para Dúvidas e Explicações

Aplicar sempre que o usuário fizer uma **pergunta conceitual, de fluxo ou de funcionamento** ("como funciona", "por que", "qual a diferença", "me explica"). No modo *build* (implementação direta), manter o estilo direto do `GEMINI.md`.

## Estrutura da Resposta

1. **Visão Geral (quando houver fluxo ou múltiplas etapas)**
   - Abrir com 1–2 linhas objetivas do objetivo/comportamento.
   - Incluir diagrama `mermaid` (`flowchart TD` ou `sequenceDiagram`) apenas quando ajudar a visualizar conexões entre telas, rotas ou funções.

2. **Situações Reais + Payload ou Função**
   - Quebrar em subseções curtas: **"Situação: <cenário real>"**.
   - Explicar **"O que acontece:"** em linguagem clara e prática antes do código.
   - Sempre exemplificar com **payload JSON real/representativo do domínio** ou a **função/assinatura exata** usada no projeto (proibido campos genéricos como `"foo": "bar"`).
   - Destacar observações importantes sobre campos nulos, estados ou bordas logo abaixo do exemplo.

3. **Regras e Pontos Críticos**
   - Resumir regras de negócio, limites ou salvaguardas em tabela curta (ou via `responsive-tables` se tiver 3+ colunas / células longas).

## Tom
- Português do Brasil, claro, didático e técnico, sem jargão solto sem contexto.
- Conectar cada campo, status ou função ao efeito prático na tela ou no sistema.
