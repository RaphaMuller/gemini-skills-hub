---
name: fluxo-dev
description: Use para planejar mudanças não triviais no projeto (novas funcionalidades, refatorações, mudanças de API ou banco, UI nova, pedidos ambíguos). Lê o código real antes, define o escopo em fases progressivas e gera o documento no modo pedido: `modo: plano` (uso interno, com anexo técnico) ou `modo: issue` (GitLab/handoff, sem nomes de código). Não codifica sem aprovação explícita.
---

# Fluxo de Desenvolvimento (`fluxo-dev`)

Pipeline: Contexto → Problema → Situações → Abordagem → Campos/Arquivos/Riscos → Decisões → Aceite → Gate (vai/não-vai).

São só **2 paradas** para confirmação: depois da fase 4 e no gate (fase 8). Nas outras fases, siga direto. Fora das paradas, pergunte apenas quando houver uma decisão que só o usuário pode tomar e que muda o plano, uma pergunta por vez.
A apresentação final segue a skill `responsive-tables` (símbolos ☠/✦/⚠, sem `<details>`, mermaid só se pedido).

## Parâmetro de saída

O pedido define o modo. Se não houver, pergunte: `plano` ou `issue`.

| Modo | Para quem | Pode conter | Não pode conter |
|---|---|---|---|
| `plano` | Você e a LLM durante o desenvolvimento | Anexo técnico com `arquivo:linha`, funções, schemas | — |
| `issue` | GitLab, time, handoff | Rotas HTTP, nomes de campos de payload e banco | Funções, classes, caminhos de arquivo, números de linha |

O conteúdo de negócio (fases 1 a 7) é igual nos dois modos. Só o anexo técnico muda.

## Status da execução

Mantenha este bloco no topo do documento e atualize a cada fase.

```
Status: [ fase atual ]
Concluídas: 1, 2
Pendentes: 3, 4, 5, 6, 7, 8
Decisões em aberto: (liste)
```

## Fase 1: Contexto (somente leitura)

- Consulte nesta ordem, parando quando resolver: regras do projeto → mapa do projeto → aprendizados anteriores → schemas, rotas e migrations relevantes.
- Não altere, crie, mova ou instale nada.
- Não despeje a leitura no chat.

## Fase 2: Problema e objetivo

```markdown
# [Título]

> **Prioridade:** ☠ / ⚠ / ✦ (conforme urgência real)
> **Objetivo:** [uma frase]

## 1. Visão geral

1. **Hoje:** [o que acontece atualmente]
2. **Problema:** [causa prática]
3. **Direção:** [o que deve acontecer e por quê]
```

Sem fluxograma por padrão. Gere `mermaid` só se o usuário pedir o fluxo em gráfico.

## Fase 3: Situações de uso

```markdown
### 2.X Situação: [nome curto]

**O que acontece:** Quando o usuário faz X, o sistema responde Y.

```json
{
  "data_inicio": "2026-12-10",
  "id_afastamento_origem": 412
}
```

> **Por que fazemos assim:** [motivo real da regra]
```

Regras:
- O porquê vem depois do payload, nunca antes.
- Payloads reais do domínio. Proibido `"foo": "bar"`.
- Payload muito longo: corte para os campos relevantes à situação. Não use `<details>`.
- Trava de segurança específica da situação: blockquote numerado logo abaixo do porquê.

## Fase 4: Abordagem

- No máximo 3 abordagens distintas, não variações da mesma ideia.
- Elimine as que violam regras de segurança, quebram convenções existentes ou duplicam algo que já existe.
- Mostre ao usuário só quando houver decisão real de arquitetura ou produto, em tabela comparativa. Caso contrário, apresente só a escolhida e o motivo.

**Parada 1:** apresente as fases 2 a 4 juntas e pergunte: "Esse é o problema e o caminho certo?"

## Fase 5: Resumo de campos, arquivos e riscos

```markdown
## 3. Resumo dos campos

| Campo | Quem preenche | Regra / Observação |
|---|---|---|

## 4. Arquivos afetados

| Arquivo | Ação | O que muda |
|---|---|---|

## 5. Riscos e limites

| Risco | Severidade | Impacto / Limite |
|---|---|---|
| Concorrência em aprovações | ☠ | Duas aprovações ocupam a mesma vaga |
| Migration em tabela grande | ⚠ | Lock durante a alteração |
```

Ação ∈ `Novo` | `Alterado` | `Movido` | `Removido`. No modo `issue`, omita caminhos de arquivo.

## Fase 6: Decisões alinhadas

```markdown
## 6. Decisões alinhadas

| # | Ponto | Status | Definição |
|---|---|---|---|
| 1 | Período máximo | ✦ | 90 dias por solicitação |
| 2 | Aprovação parcial | ⚠ | Em aberto |
```

## Fase 7: Critérios de aceite

```markdown
## 7. Critérios de aceite

- [ ] Ao enviar período superior a 90 dias, o sistema recusa com mensagem clara.
- [ ] Aprovação já registrada não é alterada quando a edição é recusada.
```

## Fase 8: Gate

**Parada 2:** apresente as fases 5 a 7 juntas e peça o "vai".

- Não codifique sem "vai", "pode", "go" ou "prossiga".
- Se houver arquivos `Removido`, `Movido` ou sobrescritos, cite-os antes de pedir a confirmação.
- Se o usuário criticar um trecho, refaça só a fase correspondente.
- Pedido de UI sem design system: use a skill de design antes de codificar.

## Regras gerais
- Nunca pule a fase 1.
- Nunca implemente fora do escopo aprovado.
- Nunca apresente mais de 3 abordagens.
- Nunca exponha nomes de código no modo `issue`.
- Nunca use `<details>`, emojis de círculo (🔴🟡🟢) ou mermaid sem pedido explícito.
