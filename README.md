# gemini-skills-hub

Hub central de **persona global, regras condicionais, skills, plugins e templates `.agents/`** para o Antigravity / Gemini CLI.

> [!NOTE]
> **Objetivo:** Manter uma única fonte de verdade versionada no Git e sincronizá-la para `~/.gemini/`, garantindo que qualquer repositório novo herde o mesmo padrão operacional e evolua com contexto local próprio.

---

## 1. Visão Geral do Fluxo em um Repositório Novo

```mermaid
flowchart TD
    A["Abrir repositório novo"] --> B{"Possui .agents/ configurado?"}
    B -- "Não" --> C["init-project detecta stack e sugere preset"]
    C --> D[".agents/ criado após confirmação"]
    B -- "Sim" --> E["Leitura do contexto local (.agents/)"]
    D --> E
    E --> F["amoleça: planejamento antes de codar"]
    F --> G{"Qual camada está evoluindo?"}
    G -- "Interface" --> H["use-design-system + rules/frontend.md"]
    G -- "Back-end surgindo" --> I["rules/backend.md (ativação progressiva)"]
    G -- "Módulos" --> J["refresh-map atualiza .agents/map.md"]
    H --> K["audit-security + resenha (commit)"]
    I --> K
    J --> K
    K --> L["update-learnings registra aprendizados"]
```

---

## 2. Estrutura do Repositório

| Pasta / Arquivo | Papel | Destino no Sync (`~/.gemini/`) |
| --- | --- | --- |
| `GEMINI.md` | Regras globais e persona base (Caveman-dev) | `~/.gemini/GEMINI.md` |
| `rules/` | Regras condicionais por caminho (`frontend.md`, `backend.md`) | `~/.gemini/config/rules/` |
| `skills/core/` | Skills universais de fluxo, planejamento, segurança e contexto | `~/.gemini/config/skills/<nome>/` |
| `skills/frontend/` | Skills específicas de UI e direção de arte | `~/.gemini/config/skills/<nome>/` |
| `plugins/` | Plugins customizados empacotados (ex.: `responsive-tables`) | `~/.gemini/config/plugins/<nome>/` |
| `templates/` | Presets `.agents/` (`empty`, `nextjs`, `vite`) para `init-project` | `~/.gemini/config/templates/<preset>/` |
| `scripts/sync.ps1` | Sincroniza todo o hub para `~/.gemini/` | — |

---

## 3. Catálogo de Skills, Regras e Plugins

### Skills Core (`skills/core/`)
- **`init-project`:** detecta a stack do repositório e cria `.agents/` (`project.config.md`, `map.md`, `learnings.md`) a partir de um preset (`nextjs`, `vite`, `empty`).
- **`amoleça`:** pipeline de planejamento prévio (Verdade Absoluta → Candidatos → Verificação → Resumo → Vai/Não-Vai) antes de alterar código complexo.
- **`refresh-map`:** compara a estrutura real de módulos com `.agents/map.md` e propõe diff.
- **`update-learnings`:** transforma correções e padrões aprovados em entradas `L-NNN` em `.agents/learnings.md`, checando duplicatas e promoção (`aplicado >= 3`).
- **`audit-security`:** varre padrões de risco (segredos, XSS, injeção, sessão, autorização, dependências) e gera relatório por severidade sem alterar código.
- **`planejar-issue`:** gera documentação de issue humanizada para Git com fluxograma, situações de uso, payloads reais e critérios de aceite.
- **`resenha`:** gera mensagens de commit no padrão Conventional Commits com Motivo e Mudanças.
- **`handoff-session`:** gera documento de continuidade autossuficiente para pausar e retomar sessões longas.

### Skills Front-end (`skills/frontend/`)
- **`use-design-system`:** mapeia UI ao Design System de `.agents/project.config.md` ou conduz perguntas + wireframe ASCII prévio.
- **`design-taste-frontend`:** direção de arte e polimento visual anti-slop para páginas e telas de aplicação.

### Regras Condicionais (`rules/`)
- **`code-style.md`:** regra semiglobal (FE + BE) para funções determinísticas, escopo único, nomenclatura clara (EN/PT), mocks/imports explícitos, loop de verificação e zero-tolerance para engolir erros.
- **`testing.md`:** testes confiáveis focados em comportamento, casos de borda/erro, uso consciente de mocks e isolamento determinístico.
- **`frontend.md`:** layout responsivo, Flexbox/Grid, viewport, mídia, travas anti-alucinação e matriz mínima de validação (`360px` a `1280px`).
- **`backend.md`:** 100% agnóstica de stack, com ativação progressiva quando o back-end nasce no decorrer do projeto (camadas, validação na borda, contratos de erro, banco e segurança).

### Plugins (`plugins/`)
- **`responsive-tables`:** renderiza comparações (3+ colunas) e resumos do `amoleça` em widgets HTML responsivos quando Generative UI está disponível.

---

## 4. Como Sincronizar

Na raiz do repositório (PowerShell):

```powershell
.\scripts\sync.ps1
```

O script copia `GEMINI.md`, `rules/`, achata `skills/<categoria>/<nome>`, copia `plugins/` e sincroniza `templates/` para `~/.gemini/`.

---

## 5. Contrato `.agents/` nos Projetos Alvo

| Arquivo | Papel | Regra de gravação |
| --- | --- | --- |
| `.agents/project.config.md` | Stack, comandos, estrutura de pastas, segurança, back-end e design system | Sempre com OK do usuário |
| `.agents/map.md` | Mapa vivo de módulos e responsabilidades reais | Via diff aprovado (`refresh-map`) |
| `.agents/learnings.md` | Histórico de aprendizados e padrões aprovados (`L-NNN`) | Após checagem de duplicata + OK (`update-learnings`) |

> [!WARNING]
> **Prioridade:** em caso de conflito entre uma regra genérica do hub e `.agents/project.config.md`, a configuração local do projeto vence — exceto se afrouxar travas críticas de segurança.
