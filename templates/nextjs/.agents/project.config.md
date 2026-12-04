# project.config.md

## Contexto do agente
- **Mapa do projeto:** `.agents/map.md`
- **Learnings:** `.agents/learnings.md`
- **Preset base:** `nextjs`
- **Arquivos de referência:** `<opcional: ex. 1 componente base, 1 service, 1 teste padrão>`
- **Ignorar na leitura:** `node_modules/`, `.next/`, `out/`, `coverage/`

## Projeto e Stack
- **Nome:** `<a confirmar>`
- **Objetivo:** `<a confirmar>`
- **Linguagem / Runtime:** TypeScript / Node.js
- **Framework:** Next.js (App Router)
- **Estilização:** Tailwind CSS
- **Comandos principais:**
  - `dev`: `npm run dev`
  - `build`: `npm run build`
  - `typecheck`: `npx tsc --noEmit`
  - `lint`: `npm run lint`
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
- **TypeScript (`tsconfig.json`):** `strict: true` obrigatório (proibido desligar checagem de tipos)
- **ESLint (regras recomendadas no repo):**
  - `@typescript-eslint/ban-ts-comment`: `"error"` (bloqueia `@ts-ignore` sem justificativa)
  - `no-empty`: `"error"` (bloqueia `catch {}` silencioso)
  - `tailwindcss/no-arbitrary-value`: `"warn"` ou `"error"` quando Design System estiver ativo (evita `p-[18px]`, `bg-[#HEX]` avulsos)

## Estrutura de pastas
- **Raiz de código:** `src/` (ou `app/` na raiz — ajustar conforme repo)
- **Rotas (App Router):** `src/app/`
- **Features / Domínios:** `src/features/`
- **Componentes compartilhados:** `src/components/`
- **Hooks:** `src/hooks/`
- **Services / API:** `src/services/`
- **Tipos / Constantes:** `src/types/`, `src/constants/`
- **Convenção de arquivos:** `*.service.ts`, `*.mapper.ts`, `use*.ts`, `page.tsx`, `layout.tsx`

## Segurança
- **Sessão / Auth:** Cookie `httpOnly` + `SameSite=Lax` + `Secure` (nunca token em `localStorage`/`sessionStorage`)
- **Validação de dados externos:** schema (ex.: Zod) em Server Actions, Route Handlers e respostas de API
- **Variáveis de ambiente:** apenas valores públicos em `NEXT_PUBLIC_*`; segredos somente no servidor; `.env*` no `.gitignore`
- **Autorização:** sempre validada no servidor (middleware/Server Components/Route Handlers)

## Back-end
- **Status:** não inicializado *(preencher quando/se o projeto ganhar Route Handlers, Server Actions ou API dedicada)*
- **Runtime / Framework:** `<a confirmar>`
- **Banco de dados / ORM:** `<a confirmar>`
- **Padrão de erro / API:** `<a confirmar>`

## Design system
- **Existe design system:** não
- **Estilização:** Tailwind CSS
- **Tokens (cores / fonte):** `<a confirmar>`
- **Mapa tipográfico:** padrão Tailwind (`text-sm` 0.875rem, `text-base` 1rem, `text-lg` 1.125rem, `text-xl` 1.25rem, `text-2xl` 1.5rem, `text-3xl` 1.875rem, `text-4xl` 2.25rem)
- **Breakpoints:** padrão Tailwind (`sm` 640px, `md` 768px, `lg` 1024px, `xl` 1280px)
- **Componentes base:** `<a confirmar>`
- **Ícones (whitelist):** `<a confirmar>`
