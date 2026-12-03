---
name: init-project
description: Use ao iniciar em um repositório sem `AGENTS.md` / `.agents/`, quando o usuário pedir para configurar/inicializar o contexto do projeto, ou para recriar `AGENTS.md`, `project.config.md`, `map.md` e `learnings.md` a partir de um preset (`empty`, `nextjs`, `vite`). Grava somente com OK.
---

# init-project

Define e cria `AGENTS.md` + `.agents/` na raiz do projeto com carregamento automático via `@include` nativo do Antigravity e contrato lido pelas demais skills (`refresh-map`, `update-learnings`, `audit-security`, `use-design-system`).

## Contrato `AGENTS.md` + `.agents/`

| Arquivo | Papel | Carregamento / Consumidores |
| --- | --- | --- |
| `AGENTS.md` | Ponto de entrada sempre ativo na raiz; injeta config e learnings via `@[label](path)` e aponta `@.agents/map.md` | Auto-carregado pelo Antigravity em toda sessão |
| `.agents/project.config.md` | Stack, comandos (`lint`/`typecheck`/`test`), travas determinísticas, estrutura, segurança e design system | Inline via `AGENTS.md` + lido pelas skills |
| `.agents/learnings.md` | Registro enxuto de padrões aprovados e correções recorrentes (`L-NNN`) | Inline via `AGENTS.md` + `update-learnings` |
| `.agents/map.md` | Mapa de módulos e responsabilidades reais do projeto | Lido sob demanda + `refresh-map` |

## Presets disponíveis

Localizados em `~/.gemini/config/templates/<preset>/` (ou `templates/<preset>/` no repo central):
- `nextjs` — projetos Next.js (App Router + Tailwind + TypeScript + travas ESLint/TS).
- `vite` — projetos Vite + React + Tailwind + TypeScript + travas ESLint/TS.
- `empty` — projetos genéricos, backend, CLI ou stack customizada.

## Passos

1. **Verificar estado atual.** Checar se `AGENTS.md` e/ou `.agents/` já existem na raiz do projeto.
   - Se já existirem: listar os arquivos presentes e perguntar antes de qualquer alteração (`1. mesclar faltantes sem apagar conteúdo existente (recomendada)` / `2. sobrescrever` / `3. cancelar`).
   - Se `AGENTS.md` já existir com instruções próprias do time: na opção mesclar, preservar o texto existente e apenas anexar ao final os includes `@[Project Config](.agents/project.config.md)` e `@[Active Learnings](.agents/learnings.md)`.
2. **Detectar stack e sugerir preset.** Inspecionar a raiz (`package.json`, `next.config.*`, `vite.config.*`, `tsconfig.json`, `eslint.config.*` / `.eslintrc.*`, `tailwind.config.*`, `src/` ou `app/`):
   - `next` em `package.json` ou `next.config.*` → sugerir `nextjs`.
   - `vite` em `package.json` ou `vite.config.*` → sugerir `vite`.
   - Caso contrário → sugerir `empty`.
3. **Coletar apenas o que não foi detectado.** No máximo 3 perguntas curtas (ex.: objetivo do projeto, se há design system definido, restrições de segurança específicas). Nunca perguntar o que já está explícito no código (`scripts` de `package.json`, `strict` no `tsconfig.json`, etc.).
4. **Montar proposta.** Carregar o preset escolhido, preencher os campos detectados (nome, stack, comandos reais de `package.json` para `dev`/`build`/`typecheck`/`lint`/`test`, caminhos de `src/`/`app/`) e manter como `<a confirmar>` o que não puder ser inferido.
5. **Mostrar resumo e aguardar OK.** Exibir os arquivos a criar/mesclar e os campos preenchidos vs `<a confirmar>`. Não gravar sem confirmação.
6. **Gravar com OK.** Criar/mesclar `AGENTS.md`, `.agents/project.config.md`, `.agents/map.md` (com data do dia) e `.agents/learnings.md`. Respeitar o limite de `24 KB` somado no `AGENTS.md` expandido.
7. **Próximo passo opcional.** Se o projeto já tiver código-fonte relevante, sugerir rodar `refresh-map`; se faltarem regras ESLint das travas determinísticas (`ban-ts-comment`, `no-empty`), informar em 1 linha sem instalar pacotes por conta própria.

## Saída esperada

```
[init-project] preset: nextjs (detectado via package.json + next.config.ts)
  criar:
    AGENTS.md                  (auto-load de project.config.md + learnings.md e ponteiro @.agents/map.md)
    .agents/project.config.md  (stack, comandos reais, travas ESLint/TS, segurança, design system)
    .agents/map.md             (cabeçalho + estrutura base)
    .agents/learnings.md       (vazio no formato L-NNN)
  a confirmar:
    - Existe design system? (padrão: não)
    - Comando de test (nenhum script "test" em package.json)
  gravar?   1. sim (recomendada)  2. ajustar  3. cancelar
```
