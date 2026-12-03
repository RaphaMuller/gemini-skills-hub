---
description: Regras semiglobais (FE + BE) de construção de funções determinísticas, nomenclatura clara (EN/PT), mocks, imports e legibilidade para humanos e LLMs
paths:
  - "**/*.ts"
  - "**/*.tsx"
  - "**/*.js"
  - "**/*.jsx"
  - "**/*.py"
  - "**/*.go"
  - "**/*.java"
  - "**/*.cs"
---

# Regras: Construção de Funções e Legibilidade (FE + BE)

Baseada em **Clean Code**, **Functional Core / Imperative Shell**, **Guard Clauses** e **Locality of Behavior**. Em caso de convenção específica em `.agents/project.config.md` ou `.agents/learnings.md`, o projeto vence.

## 1. Determinismo e Pureza
- **Mesma entrada → mesma saída:** funções de regra de negócio, cálculo, formatação e mapeamento devem ser puras e sem efeitos colaterais ocultos.
- **Isolar I/O e estado externo:** banco, HTTP, relógio (`Date.now`), `Math.random` e leitura de env ficam nas bordas (ou entram como parâmetro) para manter o núcleo previsível e testável.
- **Sem mutação silenciosa:** não alterar objetos/arrays recebidos por parâmetro; retornar um novo valor.

## 2. Escopo Único (Uma Função, Um Caso)
- Cada função resolve **apenas um caso concreto** e faz exatamente o que o nome promete.
- **Proibido parâmetro booleano de controle** que muda o comportamento interno (ex.: `formatUser(user, isAdmin, short)`). Em vez disso, criar funções separadas (`formatAdminUser`, `formatUserSummary`).
- **Regra dos 3 (sem abstração prematura):** não criar abstração genérica para 1 único uso; manter a função próxima de onde é chamada até existir reuso real.

## 3. Nomenclatura Clara (Fácil em Inglês e Português)
- **Estrutura:** `verbo + objeto de domínio` (ex.: `calculateOrderTotal`, `validateEmailFormat`, `fetchActiveUsers`).
- **Booleanos:** sempre prefixados com `is`, `has`, `can` ou `should` (`isSessionExpired`, `hasPermission`).
- **Vocabulário acessível (EN/PT):** usar palavras simples, diretas e fáceis de entender tanto para quem lê em inglês quanto em português; evitar jargões obscuros e abreviações crípticas (`usr`, `amt`, `mgr`, `fn`, `res2`).
- **Consistência de idioma:** não misturar idiomas no mesmo identificador (proibido `buscarUserById`, `createPedido`).
- **Proibido nomes genéricos:** `handleData`, `process`, `doStuff`, `helper`, `utils` sem qualificador de domínio.

## 4. Mocks, Fixtures e Imports
- **Mocks nomeados pelo cenário real:** `expiredSessionMock`, `emptyCartFixture`, `invalidCpfPayload` — **proibido** `mock1`, `fakeData`, `testObj`.
- **Imports explícitos e ordenados:** externos → internos de domínio → relativos. Evitar re-exports/barrels (`index.ts`) que escondam a origem real do símbolo ou gerem dependência circular.

## 5. Leitura Linear (Humano + LLM)
- **Guard clauses (`early return`):** validar casos inválidos ou de borda no topo e retornar cedo; máximo de 2 níveis de aninhamento.
- **Assinatura autoexplicativa:** tipos de entrada e retorno explícitos na declaração da função (sem `any` ou retorno implícito opaco em funções exportadas).
- **Sem efeitos mágicos:** evitar callbacks implícitos, variáveis globais mutáveis ou cadeias longas que exijam abrir 5 arquivos para entender 1 fluxo.

## 6. Verificação, Dependências e Erros
- **Loop de verificação obrigatório:** após alterar código, rodar o comando de verificação do projeto (`typecheck`, `lint` ou `test` em `.agents/project.config.md`). Se falhar, ler o erro real e corrigir antes de entregar.
- **Anti dependências e APIs fantasmas:** nunca inventar nome de pacote, versão ou método de biblioteca. Checar o manifesto do projeto (`package.json`, `pyproject.toml`, `go.mod`, etc.) antes de importar.
- **Zero-tolerance para engolir erros:** proibido `catch {}` vazio, `@ts-ignore`, `eslint-disable` ou `# noqa` para fazer o build passar; corrigir sempre a causa raiz.
