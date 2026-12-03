---
name: responsive-tables
description: Renderiza comparações com 3+ colunas, matrizes de decisão e resumos de planejamento (como a Etapa 4 da skill amoleca) em widgets HTML responsivos com cores semânticas via Generative UI.
---

# Responsive Tables & Summaries

## Quando usar
- Comparações com **3+ colunas**, matrizes de decisão ou tabelas com células longas (paths, riscos, trade-offs).
- **Resumo Humanizado (Etapa 4)** da skill `amoleca` (folha estruturada em abas + blocos em coluna).
- Para tabelas simples (2 colunas curtas), manter Markdown padrão.

## Requisitos de Renderização (Generative UI)
1. **Artifact HTML**:
   - Crie o arquivo `.html` no diretório de artifacts (`<Artifact Directory Path>/<nome-semantico>.html`).
   - `ArtifactMetadata`: `UserFacing: true`, `RequestFeedback: false`.
   - **Inline vs Standalone**:
     - Em modo **Abas** (compacto, `<= 450px`–`800px`), incorpore no chat com:
       `<agent-embed src="file:///<artifact_path>/<nome-semantico>.html"></agent-embed>`
     - Se passar de `800px` sem abas, apresente como artifact standalone clicável.

2. **Tailwind & Tema (Dark/Light automático)**:
   - Script allowlisted obrigatório:
     ```html
     <script src="https://www.gstatic.com/antigravity/web/dev/tailwindcss.min.js"></script>
     ```
   - `body`: `<body class="bg-transparent text-[var(--foreground)] antialiased p-0 m-0" data-ui>`
   - **Alto contraste obrigatório:** tanto os títulos quanto as linhas internas (`º ...`) devem usar `text-[var(--foreground)]` (branco no dark / preto no light) — nunca texto interno cinza apagado difícil de ler.

3. **Estrutura Obrigatória de Blocos (Planos / `amoleca`)**:
   - **Título principal à esquerda:** `20px`, branco (`text-[var(--foreground)]`), `font-bold uppercase tracking-wide`.
   - **Blocos sempre em coluna (`flex flex-col`):**
     - **Título do bloco:** centralizado (`text-center`), branco (`text-[var(--foreground)]`), `16px`, `font-bold uppercase tracking-wider`, separado por hairline inferior.
     - **Conteúdo por tópicos hierárquicos:** sempre numerado (`1.`, `1.1.`, `2.`, `2.1.`), com o marcador **`º`** no início de cada linha descritiva referente àquele assunto.
   - **Navegação por abas (com botão `Expandir tudo`):** `Frentes & Porquê` | `Arquivos Afetados` (tabela ledger) | `Riscos & Limites`.

4. **Tipografia Legível (Obrigatório)**:
   - Título principal: `20px` (`text-[20px]`)
   - Título de bloco: `16px` (`text-[16px]`)
   - Corpo, tópicos e linhas `º`: **`15.5px`** (`text-[15.5px] leading-relaxed`)
   - Código inline (`<code>`): `13.5px` (`font-mono`)
   - Badges e headers de tabela: mínimo `12.5px` (`text-[12.5px]`), nunca menor que `12px`.

5. **Cores Semânticas por Papel de Código (Nunca Branco)**:
   - **Funções, comandos, flags e referências de código (`<code class="fn">`):** **Roxo** (`#c4b5fd` dark / `#6b21a8` light).
   - **Nomes de arquivos (`<code class="file">`):** **Azul** (`#7dd3fc` dark / `#1d4ed8` light).
   - **Caminhos e pastas (`<code class="path">`):** **Amarelo** (`#fde047` dark / `#92400e` light).
   - **Pills de status / ação:** Positivo/Novo (`#63c79a` em `#162921`), Atenção/Alterado (`#eab344` em `#2b2213`), Risco/Movido/Removido (`#f07588` em `#2d191e`), com pares claros para `html.light`.
   - **Acento de seleção (aba ativa):** Âmbar (`#e5a93c` dark / `#b45309` light) em linha de `2px`.

## Template Base (Bloco em Coluna + Cores Semânticas)
```html
<!DOCTYPE html>
<html lang="pt-BR">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <script src="https://www.gstatic.com/antigravity/web/dev/tailwindcss.min.js"></script>
  <style>
    body {
      --wm-accent: #e5a93c;
      --wm-surface-step: color-mix(in srgb, var(--foreground) 4.5%, var(--card));
      --wm-line: color-mix(in srgb, var(--foreground) 12%, transparent);
      --wm-pos-bg: #162921;  --wm-pos-ink: #63c79a;
      --wm-warn-bg: #2b2213; --wm-warn-ink: #eab344;
      --wm-neg-bg: #2d191e;  --wm-neg-ink: #f07588;
      --code-fn-ink: #c4b5fd;   --code-fn-bg: rgba(168, 85, 247, 0.14);
      --code-file-ink: #7dd3fc; --code-file-bg: rgba(56, 189, 248, 0.13);
      --code-path-ink: #fde047; --code-path-bg: rgba(234, 179, 8, 0.13);
    }
    html.light body {
      --wm-accent: #b45309;
      --wm-surface-step: color-mix(in srgb, var(--foreground) 3.5%, var(--card));
      --wm-line: color-mix(in srgb, var(--foreground) 12%, transparent);
      --wm-pos-bg: #dcfce7;  --wm-pos-ink: #14532d;
      --wm-warn-bg: #fef3c7; --wm-warn-ink: #92400e;
      --wm-neg-bg: #ffe4e6;  --wm-neg-ink: #881337;
      --code-fn-ink: #6b21a8;   --code-fn-bg: rgba(147, 51, 234, 0.10);
      --code-file-ink: #1d4ed8; --code-file-bg: rgba(37, 99, 235, 0.10);
      --code-path-ink: #92400e; --code-path-bg: rgba(217, 119, 6, 0.12);
    }
    code.fn, code.file, code.path {
      font-family: ui-monospace, SFMono-Regular, Menlo, Consolas, monospace;
      font-size: 13.5px; font-weight: 500; padding: 2px 6px; border-radius: 5px; white-space: nowrap;
    }
    code.fn   { color: var(--code-fn-ink);   background: var(--code-fn-bg); }
    code.file { color: var(--code-file-ink); background: var(--code-file-bg); }
    code.path { color: var(--code-path-ink); background: var(--code-path-bg); }
    .tone-panel { background: var(--wm-surface-step); }
    .block-header { border-bottom: 1px solid var(--wm-line); padding-bottom: 10px; margin-bottom: 14px; }
  </style>
</head>
<body class="bg-transparent text-[var(--foreground)] antialiased p-0 m-0" data-ui>
  <div class="py-1 flex flex-col gap-3.5">
    <div class="tone-panel rounded-lg p-5 flex flex-col">
      <div class="block-header text-center">
        <h3 class="text-[16px] font-bold uppercase tracking-wider text-[var(--foreground)]">
          TÍTULO DO BLOCO EM MAIÚSCULAS
        </h3>
      </div>
      <div class="space-y-3 text-[15.5px] leading-relaxed text-[var(--foreground)]">
        <div class="space-y-1">
          <div class="font-semibold">1. O que muda na prática</div>
          <div class="pl-4">º Explicação humanizada citando <code class="fn">funcao()</code> em <code class="file">arquivo.ts</code> dentro de <code class="path">src/services/</code>.</div>
          <div class="pl-4 pt-1 space-y-1">
            <div class="font-medium">1.1. Subtópico relacionado</div>
            <div class="pl-4">º Detalhe prático do comportamento esperado sem jargão desnecessário.</div>
          </div>
        </div>
      </div>
    </div>
  </div>
</body>
</html>
```
