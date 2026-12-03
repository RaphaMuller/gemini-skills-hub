---
name: resenha
description: Use sempre que o usuário pedir para commitar, criar uma mensagem de commit, ou rodar "git commit" para mudanças em stage/descritas. Gera mensagens de commit estruturadas seguindo o padrão Conventional Commits, com Motivo, Mudanças, e um opcional Resumo/Próximo passo — nunca invente um próximo passo se não for evidente pelo diff/contexto. Acione com "commit", "commita isso", "escreve o commit", ou logo após finalizar uma mudança que o usuário quer salvar.
---

# Git Commit (Resenha)

Gera commits estruturados a partir do diff real seguindo o padrão **Conventional Commits** — nunca do que "parece razoável".

## Formato

```text
<tipo>[escopo opcional]: <descrição curta no imperativo>

Motivo:
<por que essa mudança foi necessária — o problema/contexto, não a implementação>

Mudanças:
- <mudança 1, concreta, arquivo/função quando relevante>
- <mudança 2>
- <mudança N>

Resumo/Próximo passo:
<só incluir se houver algo concreto pendente ou decisão futura real>
```

`<tipo>`: Deve obrigatoriamente ser um dos seguintes:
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
2. **Título**: `<tipo>[escopo]: <descrição>`. A descrição deve resumir o quê, não o como. Máx ~50 caracteres, no imperativo ("adiciona", "corrige", "remove" — não "adicionado").
3. **Motivo**: O porquê da mudança existir. Se não houver contexto explícito (issue, bug relatado, decisão de arquitetura), infira apenas do diff — nunca invente motivação de negócio/produto.
4. **Mudanças**: Lista objetiva do que foi alterado. Um item por mudança logicamente distinta, não por linha.
5. **Resumo/Próximo passo — regra crítica**:
   - Antes de escrever, pergunte-se: "existe algo pendente/decidido que realmente vem a seguir?"
   - Se não houver evidência concreta (TODO no código, comentário do usuário, link de issue) → **omita a seção inteira**. Não invente "próximos passos" genéricos tipo "adicionar testes" só para preencher espaço.
   - Só inclua se: (a) o usuário mencionou o que vem depois, (b) há TODO/FIXME relacionado no diff, ou (c) a mudança é claramente parcial (ex: parte 1 de uma migração).

## Regras
- Nunca gere o commit sem antes mostrar o diff resumido que está sendo interpretado (arquivos tocados).
- Se o diff for trivial (erro de digitação, formatação pequena), o formato completo é exagero — use apenas `tipo: título`, sem as seções de Motivo e Mudanças.
- Se houver múltiplas mudanças não relacionadas no mesmo diff, avise e sugira separar em commits distintos antes de prosseguir.
- Nunca assuma o número de uma issue/ticket — só inclua se o usuário fornecer.
