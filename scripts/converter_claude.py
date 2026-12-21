"""Converte o gemini-skills-hub para o formato do Claude Code, em <hub>/claude/.

Só troca o que depende do Gemini/Antigravity (caminhos, ferramentas, frontmatter).
Cada troca precisa bater com o texto original; se não bater, o script para.
"""

import pathlib
import shutil
import sys

HUB = pathlib.Path(sys.argv[1])
SAIDA = HUB / "claude"


def ler(rel: str) -> str:
    return (HUB / rel).read_text(encoding="utf-8-sig")


def gravar(rel: str, texto: str) -> None:
    destino = SAIDA / rel
    destino.parent.mkdir(parents=True, exist_ok=True)
    destino.write_text(texto, encoding="utf-8", newline="\n")


def trocar(texto: str, origem: str, pares: list[tuple[str, str]]) -> str:
    for antigo, novo in pares:
        if antigo not in texto:
            raise SystemExit(f"trecho nao encontrado em {origem}: {antigo!r}")
        texto = texto.replace(antigo, novo)
    return texto


def sem_frontmatter(texto: str) -> str:
    return texto.split("---", 2)[2].lstrip("\n")


# 1. Instruções globais: GEMINI.md + regras dos dois plugins -> CLAUDE.md
CONTRATO = """## 0. Contrato do Projeto no Claude Code
Vale para qualquer repositório com `.agents/`, mesmo sem `CLAUDE.md`:
- Antes da primeira tarefa, ler `.agents/project.config.md` e `.agents/learnings.md` se ainda não estiverem no contexto.
- Ler `.agents/map.md` quando precisar localizar módulos.
- As skills em `.agents/skills/` não são descobertas sozinhas: quando a tarefa casar com uma delas, ler o `SKILL.md` correspondente e seguir.

"""
FORMATO = """## 8. Formato de Resposta
- **Tabelas:** em comparações com 3+ colunas, matrizes de decisão, células longas ou resumos de planejamento do `fluxo-dev`, usar a skill `responsive-tables` (Markdown linear, sem HTML, abas ou diagramas). Tabelas simples de 2 colunas seguem em Markdown padrão.
- **Cores:** ao apresentar `#HEX`, paletas, tokens ou temas, usar a skill `color-preview`. Menção pontual em diff já aprovado não precisa.

## 9. Design de Interface
- Vale só para sites e web apps; não usar em vídeo/Remotion, CLI, biblioteca ou backend.
- Preferir as skills `use-design-system` e `design-taste-frontend` ao plugin `frontend-design`.
<!-- END agents-core -->"""
nucleo = trocar(
    ler("GEMINI.md"),
    "GEMINI.md",
    [
        ("## 1. Segurança `[ABSOLUTO]`", CONTRATO + "## 1. Segurança `[ABSOLUTO]`"),
        ("`AGENTS.md`, `GEMINI.md`, `CLAUDE.md`", "`AGENTS.md`, `CLAUDE.md`, `GEMINI.md`"),
        ("opções numeradas, recomendada primeiro.", "opções numeradas, recomendada primeiro (`AskUserQuestion` quando disponível)."),
        ("<!-- END agents-core -->", FORMATO),
        ("acionar **obrigatoriamente** a skill `fluxo-dev`", "acionar **obrigatoriamente** a skill `fluxo-dev` (a pessoal, não a `fluxo-dev:fluxo-dev` do plugin)"),
    ],
)
gravar("CLAUDE.md", nucleo)

# 2. Regras com glob -> paths; model_decision -> sempre ativa (curta) ou skill
for nome in ("code-style", "testing", "frontend"):
    bruto = ler(f"rules/{nome}.md")
    globs = next(l for l in bruto.splitlines() if l.startswith("globs:")).split('"')[1]
    lista = "".join(f'  - "{g.strip()}"\n' for g in globs.split(","))
    gravar(f"rules/{nome}.md", f"---\npaths:\n{lista}---\n\n{sem_frontmatter(bruto)}")

explica = trocar(sem_frontmatter(ler("rules/explanations.md")), "explanations.md", [("do `GEMINI.md`", "do `CLAUDE.md`")])
gravar("rules/explanations.md", explica)

backend = ler("rules/backend.md")
descricao = next(l for l in backend.splitlines() if l.startswith("description:"))
gravar("skills/backend-rules/SKILL.md", f"---\nname: backend-rules\n{descricao}\n---\n\n{sem_frontmatter(backend)}")

# 3. Skills core e front-end
init = trocar(
    ler("skills/core/init-project/SKILL.md"),
    "init-project",
    [
        ("com carregamento automático via `@include` nativo do Antigravity e contrato", "carregados via `CLAUDE.md` (`@caminho`) no Claude Code e `AGENTS.md` no Antigravity, com contrato"),
        ("| `.agents/project.config.md` | Stack,", "| `CLAUDE.md` | Importa `AGENTS.md`, `project.config.md` e `learnings.md` com `@caminho` | Auto-carregado pelo Claude Code |\n| `.agents/project.config.md` | Stack,"),
        ("Auto-carregado pelo Antigravity em toda sessão", "Antigravity lê direto; Claude Code lê pelo `CLAUDE.md`"),
        ("| `.agents/plugins/git-mcp/` *(opcional)* | Plugin local (`plugin.json` + `mcp_config.json`) para o servidor MCP oficial do Git (`mcp-server-git`) isolado no repositório atual |", "| `.mcp.json` *(opcional)* | Servidor MCP oficial do Git (`mcp-server-git`) isolado no repositório atual |"),
        ("`~/.gemini/config/templates/<preset>/`", "`~/.claude/templates/<preset>/`"),
        ("Checar se `AGENTS.md` e/ou `.agents/` já existem", "Checar se `AGENTS.md`, `CLAUDE.md` e/ou `.agents/` já existem"),
        ("`.agents/plugins/git-mcp/mcp_config.json` ainda não existir", "`.mcp.json` ainda não existir"),
        ('Preparar `.agents/plugins/git-mcp/plugin.json` e `.agents/plugins/git-mcp/mcp_config.json` apontando para `--repository "."`', 'Preparar `.mcp.json` na raiz com o servidor `git` (`uvx mcp-server-git --repository .`)'),
        ("Criar/mesclar `AGENTS.md`, `.agents/project.config.md`", "Criar/mesclar `AGENTS.md`, `CLAUDE.md`, `.agents/project.config.md`"),
        ("`.agents/plugins/git-mcp/` (`plugin.json` + `mcp_config.json`)", "`.mcp.json`"),
        ("    .agents/project.config.md  (stack", "    CLAUDE.md                  (importa AGENTS.md, project.config.md e learnings.md)\n    .agents/project.config.md  (stack"),
        ("MCP do Git em .agents/plugins/git-mcp/?", "MCP do Git em .mcp.json?"),
    ],
)
gravar("skills/init-project/SKILL.md", init)

for nome in ("refresh-map", "audit-security", "fluxo-dev"):
    gravar(f"skills/{nome}/SKILL.md", ler(f"skills/core/{nome}/SKILL.md"))

aprende = trocar(
    ler("skills/core/update-learnings/SKILL.md"),
    "update-learnings",
    [
        ("injetado automaticamente via `AGENTS.md`", "injetado automaticamente via `CLAUDE.md`/`AGENTS.md`"),
        ("Buscar em `GEMINI.md`, `rules/`,", "Buscar em `~/.claude/CLAUDE.md`, `~/.claude/rules/`,"),
        ("checado: GEMINI.md, rules/,", "checado: CLAUDE.md, rules/,"),
    ],
)
gravar("skills/update-learnings/SKILL.md", aprende)

resenha = trocar(ler("skills/core/resenha/SKILL.md"), "resenha", [("regra global `GEMINI.md` §3", "regra global `CLAUDE.md` §3")])
gravar("skills/resenha/SKILL.md", resenha)

handoff = trocar(ler("skills/core/handoff-session/SKILL.md"), "handoff", [("Use `present_files` para entregar", "Use `SendUserFile` (se não houver, informe o caminho) para entregar")])
gravar("skills/handoff-session/SKILL.md", handoff)

design = trocar(
    ler("skills/frontend/use-design-system/SKILL.md"),
    "use-design-system",
    [
        ("ler `rules/frontend.md`", "ler `~/.claude/rules/frontend.md`"),
        ("`ask_question`", "`AskUserQuestion`"),
        ("regra global `GEMINI.md` §3", "regra global `CLAUDE.md` §3"),
    ],
)
gravar("skills/use-design-system/SKILL.md", design)

# 4. Plugins -> skills
gravar("skills/responsive-tables/SKILL.md", ler("plugins/responsive-tables/skills/responsive-tables/SKILL.md"))

cores = ler("plugins/color-preview/skills/color-preview/SKILL.md")
inicio, resto = cores.split("## Como renderizar", 1)
inicio = trocar(inicio, "color-preview", [("via **Generative UI**", "com a ferramenta `mcp__visualize__show_widget`"), ("via Generative UI", "com show_widget")])
render = """## Como renderizar
1. Se `mcp__visualize__show_widget` estiver disponível, chamar `mcp__visualize__read_me` uma vez e depois desenhar um grid onde cada card tem:
   - **Swatch real** com a cor `#HEX`.
   - **Nome do token / papel**.
   - **Código `#HEX`**.
   - **Uso curto** (opcional).
2. Quando houver proposta de tema/layout, adicionar abaixo uma mini-prévia com as cores reais.
3. Sem a ferramenta (terminal puro): tabela Markdown com nome, `#HEX` e uso, avisando que não há amostra visual.
"""
gravar("skills/color-preview/SKILL.md", inicio + render)

# 5. Staging: convertido, mas não instalado (igual ao hub)
gravar("skills/_staging/README.md", ler("skills/_staging/README.md"))
gravar("skills/_staging/carolzita/SKILL.md", ler("skills/_staging/carolzita/SKILL.md"))
eureca = trocar(
    ler("skills/_staging/eureca/SKILL.md"),
    "eureca",
    [
        ("`ask_question`", "`AskUserQuestion`"),
        ("a ferramenta `run_command` com o comando abaixo", "a ferramenta `Bash` com o comando abaixo"),
        ("python C:\\Users\\rapha\\.gemini\\config\\skills\\eureca\\scripts\\save_issue_cli.py", 'python "${CLAUDE_SKILL_DIR}/scripts/save_issue_cli.py"'),
    ],
)
gravar("skills/_staging/eureca/SKILL.md", eureca)
cores_fix = trocar(
    ler("skills/_staging/fix_colors/SKILL.md"),
    "fix_colors",
    [("python C:\\Users\\rapha\\.gemini\\config\\skills\\fix_colors\\scripts\\audit_colors.py", 'python "${CLAUDE_SKILL_DIR}/scripts/audit_colors.py"')],
)
gravar("skills/_staging/fix_colors/SKILL.md", cores_fix)
for rel in ("eureca/scripts/save_issue_cli.py", "fix_colors/scripts/audit_colors.py"):
    gravar(f"skills/_staging/{rel}", ler(f"skills/_staging/{rel}"))

# 6. Templates: os mesmos arquivos, mais um CLAUDE.md que importa o contrato
PONTE = "@AGENTS.md\n@.agents/project.config.md\n@.agents/learnings.md\n"
for preset in ("empty", "nextjs", "vite"):
    shutil.copytree(HUB / "templates" / preset, SAIDA / "templates" / preset, dirs_exist_ok=True)
    gravar(f"templates/{preset}/CLAUDE.md", PONTE)

print("ok:", sum(1 for p in SAIDA.rglob("*") if p.is_file()), "arquivos em", SAIDA)
