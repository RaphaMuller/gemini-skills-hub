---
name: amoleça
description: Use para qualquer solicitação mais complexa que uma correção de passo único — novas funcionalidades, refatorações, mudanças em vários módulos ou pedidos ambíguos. Baseia o plano no estado real do código (não em suposições), gera múltiplas abordagens candidatas, verifica-as contra o código e produz um resumo humanizado em cards de coluna única mostrando o objetivo, o porquê detalhado, o impacto por tópico e os riscos antes de escrever qualquer código. Acione com comandos como "implementar", "refatorar", "adicionar feature", "mudar arquitetura", ou quando o pedido afetar >1 arquivo ou tiver escopo incerto.
---

# Fluxo de Planejamento (Plan Flow)

Pipeline: Verdade Absoluta → Planos Candidatos → Verificação → Resumo Humanizado → Vai/Não-Vai.

## 1. Verdade Absoluta (Ground Truth — Interno)
- Mapeie apenas os arquivos/módulos relevantes para o pedido (use grep/glob, sem ler o repositório inteiro).
- Extraia: comportamento atual, padrões/convenções em uso, tipos/interfaces relevantes e testes que cobrem a área.
- **Execução silenciosa:** Não despeje esta lista bruta no chat. Use-a apenas como base interna para não inventar código.

## 2. Planos Candidatos (Interno)
- Gere 2–3 abordagens distintas (não variações da mesma ideia), com arquivos afetados e principal risco/tradeoff.
- Não detalhe a implementação completa ainda e não exiba ao usuário, exceto se houver dúvida real de decisão (nesse caso, compare em 1 linha ou via `responsive-tables`).

## 3. Verificação (Interno)
- Para cada candidato, valide contra a Verdade Absoluta:
  - Quebra alguma convenção existente? S/N
  - Altera código testado sem cobrir o novo fluxo? S/N
  - Introduz um novo padrão/dependência onde já existe um equivalente? S/N
- Elimine candidatos reprovados nas validações, exceto se não houver alternativa (se for o caso, alerte o usuário).

## 4. Resumo Humanizado (Saída ao Usuário)
- **Apresentação obrigatória:** Sempre renderize via skill/plugin `responsive-tables` (widget HTML via Generative UI) em **formato de coluna única** (`flex flex-col gap-3` / `grid-cols-1`), garantindo maior área de leitura.
- **Misto de Markdown + Cards Progressivos:**
  - Quebre qualquer texto longo em tópicos (`<ul><li>`) dentro do card.
  - Use **cards extras progressivos** sempre que necessário — em planos com múltiplos tópicos, gere **1 card por tópico** (ex.: Objetivo, Porquê, Banco, API, Segurança, Interface, Pontos de Atenção).
- **Porquê detalhado e útil:** Explique em tópicos claros o motivo de cada escolha técnica ou de negócio (sem texto corrido vazio).
- **Destaques por Cor (Obrigatório no HTML):**
  - **Títulos de cards:** cor própria de título (ex.: `#38bdf8` / azul-ciano em `font-bold`).
  - **Referências a funções, campos ou rotas (`<code>`):** cor própria diferenciada (ex.: `#c084fc` com fundo `color-mix(in srgb, #a855f7 14%, transparent)` e `px-1.5 py-0.5 rounded`).
  - **Tópicos impactantes / Travas / Riscos:** destaque semântico com `var(--error)` (trava crítica/segurança), `var(--warning)` (atenção/contrato novo) e `var(--success)` (decisão fechada/positivo), usando badge e/ou borda lateral colorida no item.
- **Filtro de Ruído (Obrigatório):**
  - **Oculte** números de linha (`arquivo:linha`), pilhas de chamada e funções auxiliares internas.
  - Explique as mudanças em linguagem humana pelo impacto prático; no rodapé discreto de cada card, indique apenas a área/arquivo principal afetado (`Mexe em: ...`).
  - Quando envolver API/dados, inclua um **exemplo de payload JSON real** do domínio (proibido genéricos como `"foo": "bar"`).
- **Blocos obrigatórios (distribuídos nos cards):**
  - `OBJETIVO DO PLANO` (+ fluxo curto em 1 linha quando ajudar).
  - `POR QUE ESCOLHEMOS ESSA ABORDAGEM` (detalhado em tópicos úteis).
  - `TÓPICOS AFETADOS` (1 card por tópico/área com impacto prático + rodapé `Mexe em:`).
  - `PONTOS DE ATENÇÃO / RISCOS` (apenas se não forem triviais).
  - `DÚVIDAS` (apenas se impedirem o progresso).
- **Fallback (somente se Generative UI não estiver disponível):** Lista Markdown limpa em tópicos, sem bloco ` ```text ` nem alinhamento manual por espaços.

## 5. Vai/Não-Vai
- Aguarde a confirmação explícita antes de codificar.
- Se o usuário disser "vai" / "pode" / "go" → inicie a implementação.
- Se o usuário apontar um problema → refaça apenas os passos 2/3 para a parte criticada, não reinicie o fluxo todo.

## Regras
- Nunca pule o passo 1. Não presuma a estrutura do código baseado na memória.
- Nunca apresente mais de 3 opções de abordagem.
- Sempre privilegie clareza humana e leitura em coluna única.
