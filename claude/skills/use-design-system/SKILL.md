---
name: use-design-system
description: Use ao criar ou alterar UI de site ou web app (página, seção, componente); não usar em vídeo/Remotion, CLI, biblioteca ou backend. Mapeia cada elemento para o design system existente e, em projeto sem design system, conduz perguntas, mostra um mini layout em caracteres e só então compõe.
---

# use-design-system

Pré-requisito: ler `~/.claude/rules/frontend.md` e a seção **"Design system"** de `.agents/project.config.md`.
- Se `.agents/project.config.md` não existir: avisar e sugerir rodar `init-project` primeiro (ou seguir pelo Fluxo B e registrar ao criar o config).
- Em conflito, `.agents/project.config.md` vence.

## Passo 0: o projeto tem design system?

Ler `.agents/project.config.md`:

- "Existe design system" = sim, e tokens, mapa tipográfico e breakpoints preenchidos -> **Fluxo A**.
- "Existe design system" = não, ou campos essenciais vazios -> **Fluxo B**.

## Fluxo A: mapeamento (design system existe)

1. Listar cada elemento do pedido (estrutura, texto, ação, ícone, estado).
2. Para cada um, mapear para: componente base | token | elemento HTML semântico.
3. Imprimir o mapeamento:

```
[use-design-system] HomeHeader
  <header>                       raiz semântica
    <nav aria-label="Principal"> link x3     -> Link (base)
    h1  texto: text-3xl md:text-4xl lg:text-5xl
    button                       -> Button variant=primary size=md
  NÃO EXISTE: nenhum
```

4. Se houver "NÃO EXISTE", parar e perguntar. Não inventar.
5. Sem pendências: seguir para o código, estrutura semântica primeiro e tokens depois.

## Fluxo B: sem design system

Não escrever código ainda.

### B1. Perguntar

Usar `AskUserQuestion` quando disponível; senão, perguntas curtas em texto. **Uma pergunta por vez**, com opções numeradas e a recomendada primeiro (regra global `CLAUDE.md` §3). Cobrir, em sequência:

1. Estilo: Tailwind (qual versão: 3.x ou 4.x) ou outro.
2. Cores: marca e semânticas (primary, secondary, danger, success, warning, neutros). Tema claro, escuro ou ambos.
3. Fonte: família e pesos.
4. Escala tipográfica: aceitar o mapa padrão do config (classe -> rem) e a escala por papel, ou ajustar.
5. Breakpoints: aceitar os padrões do config ou ajustar.
6. Componentes base iniciais (Button, Input, Link, Modal...).
7. Biblioteca de ícones e quais ícones entram na whitelist.
8. Referência visual (link, print, descrição) se existir.

Pergunta já respondida no pedido não se repete. Resposta vaga = assumir o padrão do config e dizer qual padrão assumiu.

### B2. Registrar

Propor as respostas no formato da seção **"Design system"** de `.agents/project.config.md` e mostrar ao usuário. Gravar no config após OK.

### B3. Mini layout em caracteres

Antes de qualquer código, enviar o layout em ASCII, em duas versões (mobile e desktop), com os landmarks, os níveis de heading, os componentes base e a classe de texto por papel.

```
MOBILE (base)                      DESKTOP (lg)
+----------------------+           +------------------------------------------+
| <header>             |           | <header>                                 |
|  [logo]       [menu] |           |  [logo]        <nav> Link Link Link      |
+----------------------+           +------------------------------------------+
| <main>               |           | <main>                                   |
|  <section>           |           |  <section>                  [imagem]     |
|   h1 text-3xl        |           |   h1 text-5xl                            |
|   p  text-base       |           |   p  text-base                           |
|   [Button primary]   |           |   [Button primary]                       |
|  </section>          |           |  </section>                              |
+----------------------+           +------------------------------------------+
| <footer>             |           | <footer>                                 |
+----------------------+           +------------------------------------------+
```

Regras do layout:
- Mostrar só o que foi pedido. Nada de bloco, ícone ou badge extra.
- Marcar o que é componente base `[Nome variant]` e o que é elemento semântico `<tag>`.
- Fechar com: `Perguntas abertas: nenhuma | <lista>`.

### B4. Aguardar aprovação

Parar. Seguir somente após o usuário aprovar ou ajustar o layout. Ajuste pedido: reenviar o layout atualizado.

### B5. Compor

1. Esqueleto semântico primeiro (landmarks, headings, listas, formulários), sem estilo.
2. Aplicar tokens e classes do mapa, mobile-first.
3. Criar componentes base somente os aprovados em B1/B3.
4. Conferir: sem valor solto, sem `px` em texto, sem `div` onde há elemento semântico, sem elemento fora do layout aprovado.

## Saída esperada (resumo final)

```
[use-design-system] fluxo B concluído
  config atualizado: Design system (tokens, tipografia, breakpoints)
  layout aprovado:   sim
  criado:            src/features/home/HomeHeader.tsx
  fora do layout:    nenhum
```
