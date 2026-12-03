---
name: audit-security
description: Use quando o usuário pedir revisão ou auditoria de segurança do projeto, de uma feature ou de um diff. Varre padrões de risco e devolve relatório com severidade, sem alterar código.
---

# audit-security

Pré-requisito: ler a seção **"Segurança"** de `.agents/project.config.md` (se existir).
- Se `.agents/project.config.md` não existir: executar a auditoria com o checklist padrão abaixo e sinalizar nos itens não verificados que o projeto ainda não tem `.agents/` configurado (`init-project`).

**Esta skill apenas reporta. Não altera arquivos.** Correções só após pedido do usuário.

## Escopo

Perguntar apenas se não estiver claro: projeto inteiro, uma feature/módulo (path) ou o diff atual. Padrão: o que o usuário indicou.

## Verificações

Buscar cada padrão no escopo e registrar path e linha.

1. **Segredos:** chaves, tokens e senhas hardcoded; `.env` versionado; `.gitignore` sem `.env`; variáveis com prefixo público (`NEXT_PUBLIC_*`, `VITE_*`) contendo segredo.
2. **Injeção e XSS:**
   - Front-end: `dangerouslySetInnerHTML`, `innerHTML`, `eval`, `new Function`, `document.write`; URL de usuário sem validação de protocolo; `target="_blank"` sem `rel`.
   - Back-end / CLI: concatenação direta em SQL, shell (`exec`/`spawn` com input externo) ou path traversal (`../` em leitura/escrita de arquivos).
3. **Sessão:** token em `localStorage` ou `sessionStorage`; token ou dado sensível em URL/query string; cookie de sessão sem `httpOnly`/`Secure`/`SameSite`.
4. **Validação:** dado externo usado sem schema (body HTTP, resposta de API, query string, params, storage, env).
5. **Dependências:** pacote novo no manifesto (`package.json`, `requirements.txt`, `pyproject.toml`, `go.mod`, `Cargo.toml`) sem pedido; nomes suspeitos (typosquatting); pacote sem manutenção aparente.
6. **Exposição:** `console.log`/logs de usuário, sessão, segredo ou resposta de auth; stack trace ou erro interno exibido ao cliente/UI.
7. **Rede:** URL fixa no código; `http://` em produção; verificação de TLS desativada (`rejectUnauthorized: false`); CORS `*` com credenciais.
8. **Autorização:** regra de permissão apenas no front-end, ou endpoint/action sem checagem de autenticação/autorização (IDOR).
9. **Bypass:** `@ts-ignore`, `eslint-disable`, `# noqa` ou desativação de checagem em trecho sensível.

## Severidade

- **Crítica:** segredo exposto, token em storage, injeção (SQL/command/path traversal), execução dinâmica com dado externo, endpoint sensível sem auth.
- **Alta:** XSS provável, dado sensível em log ou URL, TLS desativado, CORS `*` com credenciais.
- **Média:** validação ausente, dependência não verificada, URL fixa.
- **Baixa:** `rel` ausente, `console.log` sem dado sensível.

## Saída esperada

```
[audit-security] escopo: src/features/auth

CRÍTICA (1)
  src/features/auth/useLogin.ts:42  token em localStorage

ALTA (1)
  src/features/auth/AuthPage.tsx:17  dangerouslySetInnerHTML sem sanitização

MÉDIA (0)
BAIXA (1)
  src/components/ExternalLink.tsx:9  target="_blank" sem rel

Depende do backend: autorização de rotas (verificar no servidor)
Itens não verificados: <o que ficou fora e por quê>
```

Se nada for encontrado em uma categoria, escrever "0". Não omitir categorias. Nunca imprimir o valor de um segredo encontrado, apenas path e linha.
