---
name: amoleca
description: Use para solicitações mais complexas que uma correção pontual ou edição mecânica — novas funcionalidades, refatorações estruturais, mudanças de arquitetura/API, UI nova ou pedidos ambíguos. Baseia o plano no estado real do código (Verdade Absoluta), gera múltiplas abordagens candidatas, verifica-as contra as regras do projeto e produz um resumo humanizado em Markdown linear via responsive-tables antes de escrever qualquer código.
---

# Fluxo de Planejamento (`amoleca`)

Pipeline: Verdade Absoluta → Planos Candidatos → Verificação → Resumo Humanizado (Markdown) → Vai/Não-Vai.

## 0. Antes do "vai"
- Nada é criado, alterado, apagado, movido ou instalado (inclui build e servidor). Os passos 1 a 4 são somente leitura.

## 1. Verdade Absoluta (Ground Truth — Interno)
- Consulte nesta ordem, parando quando resolver: `.agents/project.config.md` → `.agents/map.md` → `rules/` do domínio → `.agents/learnings.md` → grep/glob nos arquivos relevantes (sem ler o repositório inteiro).
- Extraia comportamento atual, padrões/convenções em uso, tipos/interfaces relevantes, testes existentes e código reutilizável.
- **Execução silenciosa:** Não despeje listagem bruta no chat; use como base interna verificável (`arquivo:linha`, `config:<campo>`, `learning:<id>`) para não inventar código.

## 2. Planos Candidatos (Interno)
- Gere 2–3 abordagens distintas (não variações da mesma ideia), com arquivos afetados (`novo` | `alterado` | `movido` | `removido`) e principal risco/tradeoff.
- Não exiba todos os candidatos ao usuário, exceto quando houver decisão real de produto/arquitetura (nesse caso, compare via `responsive-tables`).

## 3. Verificação (Interno)
- Para cada candidato, valide contra a Verdade Absoluta:
  - Viola alguma regra `[ABSOLUTO]` de segurança? S/N (eliminação imediata sem exceção)
  - Quebra convenção existente ou regra em `.agents/project.config.md` / `learnings.md`? S/N
  - Altera código testado sem cobrir o novo fluxo? S/N
  - Introduz novo padrão/dependência onde já existe equivalente? S/N
- Elimine candidatos reprovados, exceto se não houver alternativa (alerte o usuário).

## 4. Resumo Humanizado (Saída ao Usuário)
- **Tom Humanizado e Prático (Obrigatório):**
  - Escreva para um humano entender em 10 segundos **o que acontece na prática**, **por que essa escolha faz sentido** e **qual problema real ela evita** (ex.: *"Para não perder a vaga já aprovada se a alteração for recusada, criamos um novo pedido pendente apontando para o original"* em vez de jargão seco).
  - Evite despejar pilhas de termos técnicos sem contexto; traduza decisões técnicas em situações reais de uso.
- **Apresentação obrigatória (via skill `responsive-tables`, Markdown linear — sem HTML, abas ou diagramas):**
  - **Cabeçalho:** título (`# ...`) + blockquote `> **Objetivo:** ...`.
  - **Visão geral em 3 tópicos contínuos:** `1.` Atualmente o projeto... / `2.` Neste ponto, o problema acontece por... / `3.` Por fim, a abordagem mais manutenível é...
  - **Frentes & Porquê:** subseções numeradas (`### 2.1 Situação: ...`) com `**O que acontece:**` em linguagem clara e exemplo real (JSON, comando ou assinatura do projeto).
  - **Tabelas Markdown:** `## Arquivos Afetados` (`Arquivo | Ação | O que muda`, ação ∈ `Novo`/`Alterado`/`Movido`/`Removido`) e `## Riscos & Limites` (`Risco | Impacto / Limite`).
  - Conteúdo muito extenso: salvar como artifact `.md` (`UserFacing: true`) e apontar o link no chat.
- **Blocos obrigatórios:** `OBJETIVO`, `FRENTES & PORQUÊ`, `ARQUIVOS AFETADOS` e `RISCOS & LIMITES` (quando houver). Quando envolver API/dados, inclua exemplo de payload JSON real do domínio.

## 5. Vai/Não-Vai
- Aguarde confirmação explícita (`vai`, `pode`, `go`, `prossiga`) antes de codificar.
- Se houver arquivos `removido`, `movido` ou sobrescritos, cite-os explicitamente ao pedir o "vai".
- Se o usuário criticar parte do plano → refaça apenas os passos 2/3 para o trecho criticado.
- Pedido de UI sem design system: acione `use-design-system` (Fluxo B) antes de codificar.

## Regras
- Nunca pule o passo 1 nem implemente fora do escopo aprovado.
- Nunca apresente mais de 3 opções de abordagem.
