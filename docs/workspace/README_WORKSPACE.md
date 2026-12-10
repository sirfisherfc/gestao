# Workspace Sir Fisher

Esta pasta e o ponto de entrada do ecossistema digital do restaurante. Ela nao
e um repositorio Git unico: contem tres projetos independentes, cada qual com
seu proprio historico, remoto e deploy.

| Projeto | Pasta local | Repositorio oficial | Branch principal | Finalidade |
| --- | --- | --- | --- | --- |
| Site institucional | `site/` | `sirfisherfc/site` | `main` | Site publico em `sirfisher.com.br`, publicado no Cloudflare Pages |
| Reservas | `reservas/` | `sirfisherfc/reservas` | `main` | Portal em `reservas.sirfisher.com.br` |
| Gestao financeira | `gestao/` | `sirfisherfc/gestao` | `main` | Painel em `admin.sirfisher.com.br` |

## Organizacao local

- `site/.github/workflows/publicar.yml`: publica a `main` do site no projeto
  `sirfisher-site` do Cloudflare Pages. O roteiro de operacao esta em
  `gestao/docs/CLOUDFLARE_SEGURANCA.md`.
- `site/_materiais/`: fotos-fonte, diagnosticos e briefs locais do site. Sao
  ignorados pelo Git; os derivados publicados vivem no proprio site.
- `site/tools/analytics/`: scripts de Analytics, Google Business Profile e
  midia. Credenciais e ambiente virtual continuam ignorados pelo Git.
- `gestao/scripts/instagram_analytics/`: cliente oficial e MCP de leitura do
  Instagram proprio, compartilhado pelas IAs. Configuracao, provas e limites
  em `gestao/docs/INTEGRACAO_INSTAGRAM_ANALYTICS.md`.
- `gestao/scripts/teknisa/`: ferramenta padrao para operacoes do Teknisa.
  Guia em `gestao/scripts/teknisa/README.md`; consultar os comandos antes
  de repetir a navegacao por registros no painel.
- `reservas/output/` e `reservas/tmp/`: artefatos locais gerados, ignorados
  pelo Git.
- `gestao/_Backups/`: bundles locais de recuperacao do painel financeiro,
  ignorados pelo Git.
- `.claude/`: configuracao local do workspace.
- `reservas/.env.local`: credencial Supabase privada, sincronizada pelo
  OneDrive entre os dois PCs e ignorada pelo Git. Verificar o acesso com
  `python site/tools/analytics/supabase_credentials.py`, sem abrir ou imprimir
  o arquivo. O local e o procedimento tambem constam em `AGENTS.md`.

Os tres projetos compartilham o Supabase `portal` (ref
`lucpxoynpvogkvzepagi`), mas cada um deve ser alterado, testado e enviado no
seu proprio repositorio. O antigo banco Durth Vader nao e utilizado.
