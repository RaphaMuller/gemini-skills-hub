---
trigger: glob
globs: "**/*.test.*, **/*.spec.*, **/__tests__/**, **/tests/**"
description: "Regras agnósticas de testes confiáveis (comportamento, casos de borda, uso consciente de mocks e prevenção de falsos positivos)."
---

# Regras: Testes Confiáveis (Anti "Green Test, Wrong Behavior")

Em caso de convenção específica em `.agents/project.config.md` ou `.agents/learnings.md`, o projeto vence.

## 1. Testar Comportamento, Não Implementação
- Validar **entradas, saídas e efeitos observáveis** — nunca detalhes internos privados que quebram em qualquer refatoração.
- **Anti falso positivo:** o teste deve falhar se a regra de negócio for quebrada; nunca escrever asserções moldadas apenas para passar na implementação atual.

## 2. Casos de Borda e Erro Obrigatórios
- Além do *happy path*, toda funcionalidade não-trivial deve cobrir:
  - Entrada inválida, nula ou vazia.
  - Limites de domínio (ex.: `0`, negativo, máximo permitido, permissão negada).
  - Falha de dependência externa (timeout, erro HTTP, registro não encontrado).

## 3. Uso Consciente de Mocks
- **Proibido** mockar a própria unidade sob teste ou substituir o sistema inteiro por mocks a ponto de o teste não validar nada real.
- Preferir **testes de integração** nas fronteiras críticas (rotas, banco, validação de schema) e mocks apenas em I/O externo (APIs de terceiros, relógio, envio de e-mail).
- Mocks e fixtures devem ter nomes do cenário real (`expiredSessionMock`, `invalidOrderPayload`), nunca `mock1` ou `fakeData`.

## 4. Isolamento e Determinismo
- Cada teste deve ser independente (sem depender da ordem de execução nem vazar estado global para o próximo).
- Evitar `sleep`/timeouts fixos; usar relógio controlado ou espera baseada em condição.
