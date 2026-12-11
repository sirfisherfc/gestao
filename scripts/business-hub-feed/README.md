# Feed do Sir Fisher no Business Hub

O projeto separado `sirfisher-business-hub-feed` no Cloudflare Pages atende
`/sir-fisher-produtos.jsonl.gz`. `catalogo.json` define os seis itens
aprovados, com IDs, textos em português, fotos e links do cardápio. O Worker
lê os preços em reais da publicação ativa e a disponibilidade do cardápio
pelas duas consultas públicas já usadas pelo site.

Para publicar uma revisão, copie `worker.mjs` para `_worker.js` em uma
pasta de saída. Restrinja `_routes.json` a `/sir-fisher-produtos.jsonl.gz`
e inclua um `404.html` para as demais rotas. Use
`wrangler pages deploy <pasta> --project-name sirfisher-business-hub-feed --branch main`.

O projeto usa as variáveis de produção `MENU_PUBLIC_ORIGIN`,
`MENU_PUBLIC_KEY` e `MENU_APPROVED_CATALOG` no Cloudflare. Use a chave
pública anônima do cardápio e o conteúdo de `catalogo.json`. Preserve os
identificadores ao atualizar a seleção. Confira se a URL entrega gzip válido
com os itens esperados antes de conectar ou trocar a origem no Business Hub.
