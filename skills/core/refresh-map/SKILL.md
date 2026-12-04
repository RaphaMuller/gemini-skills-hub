---
name: refresh-map
description: Use ao criar, mover ou remover módulos, ao iniciar em um projeto sem map.md, ou quando o usuário pedir para atualizar o mapa. Reconstrói o map.md a partir da estrutura real e propõe a atualização. Grava somente com OK.
---

# refresh-map

Pré-requisito: ler as seções **"Contexto do agente"** e **"Estrutura de pastas"** de `.agents/project.config.md` e o `.agents/map.md` atual.
- Se `.agents/` não existir: avisar e sugerir rodar `init-project` primeiro (ou prosseguir apenas se o usuário confirmar criar `.agents/map.md` avulso).

## Passos

1. **Listar a estrutura real.** Mapear a raiz de código e os módulos/pastas definidos em `.agents/project.config.md` (ex.: `features/`, `modules/`, `services/`, `components/`, `routes/`, `cmd/`, `pkg/`). Cobrir **front-end e back-end** quando existirem (ex.: `app/`, `src/server/`, `routers/`, `models/`, `repositories/`, `schemas/`). Profundidade: até o nível de módulo.
2. **Derivar a responsabilidade** de cada módulo a partir dos nomes de pastas e sufixos de arquivos (`*.service.*`, `*.controller.*`, `*.repository.*`, `use*.ts`, `*.mapper.*`, `page.tsx`...).
3. **Não inventar.** Responsabilidade que não dá para confirmar fica `<a confirmar>` e vira pergunta ao usuário.
4. **Comparar** com o `.agents/map.md` atual: módulos novos, removidos, movidos e com responsabilidade mudada.
5. **Propor o diff** ao usuário, em vez de reescrever o arquivo inteiro.
6. **Gravar com OK.** Atualizar a data do cabeçalho (`Atualizado em: YYYY-MM-DD`).

## Saída esperada

```
[refresh-map] src/
  novos:      src/features/orders/ (UI de pedidos, service, mapper)
  removidos:  nenhum
  movidos:    nenhum
  a confirmar: src/features/orders/ responsabilidade de "checkout"
  gravar?     1. sim (recomendada)  2. ajustar  3. descartar
```
