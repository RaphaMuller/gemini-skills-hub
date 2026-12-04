# gemini-skills-hub

Hub central de **núcleo global (`agents-core` + persona), regras condicionais, skills, plugins e templates `.agents/`** para o Antigravity / Gemini CLI.

> [!NOTE]
> **Objetivo:** Manter uma única fonte de verdade versionada no Git e sincronizá-la com segurança para `~/.gemini/`, garantindo que qualquer repositório herde travas reais e carregue automaticamente seu contexto local via `AGENTS.md`.

---

## 1. Visão Geral do Fluxo em um Repositório Novo

```mermaid
flowchart TD
    A["Abrir repositório novo"] --> B{"Possui AGENTS.md + .agents/?"}
    B -- "Não" --> C["init-project detecta stack e sugere preset"]
    C --> D["AGENTS.md + .agents/ criados após confirmação"]
    B -- "Sim" --> E["Auto-load do contexto via AGENTS.md (@include)"]
    D --> E
    E --> F["amoleca: planejamento antes de mudanças estruturais"]
    F --> G{"Qual camada está evoluindo?"}
    G -- "Interface" --> H["use-design-system + rules/frontend.md (glob)"]
    G -- "Back-end surgindo" --> I["rules/backend.md (model_decision)"]
    G -- "Módulos" --> J["refresh-map atualiza .agents/map.md"]
    H --> K["audit-security + resenha (commit)"]
    I --> K
    J --> K
    K --> L["update-learnings registra aprendizados recorrentes"]
```

---

## 2. Estrutura do Repositório

| Pasta / Arquivo | Papel | Destino no Sync (`~/.gemini/`) |
| --- | --- | --- |
| `GEMINI.md` | Núcleo `agents-core` (`[ABSOLUTO]`) + Persona Caveman-dev | `~/.gemini/GEMINI.md` (com backup prévio) |
| `rules/` | Regras modulares com `trigger: glob` / `model_decision` | `~/.gemini/config/rules/` |
| `skills/core/` | Skills universais de fluxo, planejamento, segurança e contexto | `~/.gemini/config/skills/<nome>/` |
| `skills/frontend/` | Skills específicas de UI e direção de arte | `~/.gemini/config/skills/<nome>/` |
| `skills/_staging/` | Skills guardadas e versionadas, **ainda não padronizadas** (categorias com prefixo `_` não são sincronizadas) | — (não sincroniza) |
| `plugins/` | Plugins customizados empacotados (`responsive-tables`, `color-preview`) | `~/.gemini/config/plugins/<nome>/` |
| `templates/` | Presets `AGENTS.md` + `.agents/` (`empty`, `nextjs`, `vite`) | `~/.gemini/config/templates/<preset>/` |
| `scripts/sync.ps1` | Sincroniza o hub com backup, cópia atômica, limpeza por manifesto (`.hub-manifest.json`) e gitignore global | — |
| `scripts/install-hooks.ps1` | *(opcional)* instala hooks `post-commit`/`post-merge` que rodam o sync | — |

---

## 3. Catálogo de Skills, Regras e Plugins

### Skills Core (`skills/core/`)
- **`init-project`:** detecta a stack e cria `AGENTS.md` (com `@include` automático) + `.agents/` (`project.config.md`, `map.md`, `learnings.md`) a partir de um preset (`nextjs`, `vite`, `empty`), com opção de inicializar o MCP do Git em `.agents/plugins/git-mcp/`.
- **`amoleca`:** pipeline de planejamento prévio (Verdade Absoluta → Candidatos → Verificação → Resumo Markdown → Vai/Não-Vai) para novas features, refatorações estruturais e escopos ambíguos.
- **`refresh-map`:** compara a estrutura real de módulos (front-end e back-end) com `.agents/map.md` e propõe diff.
- **`update-learnings`:** transforma correções e padrões aprovados em entradas `L-NNN` em `.agents/learnings.md`, rastreando `recorrencias` e sugerindo promoção (`recorrencias >= 2`).
- **`audit-security`:** varre padrões de risco (segredos, XSS, injeção, sessão, autorização, dependências) e gera relatório por severidade sem alterar código.
- **`planejar-issue`:** gera documentação de issue humanizada para Git com fluxograma, situações de uso, payloads reais e critérios de aceite.
- **`resenha`:** gera mensagens de commit em inglês no padrão Conventional Commits com Why e Changes.
- **`handoff-session`:** gera documento de continuidade autossuficiente para pausar e retomar sessões longas.

### Skills Front-end (`skills/frontend/`)
- **`use-design-system`:** mapeia UI ao Design System de `.agents/project.config.md` ou conduz perguntas (`ask_question`) + wireframe ASCII prévio.
- **`design-taste-frontend`:** direção de arte e polimento visual anti-slop para páginas e telas de aplicação.

### Regras Modulares (`rules/`)
- **`code-style.md` (`trigger: glob`):** funções determinísticas, escopo único, nomenclatura clara (EN/PT), mocks/imports explícitos, loop de verificação e zero-tolerance para engolir erros.
- **`testing.md` (`trigger: glob`):** testes confiáveis focados em comportamento, casos de borda/erro, uso consciente de mocks e isolamento determinístico.
- **`frontend.md` (`trigger: glob`):** layout responsivo, Flexbox/Grid, viewport, mídia, 8 travas anti-alucinação e matriz mínima de validação (`360px` a `1280px`).
- **`backend.md` (`trigger: model_decision`):** 100% agnóstica de stack, ativada sob demanda quando rotas, services, banco ou autenticação entram em cena.
- **`explanations.md` (`trigger: model_decision`):** estilo didático e estruturado (visão geral, situações reais com payload/função do domínio e pontos críticos) ativado apenas em dúvidas conceituais ou de funcionamento.

### Plugins (`plugins/`)
- **`responsive-tables`:** renderiza comparações (3+ colunas) e resumos da `amoleca` em Markdown linear estruturado (sem HTML/abas).
- **`color-preview`:** renderiza paletas, tokens e `#HEX` em widgets visuais inline via Generative UI.

---

## 4. Como Sincronizar

Na raiz do repositório (PowerShell):

```powershell
.\scripts\sync.ps1
```

O script faz backup de `~/.gemini/GEMINI.md` em `~/.gemini/backups/`, remove apenas artefatos antigos gerenciados pelo próprio hub via `~/.gemini/config/.hub-manifest.json` (preservando skills e plugins de terceiros), copia skills/plugins/templates de forma atômica (aborta em colisão de nome de skill) e sincroniza `GEMINI.md`, `rules/`, `skills/`, `plugins/` e `templates/`. Categorias `skills/_*` são ignoradas.

> [!IMPORTANT]
> O sync copia o **working tree**, não o commit. Commite antes de considerar o estado instalado como "o do Git". Para automatizar após cada commit/merge, rode `.\scripts\install-hooks.ps1` (opcional; instala hooks em `.git/hooks/`).

### Gitignore global

O sync mantém `~/.gitignore_global` (via `core.excludesfile`) com padrões **ancorados na raiz** de cada repo: `/AGENTS.md`, `/GEMINI.md`, `/.agents/` e `.taste-skill/`. Padrões sem `/` inicial ignorariam também `plugins/*/rules/AGENTS.md` e `templates/*/AGENTS.md` deste hub.

---

## 5. Contrato `AGENTS.md` + `.agents/` nos Projetos Alvo

| Arquivo | Papel | Carregamento |
| --- | --- | --- |
| `AGENTS.md` | Ponto de entrada nativo do Antigravity na raiz do projeto | Sempre ativo; expande `project.config.md` e `learnings.md` via `@[label](path)` |
| `.agents/project.config.md` | Stack, comandos, travas de lint/typecheck, estrutura, segurança e design system | Inline automático via `AGENTS.md` |
| `.agents/learnings.md` | Padrões aprovados e correções recorrentes (`L-NNN`) | Inline automático via `AGENTS.md` |
| `.agents/map.md` | Mapa vivo de módulos e responsabilidades reais | Referenciado via `@.agents/map.md` (lido sob demanda) |

> [!WARNING]
> **Prioridade:** em caso de conflito entre uma regra genérica do hub e `.agents/project.config.md`, a configuração local do projeto vence — **nunca** afrouxando itens `[ABSOLUTO]` de segurança.
