---
name: planejar-issue
description: Use quando o usuário pedir para criar, revisar ou padronizar issues técnicas/funcionais (para GitLab, time ou handoff). Mapeia o código e o banco reais em silêncio, mas gera uma documentação estilizada para Git, humanizada, focada em situações reais de uso, payloads JSON reais, porquês das decisões e critérios de aceite — sem expor nomes de funções, arquivos ou linhas de código.
---

# Fluxo de Planejamento de Issue (Issue Spec)

Pipeline: Verdade Absoluta (Silenciosa) → Estrutura Humanizada e Estilizada → Revisão de Ruído → Entrega.

## 1. Verdade Absoluta (Interno — Nunca despejar no texto final)
- Leia os schemas, rotas, migrations e regras de negócio reais envolvidos no pedido.
- Extraia apenas o que importa para **entendimento e tomada de decisão**:
  - Rotas/ações envolvidas e formato real dos dados (JSONs de entrada e saída).
  - Regras de negócio, limites e validações obrigatórias.
  - Riscos reais (ex.: paginação, segurança, concorrência, migrations necessárias).
  - Decisões arquiteturais ou alinhamentos já fechados.

## 2. Regras de Escrita e Tom
- **Linguagem humanizada por situações:** Explique o comportamento a partir do ponto de vista de quem usa e de quem decide (*"Quando o usuário faz X, o sistema..."*).
- **Explique os porquês:** Sempre deixe claro o motivo de uma regra ou trava existir (ex.: *"para não perder a vaga já aprovada caso a alteração seja recusada..."*).
- **Payloads reais obrigatórios:** Use JSONs reais/representativos do domínio do projeto. Proibido usar campos genéricos (`"foo": "bar"`).
- **Não omita nada que influencie decisão:** Riscos críticos, travas de segurança, dependências de banco e alinhamentos devem estar explícitos.

## 3. Filtro de Ruído (Obrigatório)
- **Proibido na issue final:**
  - Nomes de funções, métodos, classes, schemas ou procedures (ex.: `getCurrentWebappUser`, `protectedProcedure`, `AfastamentoCreate`).
  - Caminhos de arquivo e números de linha (ex.: `afastamentos_router.py:30`).
  - Jargão excessivo de implementação nos diagramas.
- **Permitido:**
  - Rotas HTTP quando úteis para contrato (ex.: `POST /afastamentos/`).
  - Nomes exatos dos campos de payload/banco (ex.: `data_inicio`, `id_afastamento_origem`).

## 4. Design e Estilização no Git (Obrigatório)
- **Separação visual:** Use `---` entre todas as seções principais (`1.` a `6.`).
- **Callouts nativos do Git/GitLab:**
  - `> [!NOTE]` para o Objetivo / contexto inicial.
  - `> [!WARNING]` para riscos operacionais ou pontos de atenção.
  - `> [!CAUTION]` para travas de segurança obrigatórias.
- **Blocos de Situação:** Cada situação (`### 2.1 Situação: ...`) deve seguir o padrão curto:
  - `**O que acontece:**` (1–2 linhas diretas).
  - `**Por que fazemos assim:**` (1 linha explicando a decisão/motivo).
  - Bloco ` ```json ` com payload real (se passar de 20 linhas, envolver em `<details><summary>Ver payload de exemplo</summary>...</details>`).
- **Indicadores visuais em tabelas:** Use `🟢 Fechado`, `🟡 Atenção`, `🔴 Crítico` na coluna de status/prioridade.

## 5. Estrutura Padrão da Issue (`.md`)

1. **Cabeçalho:** `# [Título da Issue]` + `**Prioridade:** ...` + callout `> [!NOTE]` com o **Objetivo**.
2. **Visão Geral (`## 1. Visão Geral`):** Fluxograma `mermaid` simples em português claro, sem nomes de funções ou arquivos.
3. **Situações de Uso e Payloads (`## 2. Situações de Uso e Payloads de Exemplo`):** Subtítulos `### 2.X Situação: ...` seguindo o padrão da Seção 4.
4. **Regras e Campos (`## 3. Regras e Campos`):** Tabelas diretas com regras de negócio, quem preenche cada campo e limites.
5. **Pontos Críticos e Salvaguardas (`## 4. Pontos Críticos e Salvaguardas`):** Lista numerada dos riscos (paginação, segurança, anti-fraude) com callouts e o motivo da trava.
6. **Decisões Alinhadas (`## 5. Decisões Alinhadas`):** Tabela com Ponto, Status (`🟢 Fechado` / `🟡 Em aberto`) e Definição.
7. **Critérios de Aceite (`## 6. Critérios de Aceite`):** Checklist objetivo (`- [ ] ...`) validável sem ler código.

## 6. Entrega
- Salve os arquivos `.md` solicitados e pergunte se o usuário deseja copiar para `Downloads`.
