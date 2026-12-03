---
description: Regras agnósticas de back-end (camadas, API, validação, erros, banco, segurança e evolução progressiva) adaptáveis ao contexto do projeto
paths:
  - "**/api/**"
  - "**/server/**"
  - "**/backend/**"
  - "**/*.service.*"
  - "**/*.controller.*"
  - "**/*.repository.*"
  - "**/*.sql"
  - "**/migrations/**"
  - "**/*.py"
  - "**/*.go"
  - "**/*.java"
  - "**/*.cs"
---

# Regras: Back-end Agnóstico e Adaptativo

Regra genérica e independente de linguagem/framework. Em caso de regra específica do projeto (`.agents/project.config.md` ou `.agents/learnings.md`), a configuração local prevalece.

## 0. Evolução Progressiva e Aprendizado com o Projeto
- **Back-end nascendo no decorrer do projeto:** ao criar a primeira rota, endpoint, service ou migration em um repositório onde `.agents/project.config.md` ainda tem `Back-end: não inicializado` (ou sem a seção), propor atualizar a seção `## Back-end` com stack, banco e estratégia de auth detectados, e rodar `refresh-map`.
- **Respeitar o padrão existente:** antes de criar qualquer módulo novo, ler `.agents/map.md` e `.agents/learnings.md` para seguir as convenções já adotadas no projeto.
- **Registrar padrões novos:** quando o usuário aprovar uma convenção de back-end (formato de erro, ORM, auth, naming), propor registro via `update-learnings` (`escopo: backend` ou `api`).

## 1. Separação de Camadas
- **Transporte / Handler / Controller:** recebe entrada, valida na borda, chama a regra de negócio e traduz o resultado para a resposta (HTTP, RPC, fila, CLI). Nunca concentra regra de negócio nem query direta.
- **Regra de negócio / Service / Use Case:** lógica de domínio desacoplada de detalhes de transporte (sem depender de `req`/`res`).
- **Persistência / Repository / Gateway:** acesso a banco de dados e integrações externas isolado; queries e mapeamentos ficam nesta camada.

## 2. Validação na Borda (Input & Env)
- Todo dado externo (`body`, `params`, `query`, `headers`, webhooks, arquivos e variáveis de ambiente) deve ser validado com schema antes de entrar na regra de negócio.
- Falhar rápido (`fail-fast`) na inicialização se uma variável de ambiente obrigatória estiver ausente.
- Nunca confiar em IDs, papéis (`role`) ou preços enviados pelo cliente sem revalidar no servidor.

## 3. Contratos de API e Tratamento de Erros
- **Status semânticos:** usar códigos coerentes (`200`/`201`/`204`, `400`/`422` validação, `401` não autenticado, `403` sem permissão, `404` não encontrado, `409` conflito, `500` erro interno).
- **Payload de erro padronizado:** retornar estrutura previsível (ex.: código de erro legível + mensagem segura + detalhes de validação quando aplicável).
- **Sem vazamento interno:** nunca expor stack trace, query SQL, credenciais ou detalhes de infraestrutura na resposta ao cliente.
- **Idempotência:** operações críticas (pagamentos, criação com retry, webhooks) devem suportar chave de idempotência ou proteção contra duplicidade.

## 4. Banco de Dados e Persistência
- **Queries parametrizadas:** proibido concatenar input externo em SQL ou comandos de banco.
- **Transações:** operações que alteram múltiplas tabelas/registros dependentes devem rodar dentro de transação atômica.
- **Performance básica:** evitar queries N+1 em loops, paginar listagens abertas e indexar chaves de busca/filtro frequentes.
- **Migrations:** alterações de schema sempre versionadas em migrations (nunca alteração manual silenciosa em produção).

## 5. Segurança e Observabilidade
- **Autenticação e Autorização:** checagem real sempre no servidor; validar posse do recurso (prevenção de IDOR) antes de ler/alterar.
- **Logs estruturados:** registrar contexto útil (ação, correlation/request ID, duração, erro) — **proibido** logar senhas, tokens, cookies ou dados pessoais sensíveis (PII).
- **Auditoria:** antes de liberar endpoints sensíveis ou mudanças de auth, acionar a skill `audit-security`.
