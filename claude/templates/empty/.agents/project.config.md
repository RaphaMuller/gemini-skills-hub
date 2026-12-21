# project.config.md

## Contexto do agente
- **Mapa do projeto:** `.agents/map.md`
- **Learnings:** `.agents/learnings.md`
- **Preset base:** `empty`
- **Arquivos de referência:** `<opcional: ex. 1 service, 1 componente, 1 teste padrão>`
- **Ignorar na leitura:** `node_modules/`, `dist/`, `build/`, `.next/`

## Projeto e Stack
- **Nome:** `<a confirmar>`
- **Objetivo:** `<a confirmar>`
- **Linguagem / Runtime:** `<a confirmar>`
- **Framework:** `<a confirmar>`
- **Comandos principais:**
  - `dev`: `<a confirmar>`
  - `build`: `<a confirmar>`
  - `typecheck`: `<a confirmar>`
  - `lint`: `<a confirmar>`
  - `format`: `<a confirmar>` (ex.: `npm run format:check` / `npm run format:write`, `ruff format`)
  - `test`: `<a confirmar>`

## Execução local (como subir)
- **Pré-requisitos:** `<a confirmar>` (ex.: Docker iniciado, `.env` baseado em `.env.example`, infra/serviços dependentes)
- **Infra / dependências externas:** `<a confirmar>` (ex.: `docker compose up -d` do repo de infraestrutura)
- **Subir a aplicação:** `<a confirmar>`
- **URL / porta local:** `<a confirmar>`

## Testes e tratamento de erros
- **Rodar testes:** `<a confirmar>` (unitário / integração / e2e)
- **Convenção de testes:** `<a confirmar>` (pasta, nome de arquivo, fixtures)
- **Erros esperados da lib/framework:** `<a confirmar>` (ex.: FastAPI → `HTTPException`, `RequestValidationError` 422; Next.js → `notFound()`, erros de Server Action)
- **Padrão de erro retornado ao cliente:** `<a confirmar>`
## Travas determinísticas (Lint & Compiler)
- **Checagem estática / Linter:** `<a confirmar>` (ex.: `tsc --noEmit`, `eslint`, `ruff`, `golangci-lint`)

## Estrutura de pastas
- **Raiz de código:** `src/`
- **Módulos / Features:** `<a confirmar>`
- **Compartilhados:** `<a confirmar>`
- **Convenção de arquivos:** `<a confirmar>`

## Segurança
- **Sessão / Auth:** `<a confirmar>` (nunca token em `localStorage`/`sessionStorage`)
- **Validação de dados externos:** `<a confirmar>`
- **Variáveis de ambiente:** `.env` fora do Git (`.gitignore` obrigatório)
- **Restrições específicas:** nenhuma

## Back-end
- **Status:** não inicializado *(preencher quando/se o projeto ganhar camada de servidor/API)*
- **Runtime / Framework:** `<a confirmar>`
- **Banco de dados / ORM:** `<a confirmar>`
- **Padrão de erro / API:** `<a confirmar>`

## Design system
- **Existe design system:** não
- **Estilização:** `<a confirmar>`
- **Tokens (cores / fonte):** `<a confirmar>`
- **Mapa tipográfico:** `<a confirmar>`
- **Breakpoints:** `<a confirmar>`
- **Componentes base:** `<a confirmar>`
- **Ícones (whitelist):** `<a confirmar>`
