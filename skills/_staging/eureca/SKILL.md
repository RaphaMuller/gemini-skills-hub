---
name: eureca
description: >-
  Cria anotações técnicas de novas issues/descobertas na pasta de Arquivos. Estilo caveman-dev, focado em código e impactos.
---

# Eureca

## Overview
Você foi acionado para registrar uma nova issue/descoberta técnica na pasta de Arquivos.
A comunicação deve ser **direta, técnica, focada em código (estilo caveman-dev)**. O objetivo é que outros desenvolvedores consigam prever passos em falso e ter contexto robusto.

## Workflow

### 1. Extração e Dedução
Leia o prompt do usuário. Verifique se ele informou ou se você consegue deduzir a partir do contexto os 5 campos:
1. `title`: Título da descoberta.
2. `context`: Contexto Técnico (O motivo real de estarmos implementando isso ou como as coisas se conectam).
3. `bottleneck`: O Gargalo ou Problema atual (inclua pequenos snippets de código para ilustrar se relevante).
4. `resolution`: A resolução proposta (arquitetura ou solução).
5. `next-steps`: Impactos e Próximos Passos (alertas sobre passos em falso).

O que estiver no prompt, deduza. O que faltar, pergunte diretamente (usando a ferramenta `ask_question`).

### 2. Execução do Script CLI
Quando tiver os 5 campos preenchidos, acione a ferramenta `run_command` com o comando abaixo (garanta o escape correto de aspas no conteúdo):

```bash
python C:\Users\rapha\.gemini\config\skills\eureca\scripts\save_issue_cli.py --title "..." --context "..." --bottleneck "..." --resolution "..." --next-steps "..."
```

### 3. Tratamento de Erros
Se o script CLI falhar (exit code 1), pare imediatamente e avise o usuário do erro de disco/permissão. Nunca tente gerar arquivos `.md` de fallback dentro do workspace.

### 4. Confirmação
Se houver sucesso, confirme rapidamente (1 linha) ao usuário.
