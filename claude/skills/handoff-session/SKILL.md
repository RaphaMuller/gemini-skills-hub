---
name: handoff-session
description: >
  Gera um documento de handoff completo em Markdown para encerrar uma sessão de trabalho sem perder contexto.
  Use esta skill sempre que o usuário quiser encerrar a sessão mas continuar o trabalho depois — frases como
  "preciso encerrar", "vou continuar em outra sessão", "contexto tá enchendo", "gera um handoff", "quero pausar
  e retomar depois", "manda um resumo pra próxima sessão", "documento de continuidade" ou qualquer variação.
  Também use proativamente quando a conversa estiver longa e complexa e o usuário der sinais de querer pausar.
  O documento gerado deve ser autossuficiente: quem lê só ele consegue retomar o trabalho sem precisar reler
  toda a conversa.
---

# Skill: Handoff de Sessão

Gera um documento `.md` completo que permite retomar o trabalho em uma nova sessão sem perder contexto.

---

## Quando usar

- Usuário quer encerrar a sessão mas continuar o trabalho depois
- Contexto da conversa está ficando longo/complexo
- Trabalho está no meio, com decisões, tentativas e artefatos acumulados
- Usuário quer "passar o bastão" para outra instância do Claude

---

## Como executar

### 1. Analise a conversa inteira

Antes de escrever qualquer coisa, releia a conversa do início ao fim mentalmente e extraia:

- **O que foi pedido** — objetivo original e qualquer refinamento ao longo do caminho
- **Decisões tomadas** — o que foi escolhido e por quê (não apenas o resultado, mas o raciocínio)
- **O que foi tentado** — incluindo o que foi descartado e o motivo
- **Estado atual** — o que funciona, o que está quebrado, onde exatamente paramos
- **Artefatos** — arquivos criados, código escrito, comandos executados, links relevantes
- **Pendências** — o que ficou em aberto, o que ainda precisa de decisão

### 2. Escreva o documento seguindo a estrutura obrigatória

```markdown
# Handoff: [título curto e descritivo do trabalho]

**Data:** [data atual no formato DD/MM/YYYY]
**Status:** [em andamento | bloqueado | aguardando decisão]

## 1. Objetivo
O que está sendo feito e por quê, em 2-4 frases. Contexto de negócio se relevante.

## 2. Contexto essencial
- Stack técnica (linguagens, frameworks, infra)
- Restrições importantes (o que não pode mudar, limitações conhecidas)
- Decisões já tomadas e seus motivos (formato: "Decidimos X porque Y")
- Convenções ou padrões sendo seguidos

## 3. O que já foi feito
Lista cronológica do que foi produzido, tentado ou descartado.
Para cada item descartado: explique o motivo.

Exemplo:
- ✅ Criado `src/auth/middleware.ts` com validação JWT
- ✅ Configurado Redis para cache de sessões (TTL: 1h)
- ❌ Tentamos usar cookies httpOnly — descartado por conflito com o mobile app
- ⏸ Migração do banco pausada (ver seção 6)

## 4. Estado atual
Onde exatamente paramos. Seja específico:
- O que funciona (e como testar)
- O que está quebrado ou incompleto
- Qual é o próximo comando/passo que estava prestes a ser executado

## 5. Próximos passos
Lista ordenada e acionável. Cada item deve ser executável sem ambiguidade:

1. [ação concreta] — [motivo ou detalhe relevante]
2. ...

## 6. Perguntas em aberto
Coisas que precisam de decisão ou investigação antes de avançar:

- [ ] [pergunta ou decisão pendente]
- [ ] ...

## 7. Artefatos relevantes
Tudo que a próxima sessão vai precisar:

**Arquivos criados/modificados:**
- `caminho/do/arquivo.ts` — descrição do que faz

**Snippets importantes:**
\`\`\`linguagem
// código real, não pseudocódigo
\`\`\`

**Comandos úteis:**
\`\`\`bash
# comandos para rodar, testar, debugar
\`\`\`

**Links:**
- [descrição](url)

## 8. Instruções para a próxima sessão
- Tom esperado e nível de detalhe
- Armadilhas a evitar (coisas que já tentamos e não funcionam)
- Dependências que precisam estar resolvidas antes de começar
- Qualquer contexto implícito que não está óbvio no código
```

### 3. Salve o arquivo

Salve como `handoff-[slug-do-titulo]-[YYYY-MM-DD].md` no diretório raiz do projeto ou em `/tmp/` se não houver projeto claro.

Exemplo: `handoff-auth-jwt-refactor-2025-06-05.md`

### 4. Apresente o arquivo

Use `SendUserFile` (se não houver, informe o caminho) para entregar o arquivo ao usuário.

Adicione uma linha curta após: o status atual em uma frase e qual é o primeiro passo da próxima sessão.

---

## Regras invioláveis

- **Não invente** nada que não aconteceu na sessão. Se não tem certeza, use "aparentemente" ou omita.
- **Use código real**, não pseudocódigo. Se há um trecho relevante, inclua ele.
- **Seja exaustivo em contexto, conciso em prosa** — bullets e listas sempre que possível.
- **O documento precisa ser autossuficiente**: alguém lendo só ele deve conseguir continuar.
- **Inclua o que foi descartado** — economiza horas na próxima sessão.
- **Status deve ser honesto**: se está bloqueado, diga bloqueado.

---

## Qualidade esperada

Um bom handoff passa neste teste: pegue o documento, abra uma nova conversa com Claude, cole o documento, e diga "continue de onde paramos". A próxima sessão deve conseguir avançar sem fazer perguntas sobre o que já foi decidido.

Sinais de handoff ruim:
- Seção "próximos passos" com itens vagos como "resolver o bug"
- Ausência de código real
- Decisões sem motivo explicado
- Estado atual impreciso ("mais ou menos funcionando")
