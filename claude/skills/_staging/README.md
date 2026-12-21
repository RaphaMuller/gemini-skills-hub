# skills/_staging

Skills **guardadas no hub, mas NÃO sincronizadas** para `~/.gemini/config/skills/`.

> [!NOTE]
> O `scripts/sync.ps1` ignora toda pasta de categoria que começa com `_`. Skill aqui = versionada, inativa globalmente.

## Fluxo

1. Skill nova ou ainda não padronizada → `skills/_staging/<nome>/`.
2. Padronizada (frontmatter, sem caminho absoluto, sem conflito com `GEMINI.md`/`rules/`) → mover para `skills/core/` ou `skills/frontend/`.
3. `.\scripts\sync.ps1` instala; o nome precisa ser único entre categorias (o sync aborta em colisão).

## Conteúdo atual

| Skill | Pendência antes de promover |
| --- | --- |
| `carolzita` | Alinhar o loop de correção com a regra de escopo do `GEMINI.md` (seção 2). |
| `eureca` | Trocar caminho absoluto `C:\Users\rapha\...` por caminho relativo ao skill. |
| `fix_colors` | Trocar caminho absoluto `C:\Users\rapha\...` por caminho relativo ao skill. |

> Cópias dessas skills continuam instaladas em `~/.gemini/config/skills/` (origem). O sync não as remove porque não constam no manifesto.
