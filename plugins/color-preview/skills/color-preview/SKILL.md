---
name: color-preview
description: Renderiza cores hexadecimais (#HEX), paletas e design tokens em widgets HTML visuais inline via Generative UI, com swatches reais, contraste legível e prévia opcional de tema.
---

# color-preview

Renderiza qualquer paleta, lista de tokens ou conjunto de cores hexadecimais (`#HEX`) como um widget HTML inline via **Generative UI**, para que o usuário visualize as cores reais diretamente no chat em vez de ler apenas códigos hexadecimais.

## Quando usar
- Ao propor paletas de cores, temas (claro/escuro, rotas de auth/app) ou design tokens.
- Ao revisar ou comparar cores hexadecimais (`#RRGGBB` / `#RGB`) com o usuário.

## Quando NÃO usar
- Em diffs mecânicos ou correções pontuais de CSS onde o usuário não está escolhendo nem avaliando cores.

## Como renderizar
1. Crie um arquivo HTML autocontido no diretório de artifacts da conversa (ex: `color-preview.html`) usando `write_file` com `ArtifactMetadata` (`UserFacing: true`, `RequestFeedback: false`).
2. Inclua `<script src="https://www.gstatic.com/antigravity/web/dev/tailwindcss.min.js"></script>` e use `<body class="bg-transparent text-[var(--foreground)] antialiased p-0 m-0">`.
3. Renderize um grid responsivo (`grid-cols-2 sm:grid-cols-4 gap-2`) onde cada card mostra:
   - **Swatch visual real** (`w-8 h-8 rounded-md border border-black/10` com `style="background:#HEX"`).
   - **Nome do token / papel** (`text-xs font-medium`).
   - **Código `#HEX`** (`text-xs font-mono text-[var(--muted-foreground)]`).
   - **Uso curto** (opcional, `text-[11px]`).
4. Quando houver proposta de tema/layout, adicione abaixo uma mini-prévia visual aplicando as cores reais.
5. Embuta o widget inline na resposta com:
   ```html
   <agent-embed src="file:///<artifact_dir>/color-preview.html"></agent-embed>
   ```
