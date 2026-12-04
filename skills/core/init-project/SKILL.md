---
name: init-project
description: Use ao iniciar em um repositório sem `AGENTS.md` / `.agents/`, quando o usuário pedir para configurar/inicializar o contexto do projeto, ou para recriar `AGENTS.md`, `project.config.md`, `map.md`, `learnings.md` e (opcionalmente) o MCP do Git a partir de um preset (`empty`, `nextjs`, `vite`). Grava somente com OK.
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
| `.agents/plugins/git-mcp/` *(opcional)* | Plugin local (`plugin.json` + `mcp_config.json`) para o servidor MCP oficial do Git (`mcp-server-git`) isolado no repositório atual | Ativo apenas no repositório atual |

## Presets disponíveis

Localizados em `~/.gemini/config/templates/<preset>/` (ou `templates/<preset>/` no repo central):
- `nextjs` — projetos Next.js (App Router + Tailwind + TypeScript + travas ESLint/TS).
- `vite` — projetos Vite + React + Tailwind + TypeScript + travas ESLint/TS.
- `empty` — projetos genéricos, backend, CLI ou stack customizada.

## Passos

1. **Verificar estado atual.** Checar se `AGENTS.md` e/ou `.agents/` já existem na raiz do projeto.
   - Se já existirem: listar os arquivos presentes e perguntar antes de qualquer alteração (`1. mesclar faltantes sem apagar conteúdo existente (recomendada)` / `2. sobrescrever` / `3. cancelar`).
   - Se `AGENTS.md` já existir com instruções próprias do time: na opção mesclar, preservar o texto existente e apenas anexar ao final os includes `@[Project Config](.agents/project.config.md)` e `@[Active Learnings](.agents/learnings.md)`.
2. **Detectar stack e sugerir preset.** Inspecionar a raiz (`README.md`, `package.json`, `pyproject.toml`, `docker-compose*`, `next.config.*`, `vite.config.*`, `tsconfig.json`, `eslint.config.*` / `.eslintrc.*`, `tailwind.config.*`, `.agents/rules/`, `src/` ou `app/`):
   - `next` em `package.json` ou `next.config.*` → sugerir `nextjs`.
   - `vite` em `package.json` ou `vite.config.*` → sugerir `vite`.
   - Caso contrário → sugerir `empty`.
3. **Coletar apenas o que não foi detectado.** No máximo 3 perguntas no total, **uma por vez**, com opções numeradas e a recomendada primeiro (ex.: objetivo do projeto, se há design system definido, restrições de segurança específicas). Se `.git/` existir na raiz e `.agents/plugins/git-mcp/mcp_config.json` ainda não existir, oferecer também a opção de inicializar o MCP do Git (`padrão: não`). Nunca perguntar o que já está explícito no código (`scripts` de `package.json`, `pyproject.toml`, `README.md`, `strict` no `tsconfig.json`, etc.).
4. **Montar proposta.** Carregar o preset escolhido, preencher os campos detectados a partir dos manifests e do `README.md` (nome, objetivo, stack, `dev`, `build`, `typecheck`, `lint`, `format`, `test`, caminhos de `src/`/`app/`) e as seções **Execução local (como subir, incluindo Docker/infra e `.env.example`)** e **Testes e tratamento de erros (erros esperados da lib/framework detectada)**, além de referenciar `.agents/rules/` se existirem. Manter como `<a confirmar>` apenas o que não puder ser inferido.
   - Se o usuário optar pelo **MCP do Git**: checar se `uvx` (ou `python`) está disponível no `PATH` (sem instalar nada). Preparar `.agents/plugins/git-mcp/plugin.json` e `.agents/plugins/git-mcp/mcp_config.json` apontando para `--repository "."` (ou o caminho absoluto do repo se o usuário preferir).
5. **Mostrar resumo e aguardar OK.** Exibir os arquivos a criar/mesclar e os campos preenchidos vs `<a confirmar>`. Não gravar sem confirmação.
6. **Gravar com OK.** Criar/mesclar `AGENTS.md`, `.agents/project.config.md`, `.agents/map.md` (com data do dia), `.agents/learnings.md` e, se aprovado, `.agents/plugins/git-mcp/` (`plugin.json` + `mcp_config.json`). Respeitar o limite de `24 KB` somado no `AGENTS.md` expandido.
7. **Mapear módulos e checar travas.** Se o projeto já tiver código-fonte relevante (`app/`, `src/`, `src/server/`, etc.), acionar `refresh-map` em seguida cobrindo **frontend e backend** para popular `.agents/map.md`. Se faltarem regras ESLint das travas determinísticas (`ban-ts-comment`, `no-empty`), informar em 1 linha sem instalar pacotes por conta própria.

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
    - Inicializar MCP do Git em .agents/plugins/git-mcp/? (padrão: não)
    - Comando de test (nenhum script "test" em package.json)
  gravar?   1. sim (recomendada)  2. ajustar  3. cancelar
```
