---
name: color-preview
description: Renderiza cores hexadecimais (#HEX), paletas e design tokens em widgets HTML visuais inline com show_widget, com swatches reais, contraste legível e prévia opcional de tema.
---

# color-preview

Renderiza qualquer paleta, lista de tokens ou conjunto de cores hexadecimais (`#HEX`) como um widget HTML inline com a ferramenta `mcp__visualize__show_widget`, para que o usuário visualize as cores reais diretamente no chat em vez de ler apenas códigos hexadecimais.

## Quando usar
- Ao propor paletas de cores, temas (claro/escuro, rotas de auth/app) ou design tokens.
- Ao revisar ou comparar cores hexadecimais (`#RRGGBB` / `#RGB`) com o usuário.

## Quando NÃO usar
- Em diffs mecânicos ou correções pontuais de CSS onde o usuário não está escolhendo nem avaliando cores.

## Como renderizar
1. Se `mcp__visualize__show_widget` estiver disponível, chamar `mcp__visualize__read_me` uma vez e depois desenhar um grid onde cada card tem:
   - **Swatch real** com a cor `#HEX`.
   - **Nome do token / papel**.
   - **Código `#HEX`**.
   - **Uso curto** (opcional).
2. Quando houver proposta de tema/layout, adicionar abaixo uma mini-prévia com as cores reais.
3. Sem a ferramenta (terminal puro): tabela Markdown com nome, `#HEX` e uso, avisando que não há amostra visual.
