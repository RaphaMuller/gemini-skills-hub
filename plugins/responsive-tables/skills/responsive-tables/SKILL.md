---
name: responsive-tables
description: Renderiza comparações com 3+ colunas, matrizes de decisão e resumos de planejamento (como a Etapa 4 da skill amoleca) em widgets HTML responsivos com cores semânticas via Generative UI.
---

# Responsive Tables & Summaries

## Quando usar
- Comparações com **3+ colunas**, matrizes de decisão ou tabelas com células longas (paths, riscos, trade-offs).
- **Resumo Orgânico (Etapa 4)** da skill `amoleca` / `amoleça` (modo card responsivo).
- Para tabelas simples (2 colunas curtas), manter Markdown padrão.

## Requisitos de Renderização (Generative UI)
1. **Artifact HTML**:
   - Crie o arquivo `.html` no diretório de artifacts (`<Artifact Directory Path>/tabela.html` ou nome semântico).
   - `ArtifactMetadata`: `UserFacing: true`, `RequestFeedback: false`.
   - **Inline vs Standalone**:
     - Se altura estimada `<= 450px` (máximo `800px`), incorpore no chat com:
       `<agent-embed src="file:///<artifact_path>/tabela.html"></agent-embed>`
     - Se maior que `800px`, apresente como artifact standalone com link clicável.

2. **Tailwind & Tema**:
   - Script allowlisted obrigatório:
     ```html
     <script src="https://www.gstatic.com/antigravity/web/dev/tailwindcss.min.js"></script>
     ```
   - `body`:
     ```html
     <body class="bg-transparent text-[var(--foreground)] antialiased p-0 m-0">
     ```

3. **Cores Semânticas (CSS Variables)**:
   - Positivo / Baixo risco: `var(--success)`
   - Mediano / Atenção: `var(--warning)`
   - Negativo / Alto risco / Breaking: `var(--error)`
   - Superfície e borda: `var(--card)` e `var(--card-border)`

4. **Layout Responsivo e Tipografia**:
   - **Tamanho de texto legível (Obrigatório):** Nunca use `text-[11px]` ou `text-xs` para texto principal. Use `text-sm` (`14px`) ou `text-base` (`16px`) para corpo, listas e células; `text-base` (`16px`) para títulos de card; e no mínimo `text-xs` (`12px`) apenas para badges e rodapés discretos.
   - **Modo Cards** (ideal para Resumo Orgânico / comparações ricas): em planos e textos longos, prefira coluna única (`flex flex-col gap-3` ou `grid-cols-1`); para comparações curtas, `grid grid-cols-1 sm:grid-cols-2 md:grid-cols-3 gap-3`.
   - **Modo Tabela** (matrizes densas): container `overflow-x-auto rounded-lg border border-[var(--card-border)] bg-[var(--card)]` com cabeçalhos e badges em `whitespace-nowrap`.
   - Badges semânticos usando `color-mix(in srgb, var(--success) 15%, transparent)` para fundo e `var(--success)` (ou `--warning` / `--error`) para texto/borda.

## Template Base (Card Responsivo)
```html
<!DOCTYPE html>
<html lang="pt-BR">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <script src="https://www.gstatic.com/antigravity/web/dev/tailwindcss.min.js"></script>
</head>
<body class="bg-transparent text-[var(--foreground)] text-sm leading-relaxed antialiased p-0 m-0">
  <div class="flex flex-col gap-3 p-1">
    <div class="rounded-lg border border-[var(--card-border)] bg-[var(--card)] p-4 flex flex-col gap-2">
      <div class="flex items-center justify-between gap-2">
        <span class="font-semibold text-base">Opção A</span>
        <span class="text-xs font-medium px-2.5 py-0.5 rounded whitespace-nowrap"
              style="color: var(--success); background: color-mix(in srgb, var(--success) 15%, transparent);">
          Recomendado
        </span>
      </div>
      <p class="text-sm opacity-90">Descrição concisa dos trade-offs.</p>
    </div>
  </div>
</body>
</html>
```
