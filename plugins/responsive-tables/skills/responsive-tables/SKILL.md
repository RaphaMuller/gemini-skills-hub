---
name: responsive-tables
description: Renderiza comparações com 3+ colunas, matrizes de decisão e resumos de planejamento (como a Etapa 4 da skill amoleca) em Markdown linear estruturado, sem HTML ou abas.
---

# Responsive Tables & Summaries (Markdown Linear)

## Quando usar
- Comparações com **3+ colunas**, matrizes de decisão ou tabelas com células longas (paths, riscos, trade-offs).
- **Resumo Humanizado (Etapa 4)** da skill `amoleca`.
- Para tabelas simples (2 colunas curtas), manter Markdown padrão.

## Requisitos de Formatação (Markdown Linear)
1. **Sem HTML e sem diagramas:** não gerar widgets HTML, abas (`<agent-embed>`) nem blocos `mermaid`. Tudo deve ser lido de cima para baixo em Markdown puro.
2. **Cabeçalho:**
   - Título principal (`# ...`) + blockquote com `> **Objetivo:** ...`.
3. **Visão Geral em tópicos contínuos (sempre que houver contexto/análise):**
   - `1.` **Atualmente o projeto...** (estado atual observado no código).
   - `2.` **Neste ponto, a incompatibilidade/problema acontece por...** (causa prática).
   - `3.` **Por fim, a abordagem mais agradável e manutenível nessa etapa é focar em...** (direção escolhida e porquê).
4. **Frentes / Situações com exemplos reais:**
   - Subseções numeradas (`### 2.1 Situação: ...`) com `**O que acontece:**` em linguagem clara, seguidas de exemplo real (JSON, comando ou assinatura exata do projeto).
5. **Tabelas Markdown limpas:**
   - `## Arquivos Afetados` (`Arquivo | Ação | O que muda`) e `## Riscos & Limites` (`Risco | Impacto / Limite`).
   - Se o conteúdo for muito extenso, salvar como artifact `.md` (`UserFacing: true`) e apontar o link no chat.
