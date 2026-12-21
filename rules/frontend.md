---
trigger: glob
globs: "**/*.tsx, **/*.jsx, **/*.css"
description: "Somente em repositórios de sites ou web apps. Regras genéricas de layout responsivo, Flexbox/Grid, mídia, viewport, posicionamento absolute e travas anti-alucinação para projetos React + HTML semântico + Tailwind."
---

# Regras: Front-end e Layout Responsivo (React + HTML Semântico + Tailwind)

## Escopo: somente sites e web apps

Antes de aplicar qualquer item, confirmar que o repositório é um site, webpage ou web app (preset `nextjs` ou `vite` no `project.config.md`, ou páginas servidas por `next` ou `vite`). Em qualquer outro caso (vídeo com Remotion, CLI, biblioteca, back-end), **ignorar este arquivo inteiro**, mesmo ao editar `.tsx`.

Regra genérica e portável para UI responsiva. Em caso de regra específica do projeto (`project.config.md`), a configuração local prevalece.

## Roteador de UI (Mentor)
- **Criar ou alterar UI (página, seção, componente):** Acionar a skill `use-design-system` (mapeamento ao Design System existente ou perguntas + wireframe ASCII prévio).
- **Direção de arte / redesign visual:** Acionar a skill `design-taste-frontend`.
- **Princípios obrigatórios:** Escala tipográfica por papel, HTML semântico, acessibilidade (A11y) e estados `loading` / `error` / `empty`.

## 1. Container e Eixo Horizontal

- Container externo controla largura máxima e respiro lateral (`w-full max-w-* px-*`).
- Componentes filhos preenchem a largura do container com `w-full` (ou colunas de `grid`).
- Nunca usar `flex-1` em `flex-col` esperando controle de largura; `flex-1` atua apenas no eixo principal.

## 2. Flexbox (`flex-col`, `flex-row`, `flex-1`, `shrink-0`)

- **`flex-1`:** usar somente quando o container pai possui dimensão definida naquele eixo; blocos fixos irmãos devem declarar `shrink-0` explicitamente.
- **Prevenção de overflow silencioso:** todo container `flex-1` com conteúdo interno variável ou rolável exige `min-h-0` (em `flex-col`) ou `min-w-0` (em `flex-row`).
- **`flex-row` no mobile:** listas, filtros e grupos de badges devem usar `flex-wrap` + `gap-*`, ou `min-w-0` + `truncate`, para nunca gerar scroll horizontal em `360px`.

## 3. Grid Responsivo

- Sempre mobile-first (`grid-cols-1`), escalando colunas via breakpoints (`md:grid-cols-*`, `lg:grid-cols-*`).
- Preferir `grid` a `flex-row` quando colunas precisarem manter simetria proporcional independente do volume de texto.

## 4. Viewport (`svh` / `screen` vs `h-auto`)

- **Mobile (`base` / `sm`):** usar `min-h-svh h-auto` (altura livre) ou aplicar `overflow-y-auto` explícito no container quando houver trava de altura.
- **Desktop (`md:` / `lg:`):** travamento em 1 tela (`h-svh`, `h-screen`) só é seguro se o conteúdo couber também em viewports baixas (`1280x720`) ou tiver área interna rolável (`min-h-0 overflow-y-auto`).
- Nunca depender de `h-full` em um filho esperando altura de tela quando algum ancestral estiver com `h-auto`.

## 5. Mídia e Proporção (`img`, `aspect-*`, `object-*`)

- No mobile, a largura comanda a mídia (`w-full` + `aspect-*`, ou `w-full flex-1 min-h-*`).
- **Proibido** combinar `w-auto + aspect-* + flex-1` dentro de `flex-col` quando o espaço vertical for limitado (reduz a largura proporcionalmente à altura comprimida).
- Fotos reais usam `object-cover` (ou `object-contain` para logos, ícones e diagramas). **Proibido** `object-fill` em imagens responsivas.

## 6. Posicionamento (`relative` / `absolute`) e Badges

- Todo elemento `absolute` (selos, fitas, badges sobre mídia) exige container `relative` pai com largura mínima garantida no menor breakpoint.
- Badges curtos usam `whitespace-nowrap`; rótulos dinâmicos sobre mídia usam `max-w-[calc(100%-1rem)] truncate`.
- Validar colisão de elementos `absolute` com o conteúdo adjacente em `360px` de largura.

## 7. Travas Anti-Alucinação (Padronização Obrigatória)

- **Tipografia por papel:** usar somente classes da escala de `.agents/project.config.md` com breakpoints Tailwind (`text-2xl md:text-3xl lg:text-4xl`). **Proibido** `text-[13px]`, `leading-[1.15]` ou pular níveis de heading (`h1` → `h4`).
- **Cores e contraste:** usar apenas tokens semânticos do projeto (`primary`, `surface`, `muted`, `danger`, etc.) com contraste mínimo WCAG AA. **Proibido** hex solto (`bg-[#...]`, `text-[#...]`).
- **Espaçamento e ritmo:** usar somente a escala padrão Tailwind (`2`, `3`, `4`, `6`, `8`...). Espaçamento entre irmãos sempre via `gap-*` no pai, nunca `mt-*`/`mb-*` espalhados nos filhos. **Proibido** `p-[18px]`, `gap-[13px]`.
- **Dimensões e breakpoints:** sempre mobile-first (`base` → `sm:` → `md:` → `lg:` → `xl:`). Larguras via `w-full` + `max-w-*` ou `grid`. **Proibido** `w-[420px]`, `h-[600px]`, `min-[...px]:` ou misturar `max-md:` com mobile-first.
- **Camadas (`z-index`):** escala fixa — base (`z-0`), sticky/header (`z-10`), dropdown/popover (`z-20`), modal/drawer (`z-30`), toast (`z-40`). **Proibido** `z-[9999]` ou `z-50` indiscriminado.
- **Raios e sombras:** limitar a 2–3 níveis consistentes (`rounded-md` controles, `rounded-xl` cards, `rounded-full` pills) e sombras nativas (`shadow-sm`/`md`/`lg`). **Proibido** `rounded-[11px]` ou `shadow-[...]`.
- **Estados e A11y:** ações sempre em `<button>`/`<a>` (nunca `div onClick`); `focus-visible:ring-*` obrigatório; área clicável mínima `min-h-11` (`44px`) no mobile; dados assíncronos cobrem `loading`, `error` e `empty`.
- **Sem UI extra (anti scope-creep):** proibido inventar badges ("Novo", "Pro"), ícones decorativos, subtítulos ou blocos não solicitados no pedido/layout aprovado.

## 8. Matriz Mínima de Validação

Antes de considerar um layout responsivo pronto, verificar comportamento estrutural em:
- `360x640` / `375x667` (mobile estreito/baixo com barras do navegador)
- `430x932` (mobile alto)
- `768x1024` (tablet)
- `1280x720` (desktop compacto)
