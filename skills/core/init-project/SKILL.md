---
name: init-project
description: Use ao iniciar em um repositório sem `.agents/`, quando o usuário pedir para configurar/inicializar o contexto do projeto, ou para recriar `project.config.md`, `map.md` e `learnings.md` a partir de um preset (`empty`, `nextjs`, `vite`). Grava somente com OK.
---

# init-project

Define e cria a pasta `.agents/` na raiz do projeto com o contrato lido pelas demais skills (`refresh-map`, `update-learnings`, `audit-security`, `use-design-system`).

## Contrato `.agents/`

| Arquivo | Papel | Consumidores |
| --- | --- | --- |
| `.agents/project.config.md` | Stack, comandos, estrutura de pastas, caminhos de contexto, segurança e design system | `refresh-map`, `update-learnings`, `audit-security`, `use-design-system` |
| `.agents/map.md` | Mapa de módulos e responsabilidades reais do projeto | `refresh-map` |
| `.agents/learnings.md` | Registro evolutivo de correções e padrões aprovados (`L-NNN`) | `update-learnings` |

## Presets disponíveis

Localizados em `~/.gemini/config/templates/<preset>/.agents/` (ou `templates/<preset>/.agents/` no repo central):
- `nextjs` — projetos Next.js (App Router + Tailwind + TypeScript).
- `vite` — projetos Vite + React + Tailwind + TypeScript.
- `empty` — projetos genéricos, backend, CLI ou stack customizada.

## Passos

1. **Verificar estado atual.** Checar se `.agents/` já existe na raiz do projeto.
   - Se já existir: listar os arquivos presentes e perguntar antes de qualquer alteração (`1. mesclar faltantes (recomendada)` / `2. sobrescrever` / `3. cancelar`).
2. **Detectar stack e sugerir preset.** Inspecionar a raiz (`package.json`, `next.config.*`, `vite.config.*`, `tsconfig.json`, `tailwind.config.*`, `src/` ou `app/`):
   - `next` em `package.json` ou `next.config.*` → sugerir `nextjs`.
   - `vite` em `package.json` ou `vite.config.*` → sugerir `vite`.
   - Caso contrário → sugerir `empty`.
3. **Coletar apenas o que não foi detectado.** No máximo 3 perguntas curtas (ex.: nome/objetivo do projeto, se há design system definido, restrições de segurança específicas). Nunca perguntar o que já está explícito no código.
4. **Montar proposta.** Carregar o preset escolhido, preencher os campos detectados (nome, stack, comandos de `package.json`, caminhos reais de `src/`/`app/`) e manter como `<a confirmar>` o que não puder ser inferido.
5. **Mostrar resumo e aguardar OK.** Exibir os arquivos a criar/atualizar e os campos preenchidos vs `<a confirmar>`. Não gravar sem confirmação.
6. **Gravar com OK.** Criar `.agents/project.config.md`, `.agents/map.md` (com data do dia) e `.agents/learnings.md`.
7. **Próximo passo opcional.** Se o projeto já tiver código-fonte relevante, sugerir rodar `refresh-map` para popular `.agents/map.md`.

## Saída esperada

```
[init-project] preset: nextjs (detectado via package.json + next.config.ts)
  criar:
    .agents/project.config.md  (stack, comandos, estrutura, segurança, design system)
    .agents/map.md             (cabeçalho + estrutura base)
    .agents/learnings.md       (vazio no formato L-NNN)
  a confirmar:
    - Existe design system? (padrão: não)
    - Política de autenticação/sessão (padrão: httpOnly cookie)
  gravar?   1. sim (recomendada)  2. ajustar  3. cancelar
```
