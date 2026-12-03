---
name: update-learnings
description: Use quando o usuário corrigir o agente, aprovar um padrão novo, ou pedir para registrar um aprendizado. Extrai a regra genérica, checa duplicata e propõe a entrada em learnings.md. Grava somente com OK.
---

# update-learnings

Pré-requisito: ler **"Contexto do agente"** em `.agents/project.config.md` para confirmar o caminho de `.agents/learnings.md`.
- Se `.agents/` não existir: avisar e sugerir rodar `init-project` primeiro.

## Passos

1. **Identificar o gatilho.** Correção do usuário ou padrão aprovado explicitamente. Sem gatilho claro, não registrar.
2. **Extrair a regra genérica.** Uma frase, aplicável além do arquivo da correção. Definir o escopo (`components`, `security`, `design-system`, `modularization`, `code-style`, `terminal`, `backend`, `api`, `geral`).
3. **Checar duplicata.** Buscar em `GEMINI.md`, `rules/`, `.agents/project.config.md` e `.agents/learnings.md`.
   - Já coberto por regra ou config: não gravar. Sugerir reforço da regra existente.
   - Já existe learning igual: propor incrementar `aplicado`, não criar outro.
4. **Checar limites.** O learning não pode afrouxar regra de segurança nem contradizer `.agents/project.config.md`. Se contradisser, reportar o conflito e parar.
5. **Propor a entrada** no formato abaixo e perguntar se grava.
6. **Gravar com OK.** Id sequencial (`L-NNN`), data do dia, `aplicado: 0`, `status: ativo`.
7. **Checar promoção.** Algum learning do escopo com `aplicado >= 3`: sugerir promover a regra ou campo de `.agents/project.config.md`.

## Saída esperada

```
[update-learnings] proposta
  id:       L-004 | 2026-10-24 | escopo: modularization
  contexto: agente misturou lógica de persistência no handler HTTP
  regra:    manter acesso a dados isolado na camada de repository/service
  duplicata: não (checado: GEMINI.md, rules/, project.config.md, learnings.md)
  gravar?   1. sim (recomendada)  2. ajustar  3. descartar
```
