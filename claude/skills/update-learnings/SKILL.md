---
name: update-learnings
description: Use quando o usuário corrigir o agente, aprovar um padrão novo, ou pedir para registrar um aprendizado. Extrai a regra genérica, checa duplicata, controla recorrências e propõe entrada ou promoção em learnings.md. Grava somente com OK.
---

# update-learnings

Pré-requisito: ler **"Contexto do agente"** em `.agents/project.config.md` para confirmar o caminho de `.agents/learnings.md`.
- Se `.agents/` não existir: avisar e sugerir rodar `init-project` primeiro.
- Nota de orçamento: `.agents/learnings.md` é injetado automaticamente via `CLAUDE.md`/`AGENTS.md`; mantenha cada entrada em 1–2 linhas enxutas.

## Passos

1. **Identificar o gatilho.** Correção explícita do usuário, reincidência de erro na sessão ou padrão novo aprovado. Sem gatilho claro, não registrar.
2. **Extrair a regra genérica.** Uma frase verificável, aplicável além do arquivo da correção. Definir escopo (`components`, `security`, `design-system`, `modularization`, `code-style`, `terminal`, `backend`, `api`, `geral`).
3. **Checar duplicata e recorrência.** Buscar em `~/.claude/CLAUDE.md`, `~/.claude/rules/`, `.agents/project.config.md` e `.agents/learnings.md`:
   - Já coberto por regra fixa ou `project.config.md`: não gravar em `learnings.md`; apontar a regra existente e perguntar se o usuário quer torná-la mais específica ou adicionar trava de linter.
   - Já existe learning equivalente ativo em `learnings.md`: propor **incrementar `recorrencias` (`+1`)** na entrada existente em vez de criar duplicata.
4. **Checar limites.** O learning nunca pode afrouxar item `[ABSOLUTO]` de segurança nem contradizer `.agents/project.config.md` sem atualizar o próprio config. Se contradisser, reportar o conflito e parar.
5. **Propor a entrada (ou incremento)** no formato abaixo e aguardar OK.
6. **Gravar com OK.** Nova entrada começa com ID sequencial (`L-NNN`), data do dia, `recorrencias: 1`, `status: ativo`.
7. **Checar promoção.** Se o learning atingir `recorrencias >= 2` (ou se for estrutural de stack/arquitetura já na 1ª vez sob pedido do usuário): sugerir promovê-lo diretamente para `.agents/project.config.md` (ou `.agents/rules/`) e remover/arquivar a linha de `learnings.md` para não inflar contexto.

## Saída esperada

```
[update-learnings] proposta
  id:           L-004 | 2026-12-03 | escopo: modularization | recorrencias: 1
  contexto:     agente misturou query Prisma direto em Route Handler Next.js
  regra:        isolar acesso a banco em src/services/*.service.ts; Route Handler apenas valida input (Zod) e delega
  duplicata:    não (checado: CLAUDE.md, rules/, project.config.md, learnings.md)
  gravar?       1. sim (recomendada)  2. promover direto ao project.config.md  3. descartar
```
