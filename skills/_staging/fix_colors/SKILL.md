---
name: fix_colors
description: >-
  Audita, valida e padroniza cores e design tokens no Tailwind CSS e globals.css. Integrada à Carolzita (QA de Design System) para garantir veracidade visual e ausência de classes arbitrárias [#HEX] ou tokens inexistentes em novas telas.
---

# Fix Colors (Auditoria e Padronização de Design System)

## Overview
A skill **`fix_colors`** valida a conformidade visual e a adesão ao Design System do projeto. Ela atua em conjunto com a **`carolzita`** (QA autônomo): enquanto a Carolzita valida a integridade funcional (endpoints, componentes, testes), a `fix_colors` valida a **veracidade visual** contra o [globals.css](file:///c:/Code's/ContainerLab/webpage-app-service/app/globals.css), garantindo que nenhuma tela ou componente introduza cores arbitrárias fora da paleta corporativa.

---

## Gatilhos de Ativação
* Comando direto: `/fix_colors` ou menção a `fix_colors`.
* Criação de novas telas ou refatoração de páginas existentes.
* Validação de QA visual após migração ou `git pull`.
* Chamada complementar pela `carolzita` para validar integridade de CSS/Design Tokens.

---

## Workflow

### 1. Diagnóstico e Auditoria Inicial (Estado "Antes")
Execute o script de auditoria no diretório do serviço frontend:

```bash
python C:\Users\rapha\.gemini\config\skills\fix_colors\scripts\audit_colors.py --json
```

O script extrai os indicadores de base:
* Quantidade total de classes arbitrárias `[#HEX]` (ex: `bg-[#8B0000]`, `text-[#3B3030]`).
* Quantidade de tokens customizados órfãos (usados no `.tsx` mas ausentes no `@theme inline` do `globals.css`).
* Consistência da identidade visual corporativa (ex: unificação do vermelho institucional `red-primary` `#8B1D33`).

### 2. Loop de Correção (Regra de Conformidade)
* **Cenário A (<= 3 arquivos afetados):**
  * Registre no `@theme inline` do `globals.css` os tokens ausentes necessários.
  * Substitua as classes arbitrárias `[#HEX]` nos arquivos pelos tokens semânticos equivalentes.
  * Reexecute a auditoria para confirmar que o estado "Depois" zerou as violações.
* **Cenário B (> 3 arquivos afetados ou quebra de paleta):**
  * **Pare imediatamente.**
  * Gere um `implementation_plan.md` listando o inventário de cores encontradas, o mapeamento para tokens no `globals.css` e solicite aprovação do usuário.

### 3. Tabela Comparativa Obrigatória (Relatório Final)
Ao concluir a auditoria ou correção, é **obrigatório** apresentar a tabela comparativa geral no formato:

| Métrica | Antes | Depois |
| :--- | :---: | :---: |
| Classes utilitárias arbitrárias `[#HEX]` | X ocorrências | Y |
| Tokens customizados órfãos/inexistentes no CSS | X tokens (Y ocorrências) | Z |
| Cores institucionais PGFN unificadas | Status Inicial | Status Final |

---

## Regras de Engenharia
1. **Zero classes arbitrárias:** Toda cor visual deve ser consumida via classe de token registrada (ex: `text-red-primary`, `bg-cream-100`, `border-espresso-900/30`).
2. **Exceções Legítimas:** SVGs oficiais de terceiros (como logotipo Google) e regras internas de bibliotecas de gráficos (Recharts) são preservadas.
3. **Tailwind v4 First:** Definições devem residir exclusivamente dentro do bloco `@theme inline` de `app/globals.css`.
