---
name: resenha
description: Use sempre que o usuário pedir para commitar, criar uma mensagem de commit, ou rodar "git commit" para mudanças em stage/descritas. Gera mensagens de commit estruturadas (em inglês, ou no idioma do projeto) seguindo o padrão Conventional Commits, com Why, Changes, e um opcional Next step — nunca invente um próximo passo se não for evidente pelo diff/contexto. Acione com "commit", "commita isso", "escreve o commit", ou logo após finalizar uma mudança que o usuário quer salvar.
---

# Git Commit (Resenha)

Gera commits estruturados a partir do diff real seguindo o padrão **Conventional Commits** — nunca do que "parece razoável".

## Formato

```text
<type>[optional scope]: <short imperative description>

Why:
<why this change was needed — the problem/context, not the implementation>

Changes:
- <change 1, concrete, file/function when relevant>
- <change 2>
- <change N>

Next step:
<only include if something concrete is pending or a real future decision exists>
```

> **Idioma:** mensagem de commit em **inglês** por padrão; se o histórico do projeto ou o `project.config.md` usa português, escrever em português (regra global `GEMINI.md` §3). A conversa com o usuário continua em português.

`<type>`: Deve obrigatoriamente ser um dos seguintes:
- `feat`: Nova funcionalidade
- `fix`: Correção de bug
- `refactor`: Refatoração de código (sem nova feature ou correção)
- `docs`: Mudanças apenas na documentação
- `test`: Adição/correção de testes
- `chore`: Atualizações de tarefas de build, pacotes, etc.
- `perf`: Mudança de código que melhora a performance
- `style`: Mudanças de formatação (espaços, vírgulas, etc.)
- `ci`: Mudanças em arquivos/scripts de CI
- `build`: Mudanças no sistema de build ou dependências externas
- `revert`: Reversão de um commit anterior

## Processo

1. **Ler o diff real** (`git diff --staged` ou o que o usuário descreveu). Nunca gere o commit sem ver a mudança.
2. **Título**: `<type>[scope]: <description>`. Resumir o quê, não o como. Máx ~50 caracteres, no imperativo, no idioma do commit (em inglês: "add", "fix", "remove" — não "added").
3. **Why**: O porquê da mudança existir. Se não houver contexto explícito (issue, bug relatado, decisão de arquitetura), infira apenas do diff — nunca invente motivação de negócio/produto.
4. **Changes**: Lista objetiva do que foi alterado. Um item por mudança logicamente distinta, não por linha.
5. **Next step — regra crítica**:
   - Antes de escrever, pergunte-se: "existe algo pendente/decidido que realmente vem a seguir?"
   - Se não houver evidência concreta (TODO no código, comentário do usuário, link de issue) → **omita a seção inteira**. Não invente "próximos passos" genéricos tipo "adicionar testes" só para preencher espaço.
   - Só inclua se: (a) o usuário mencionou o que vem depois, (b) há TODO/FIXME relacionado no diff, ou (c) a mudança é claramente parcial (ex: parte 1 de uma migração).

## Regras
- Nunca gere o commit sem antes mostrar o diff resumido que está sendo interpretado (arquivos tocados).
- Se o diff for trivial (erro de digitação, formatação pequena), o formato completo é exagero — use apenas `type: title`, sem as seções Why e Changes.
- Se houver múltiplas mudanças não relacionadas no mesmo diff, avise e sugira separar em commits distintos antes de prosseguir.
- Nunca assuma o número de uma issue/ticket — só inclua se o usuário fornecer.
