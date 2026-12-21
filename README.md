# gemini-skills-hub

> **Objetivo:** Manter uma única fonte de verdade versionada no Git para regras globais, skills, plugins e templates `.agents/`, sincronizando tudo com segurança para `~/.gemini/`.

---

## 1. O que é e por que existe

Este repositório centraliza o comportamento padrão do Antigravity / Gemini CLI entre todos os seus projetos. Em vez de copiar regras e prompts manualmente a cada repositório novo, você versiona tudo aqui e sincroniza para a máquina local.

### 1.1 O problema sem um hub central
- Cada projeto acaba com regras diferentes, desatualizadas ou esquecidas.
- Ajustes de fluxo (como planejamento, commits ou segurança) precisam ser repetidos manualmente.

### 1.2 A solução
- Um núcleo global (`GEMINI.md`) com travas de segurança `[ABSOLUTO]` e persona enxuta.
- Regras modulares carregadas sob demanda (`rules/`), skills reutilizáveis (`skills/`), plugins (`plugins/`) e templates de inicialização (`templates/`).

---

## 2. Como funciona na prática

O fluxo do dia a dia segue uma ordem previsível: o repositório recebe contexto local, mudanças não triviais passam por planejamento antes de virar código e, no final, o que foi aprendido volta para o projeto.

### 2.1 Repositório novo (`init-project`)
- Ao abrir um projeto sem `AGENTS.md` e `.agents/`, a skill `init-project` detecta a stack e sugere um preset (`nextjs`, `vite` ou `empty`).
- Após confirmação, cria `AGENTS.md` (com `@include` automático) e `.agents/` (`project.config.md`, `map.md`, `learnings.md`).

### 2.2 Planejamento antes do código (`fluxo-dev`)
- Para novas features, refatorações estruturais, mudanças de API/banco, UI nova ou pedidos ambíguos, a `fluxo-dev` entra antes de qualquer edição.
- Ela lê o código real primeiro e conduz as fases com duas paradas de confirmação (`Contexto → Problema → Situações → Abordagem → Arquivos/Riscos → Decisões → Aceite → Gate`), gerando a saída no `modo: plano` (interno) ou `modo: issue` (GitLab/handoff) formatada via `responsive-tables`.

### 2.3 Entrega, segurança e aprendizado
- **Mapeamento:** `refresh-map` mantém `.agents/map.md` alinhado quando módulos são criados, movidos ou removidos.
- **Segurança e commit:** `audit-security` varre padrões de risco sem alterar código e `resenha` gera commits em Conventional Commits.
- **Aprendizado contínuo:** `update-learnings` registra correções e padrões em `.agents/learnings.md` (`L-NNN`).

---

## 3. Estrutura e sincronização

O repositório separa o que é global, o que é modular e o que é template de projeto, usando um script PowerShell para espelhar tudo em `~/.gemini/` sem perder arquivos locais.

### 3.1 Mapa de pastas

| Pasta / Arquivo | Papel | Destino no Sync (`~/.gemini/`) |
|---|---|---|
| `GEMINI.md` | Núcleo `agents-core` (`[ABSOLUTO]`) + Persona | `~/.gemini/GEMINI.md` (com backup prévio) |
| `rules/` | Regras modulares (`glob` / `model_decision`) | `~/.gemini/config/rules/` |
| `skills/core/` | Skills universais de fluxo, segurança e contexto | `~/.gemini/config/skills/<nome>/` |
| `skills/frontend/` | Skills de UI e direção de arte | `~/.gemini/config/skills/<nome>/` |
| `plugins/` | Plugins empacotados (`responsive-tables`, `color-preview`) | `~/.gemini/config/plugins/<nome>/` |
| `templates/` | Presets `AGENTS.md` + `.agents/` (`empty`, `nextjs`, `vite`) | `~/.gemini/config/templates/<preset>/` |
| `scripts/sync.ps1` | Sincronização com backup, cópia atômica e manifesto | — |
| `scripts/install-hooks.ps1` | Instala hooks Git opcionais (`post-commit` / `post-merge`) | — |

### 3.2 Como o `sync.ps1` funciona
- Faz backup do `GEMINI.md` atual antes de sobrescrever.
- Copia apenas as categorias ativas (pastas com prefixo `_`, como `_staging`, não são sincronizadas).
- Controla remoções via `.hub-manifest.json` para limpar skills/regras antigas sem apagar configurações de terceiros.

### 3.3 Hooks opcionais
- `scripts/install-hooks.ps1` configura `post-commit` e `post-merge` para rodar o `sync.ps1` automaticamente após alterações no hub.

---

## 4. Catálogo atualizado

Todas as peças do hub são independentes e acionadas conforme a necessidade da tarefa.

### 4.1 Skills Core (`skills/core/`)
- **`fluxo-dev`:** planejamento progressivo em 8 fases, com duas paradas de confirmação antes de codificar (`modo: plano` ou `modo: issue`).
- **`init-project`:** inicializa `AGENTS.md` + `.agents/` a partir de um preset.
- **`refresh-map`:** sincroniza `.agents/map.md` com a estrutura real de módulos.
- **`update-learnings`:** registra aprendizados recorrentes (`L-NNN`) em `.agents/learnings.md`.
- **`audit-security`:** auditoria de risco (segredos, XSS, injeção, sessão, autorização) sem alterar código.
- **`resenha`:** gera mensagens de commit em inglês (ou no idioma do projeto) no padrão Conventional Commits.
- **`handoff-session`:** cria documento de continuidade autossuficiente para retomar sessões longas.

### 4.2 Skills Front-end (`skills/frontend/`)
- **`use-design-system`:** em sites e web apps, mapeia componentes ao Design System do projeto ou conduz wireframe ASCII prévio.
- **`design-taste-frontend`:** direção de arte e polimento visual anti-slop para páginas e telas de aplicação.

### 4.3 Regras Modulares (`rules/`)
- **`code-style.md` (`glob`):** funções determinísticas, escopo único, nomenclatura clara e zero-tolerance para engolir erros.
- **`testing.md` (`glob`):** testes focados em comportamento, casos de borda e isolamento determinístico.
- **`frontend.md` (`glob`):** layout responsivo (`360px` a `1280px`), Flexbox/Grid e travas anti-alucinação.
- **`backend.md` (`model_decision`):** regras agnósticas de stack para rotas, services, banco e autenticação.
- **`explanations.md` (`model_decision`):** formato didático ativado apenas em perguntas conceituais ou de funcionamento.

### 4.4 Plugins e Templates (`plugins/` e `templates/`)
- **`responsive-tables`:** formata comparações (3+ colunas) e documentos da `fluxo-dev` como `.md` estilo GitLab (`☠` / `✦` / `⚠`, divisórias `---` e callouts).
- **`color-preview`:** renderiza paletas, tokens e `#HEX` em amostras visuais inline.
- **`templates/`:** presets `empty`, `nextjs` e `vite` prontos para `init-project`.

---

## 5. Guia rápido de uso

### 5.1 Primeiro setup
Na raiz do repositório (PowerShell):

```powershell
.\scripts\sync.ps1
```

Opcionalmente, para sincronizar automático após commits ou merges:

```powershell
.\scripts\install-hooks.ps1
```

### 5.2 Comandos do dia a dia

| Situação | O que usar |
|---|---|
| Abrir repositório sem `.agents/` | `/init-project` |
| Planejar feature, refatoração ou issue | `/fluxo-dev` (`modo: plano` ou `modo: issue`) |
| Criar ou alterar interface | `/use-design-system` |
| Revisar segurança antes de subir | `/audit-security` |
| Gerar commit estruturado | `/resenha` |
| Pausar sessão longa sem perder contexto | `/handoff-session` |
