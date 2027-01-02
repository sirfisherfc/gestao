# AGENTS.md

## Contexto do projeto

Este é o projeto **sirfisher-app**, o painel financeiro do restaurante Sir Fisher. A aplicação usa front-end em HTML, CSS e JavaScript, scripts Python para importação de dados, Supabase/Postgres como camada de dados e GitHub Pages para publicação do front-end.

- **Repositório GitHub Oficial**: `https://github.com/sirfisherfc/gestao` (conta corporativa `sirfisherfc`, migrado de `durthvader/sirfisher`).
- **Domínio de Produção**: `https://admin.sirfisher.com.br` (publicado via GitHub Pages em `sirfisherfc.github.io`).
- **Banco de Dados Supabase (UNIFICADO)**: Projeto **`portal`** (Project Ref: `lucpxoynpvogkvzepagi`, Região `sa-east-1` / São Paulo). Este banco unifica tanto o **Painel Financeiro** quanto o **Sistema de Reservas** (`reservas.sirfisher.com.br`).
- **Banco de Dados Legado**: O projeto antigo `qqefegpievdlaprwzktx` na conta `Durth Vader` foi **PAUSADO** e não deve mais ser referenciado.

Este arquivo é a fonte canônica das instruções operacionais para qualquer IA que trabalhe no repositório, incluindo Claude Code e Codex. O `CLAUDE.md` importa este arquivo e deve conter apenas orientações exclusivas do Claude Code.

## Estrutura principal

- Páginas HTML na raiz: `index.html`, `vendas.html`, `caixa.html`, `despesas.html`, `dre.html`, `classificar_excecoes.html`, `analise_individual.html` e `venda_especie.html`.
- `scripts/importacao/`: scripts Python de importação e arquivos `.bat` usados para executar os fluxos locais.
- `supabase/`: migrations SQL e arquivos relacionados à estrutura do Supabase/Postgres. As migrations ficam em `supabase/migrations/`.
- `docs/`: documentação técnica, incluindo referências sobre o schema do Supabase.
- `.github/workflows/`: automações do GitHub Actions, incluindo o deploy do GitHub Pages.
- Arquivos de configuração relevantes: `.gitignore`, `.mcp.json`, `CLAUDE.md` e este `AGENTS.md`. O `.mcp.json` deve ser tratado como configuração local e seu conteúdo sensível nunca deve ser exposto.

## Regras obrigatórias antes de iniciar qualquer tarefa

1. Ler este `AGENTS.md` e o `CLAUDE.md`, se existir.
2. Executar `git status`.
3. Verificar se há arquivos modificados, staged ou untracked.
4. Não iniciar trabalho se houver alterações pendentes sem antes explicar ao usuário o estado encontrado e definir como preservá-las.
5. Com a árvore de trabalho limpa, executar `git pull --ff-only origin main` antes de começar uma tarefa nova.
6. Confirmar que a branch ativa e o diretório do repositório são os esperados antes de editar arquivos.
7. Ler também o `../AGENTS.md`, quando existir, e conferir a sincronização dos repositórios `site` e `reservas`, além dos arquivos de orientação da raiz. Em um clone independente, consultar a cópia versionada das instruções gerais em `docs/workspace/AGENTS_WORKSPACE.md` e sincronizar os repositórios disponíveis.

## Autorização permanente para concluir e sincronizar

- Em 05/10/2026, o usuário autorizou todas as IAs, incluindo Codex e Claude Code, a validar, adicionar, commitar, dar push para `main` e publicar as alterações solicitadas, sem pedir confirmação novamente para essas etapas.
- A autorização inclui documentação, ajustes de instruções e migrations não destrutivas necessárias ao pedido, com revisão do diff e verificações de destino e resultado. Ferramentas configuradas somente para leitura continuam somente para leitura.
- Sempre concluir a tarefa com os repositórios do workspace sincronizados. Revisar alterações existentes e preservá-las; não adicionar arquivos desconhecidos, segredos ou dados brutos apenas para deixar a árvore limpa.
- Manter as orientações da raiz idênticas às cópias em `docs/workspace/` e enviar suas mudanças com o repositório de gestão.
- Ações destrutivas, descarte de mudanças, force push e trabalho fora do escopo continuam exigindo autorização específica.

## Regras de Git

- Apenas uma IA deve trabalhar no repositório por vez.
- Nunca trabalhar simultaneamente com Claude e Codex na mesma branch.
- Sempre terminar a tarefa executando `git status`.
- Adicionar e commitar apenas arquivos diretamente relacionados à tarefa.
- Usar mensagens de commit claras, específicas e compatíveis com a alteração realizada.
- Fazer push somente depois das validações aplicáveis e da revisão do conjunto de arquivos do commit.
- Não commitar arquivos sensíveis, CSVs, relatórios brutos, `.env`, `.env.*`, arquivos locais ou backups.
- Não usar comandos destrutivos para descartar alterações sem autorização explícita.
- Respeitar o trabalho existente no diretório e nunca sobrescrever mudanças de outra pessoa ou IA sem necessidade.

## Segurança e dados sensíveis

- Nunca expor chaves, tokens, senhas, URLs privadas, credenciais ou dados financeiros em respostas, logs, commits ou documentação.
- Nunca exibir conteúdo de CSV financeiro.
- Nunca commitar `.env`, `.env.*`, arquivos `*.local`, relatórios financeiros, CSVs, XLSX, XLS ou dados brutos.
- Respeitar integralmente o `.gitignore` e revisar `git status` antes de qualquer commit.
- Tratar chaves Supabase `service_role`, tokens, senhas e `DATABASE_URL` como segredos.
- Usar o acesso MCP ao Supabase apenas para leitura, análise de schema, tabelas, views e conferência de dados; não revelar configurações de conexão.

## Supabase e banco de dados

- Validar a regra de negócio e a origem dos dados antes de criar ou modificar dashboards, métricas ou consultas.
- Não executar SQL destrutivo sem aprovação explícita do usuário.
- Não alterar migrations antigas sem autorização explícita.
- Preferir uma nova migration em `supabase/migrations/` quando uma mudança estrutural for necessária.
- Antes de criar uma migration, conferir a maior versão já existente com `ls supabase/migrations/` (não apenas `git log`) e usar um número maior. Isso evita colisão de versão quando a outra IA já criou uma migration com o mesmo timestamp — o runner aplica por número e pula silenciosamente a duplicada, deixando a segunda sem efeito mesmo constando como "aplicada".
- Escrever migrations idempotentes/re-executáveis: `create table/index if not exists`, `create or replace` em funções e views, `drop ... if exists` antes de recriar policy ou trigger, e `on conflict` em seeds. A verificação "Supabase Preview" reprocessa as migrations do zero e falha em statements não-idempotentes.
- Antes de criar uma migration, explicar o problema, os objetos afetados, o SQL proposto e os riscos.
- Revisar e validar as migrations relacionadas ao pedido antes de publicá-las, dentro da autorização permanente. Conferir se foram realmente aplicadas; não presumir aplicação automática pelo push. Se necessário, usar o fluxo de implantação com escrita autorizado do projeto e registrar a versão na mesma transação. Verificar a nova função antes de publicar páginas que dependam dela.
- Documentar qualquer alteração de schema, tabela, view, materialized view, function, trigger ou policy.
- Não assumir que uma divergência financeira é erro de código ou banco sem validar a origem, o período, a regra de cálculo e a completude dos dados.
- Não alterar diretamente o banco por ferramentas configuradas apenas para leitura.
- **Atenção à Coexistência no Banco Unificado**: O banco Supabase `portal` (`lucpxoynpvogkvzepagi`) hospeda simultaneamente as tabelas financeiras e as tabelas do sistema de reservas (`reservations`, `customers`, `reservation_status_history`, `access_requests`, `restaurant_settings`, `availability_rules`, `blocked_dates`, `blocked_time_slots`, `notification_queue`, `ad_conversion_events`, `app_users`). **NUNCA alterar, renomear ou dropar tabelas do sistema de reservas.**
- **Grants explícitos em novas tabelas e views (desde 30/10/2026)**: o Supabase deixou de conceder acesso automático da Data API (supabase-js, PostgREST, GraphQL) a tabelas, views e materialized views criadas em `public`, inclusive no Supabase Preview, que reaplica as migrations do zero. A migration que cria o objeto deve trazer, no mesmo arquivo, os grants de cada papel que vai usá-lo, só com os privilégios necessários:
  - `authenticated`: toda nova view `public.app_*` recebe `GRANT SELECT ON public.app_* TO authenticated;`; tabelas recebem só o que as páginas usam.
  - `service_role`: conceder sempre que uma Edge Function do `reservas` ou um script com chave de serviço acessar o objeto pela API. A chave de serviço ignora RLS, mas não dispensa o grant. Modelo: `20260930010000_eventos_confirmacao_agenda.sql`.
  - `anon`: nada, salvo objeto público por decisão explícita (hoje só `cardapio_publico`, `cardapio_esgotados`, `restaurant_settings` e `rv_table_state`). O proprietário pediu em 11/12/2026 que itens esgotados saíssem do cardápio do cliente. `cardapio_esgotados` retorna apenas identificadores públicos, sem prazos ou motivos. O acesso anônimo geral foi fechado em `20260703160000`.
  - `drop` + `create` gera um objeto novo e perde os grants; repeti-los ao recriar. `create or replace view` preserva. Os importadores Python conectam como `postgres` (dono) e não dependem desses grants. Sem o grant, a API responde `permission denied` (`42501`).
- **EXECUTE de funções (desde 06/12/2026, `20261206120300`)**: funções novas criadas pelo `postgres` no `public` nascem executáveis só por `authenticated`, `service_role` e `supabase_read_only_user`; PUBLIC e `anon` ficam de fora. Nos schemas `private` e `instagram_support` o padrão continua dando EXECUTE a PUBLIC.
  - Função que uma página pública chama sem login precisa de `grant execute ... to anon` na própria migration e deve entrar na lista pública da `20261206120300`. Hoje são nove: `app_configuracao_operacional`, `fn_cancel_reservation_public`, `fn_create_reservation`, `fn_revoke_advertising_consent`, `get_available_time_slots`, `register_site_visit`, `rv_create_prebooking`, `rv_public_event` e `rv_simulate`.
  - Qualquer conta Google com login vira `authenticated`. Toda função `security definer` que grava, apaga ou expõe dado precisa conferir o papel por dentro (`usuario_tem_papel`, `usuario_pode_acessar_pagina`, `rv_require_admin`), ou não pode ter EXECUTE para `authenticated`. Manutenção pesada (`refresh_painel`, `recalcular_saldo_fechamento`) fica só com `service_role` e o dono; o painel usa `solicitar_refresh_painel`.
  - Não revogar o EXECUTE de `authenticated` nas funções usadas pelas views `app_*`: o Postgres confere a permissão de função de quem consulta a view. Funções de gatilho não precisam de EXECUTE para disparar.
  - Parâmetros de negócio (`public.parametros`) só saem pela API para quem tem papel ativo: `app_configuracao_operacional()` devolve `parametros` vazio para os demais, e `parametro_valor()` chamada direto por `/rpc` exige papel (`20261206120100`).


### Padrão das views `app_*` e avisos do Security Advisor (decisão intencional)

- As views `public.app_*` usam `security_barrier = true, security_invoker = false`, com checagem de papel no `WHERE` (`usuario_tem_papel` ou `usuario_pode_acessar_pagina`) e `grant select` apenas para `authenticated`. Isso é **intencional**: as materialized views de origem não suportam RLS e o gate fica na própria view.
- Os avisos `security_definer_view` do Security Advisor sobre essas views são **aceitos** — não "corrigir" convertendo para `security_invoker = true` + funções `private.ler_*` sem decisão explícita do usuário. Isso já foi feito (20260703120000) e regrediu acidentalmente no dia seguinte (20260704000000); além disso, função `security definer` não é inlinada pelo planner, o que bloqueia predicate pushdown e já causou timeout no projeto (ver 20260730000000).
- Views expostas na Data API **não podem referenciar `auth.users` diretamente** (aviso `auth_users_exposed`, esse sim deve ser corrigido sempre). Para exibir nome de usuário, usar `private.nome_exibicao_usuario(uuid)` (criada em 20260749000000).
- Outros avisos aceitos, com motivo: `function_search_path_mutable` em `so_digitos` (adicionar `SET search_path` impediria o inlining de função usada linha a linha em views/joins — risco de timeout; o corpo só usa builtins do `pg_catalog`); `extension_in_public` para `unaccent` (mover a extensão pode quebrar `normaliza_nome`); `rls_enabled_no_policy` nível INFO (tabelas com RLS ligado e sem policy negam tudo por padrão — o acesso é via views/RPC).

## Instagram proprio e analytics

- O MCP local `instagram_analytics` le somente conteudo proprio e metricas
  do `@sirfisherfc`, reutilizando `META_IG_TOKEN` pelo carregador do GBP.
  Guia: `docs/INTEGRACAO_INSTAGRAM_ANALYTICS.md`.
- Confirmar identidade antes de interpretar resultados. Usar o cache e ate
  30 dias; nao somar alcances nem atribuir um post a reservas sem identificador.
- O servidor oferece sete ferramentas fixas de leitura. Nao expor o comando
  GBP que pode publicar nem rotas genericas. Token/configuracoes permanecem
  privados; as permissoes amplas do token existente nao ampliam este escopo.

## Atendimento Instagram: modelo, WhatsApp e spam

- O WhatsApp do restaurante é (85) 98854-4274, confirmado em 28/12/2026.
  No Jotform use https://www.sirfisher.com.br/whatsapp/ em texto simples.
  O site encaminha ao contato. Mantenha os dígitos fora das respostas,
  inclusive ao corrigir um contato vindo de uma imagem ou do histórico.
- Antes de reutilizar arte que traga telefone, confira a imagem exportada
  com `powershell.exe -NoProfile -File scripts/instagram_analytics/conferir_telefone.ps1 "arte.png"`
  no Windows e leia o rodapé ampliado. Em caso de divergência, corrija
  a matriz e confira de novo. Veja o caso de 28/12 em
  `docs/instagram-atendimento/JOTFORM.md`.

Estado atual desde 02/11/2026: o Direct de `@sirfisherfc` usa o Jotform,
com respostas ativas. O piloto próprio Supabase/Gemini está pausado e a
preparação OpenAI API segue sem ativação para clientes. Consultar primeiro
`docs/instagram-atendimento/JOTFORM.md` para operação, limites e pausas.
As regras de Gemini, fila e filtro do código próprio abaixo se referem ao
piloto preservado. Não retomá-lo junto do Jotform. Conversas ficam no
histórico Jotform mesmo com memória entre sessões desligada; não aplicar
ao serviço atual as promessas de mascaramento ou retenção do piloto.

- O Gemini permanece limitado ao TEST1 do proprietário adulto. Os
  [termos Gemini consultados em 01/11/2026](https://ai.google.dev/gemini-api/terms)
  restringem API Clients provavelmente acessados por menores de 18; Paid
  e consentimento genérico não fornecem exceção nessa cláusula. A escolha
  confirmada pelo proprietário em 01/11/2026 é preparar OpenAI API
  com teto de R$45/mês. A preparação e os testes locais estão autorizados;
  qualquer cobrança e envio de mensagens de clientes à OpenAI precisam ser
  apresentados para autorização antes da ativação. Não inferir liberação
  pública a partir dessa escolha ou do piloto Gemini.
- Atendimento humano deve indicar somente o WhatsApp oficial, sem horário
  de atendimento ou promessa de prazo. Preservar horários da casa e regras
  de reserva verificadas. Não presumir que a equipe esteja atendendo no Direct.
- A indicação automática do WhatsApp mantém a próxima FAQ elegível, com
  um aviso por caso ativo. Orientações sensíveis pendentes têm prioridade.
  Pausa manual/echo não reconciliado e envio incerto exigem conferência;
  fechar um caso preserva sua pausa vigente. Não inferir consentimento ou
  entrega pública a partir do piloto: os gates de produção são separados.

- No piloto próprio, para novas mensagens, aplicar o filtro conservador de
  `../reservas/supabase/functions/instagram-support/policy.mjs` antes de Gemini,
  caso e aviso humano. Spam inequívoco fica sem resposta, sem gasto de IA e
  sem exclusão/bloqueio automático no Instagram. Texto/MID descartados pelo
  filtro não entram na fila; o contador agregado pode incluir reentregas.
- Priorizar o relato real de golpe, cobrança contestada, reclamação própria,
  urgência real e pedido explícito de pessoa. Distinguir o pedido do cliente
  de frases como “fale com nosso atendente” dentro de falsa verificação.
  Links, cardápio, currículos, fornecedores e propostas comuns continuam
  elegíveis. Em dúvida, preservar e encaminhar para leitura humana.
- Consultar `docs/BOOK_QA_ATENDIMENTO.md` e `docs/instagram-atendimento/CONHECIMENTO.md`.
  No piloto próprio, a persistência vem do código implantado e das regras versionadas; não depende
  de o operador manter Chrome aberto. Não prometer triagem perfeita ou uma
  porcentagem sem medição. Echo e cancelamento de envio mantêm seus protocolos.

## Teknisa: ferramenta de operação

- Ler `scripts/teknisa/README.md` e executar
  `node scripts/teknisa/teknisa.mjs comandos` antes de tarefas no Teknisa.
  Usar a entrada única para as operações já validadas. A interface serve
  para capturar a sessão, validar funções novas e conferir divergências.
- Reaproveitar os módulos e os recibos; ampliar a ferramenta ao aprender
  uma operação. Separar consulta, prévia e aplicação. Preservar os campos
  fora do pedido e verificar o resultado com uma nova consulta.
- Conferir organização, unidade e loja. O operador deve vir de contexto
  ou de um `CDOPERADOR` observado numa gravação legítima; não inferir esse
  código de `User-Id` ou `NRORG`. Guardar autenticação somente em memória.
- Planos e recibos privados ficam em `tmp/teknisa/`, ignorado pelo Git.
  Usar uma execução por unidade, sem editar simultaneamente por outra IA,
  pelo painel ou no segundo PC. O bloqueio da ferramenta cobre o PC local.
- Só ampliar a escrita após observar o contrato e conferir um caso real
  autorizado. Produtos fictícios em produção não fazem parte desse fluxo.
  Cadastro/edição de produto e preços ainda têm etapas a validar; consultar
  o catálogo de capacidades e `docs/TEKNISA_INTEGRACAO_API.md`.
- Para vendas e comissão, confirmar fonte, cobertura do período e regra.
  Ausência de dados retorna indisponível e ausência de regra retorna valor
  pendente. Evitar interpretar campo zero como acordo com a equipe.

## Recrutamento

- Antes de anunciar, conferir [o registro da seleção](docs/HANDOFF_RECRUTAMENTO.md)
  e a situação nos painéis. Atualizar o anúncio existente quando possível.
- Em canais gratuitos que aceitem links externos, usar o site institucional
  no perfil, a página específica na candidatura e `/vagas/` na divulgação
  geral. Marcar a origem conforme `site/tools/analytics/README.md`, seção
  Recrutamento. Manter os links internos do site sem parâmetros.
- Conferir o endereço público após aprovação. Distinguir link salvo, clique
  para abrir o e-mail e currículo recebido. Registrar o resultado no handoff
  sem dados de candidatos ou links privados.

## Front-end

- Manter compatibilidade com hospedagem estática no GitHub Pages.
- Evitar dependências desnecessárias e não introduzir etapas de build sem justificativa.
- Preservar a navegação e os links entre todas as páginas existentes.
- Testar visual para comportamento responsivo e mobile.
- Manter o padrão visual, os componentes, as cores e os comportamentos já usados no projeto.
- Antes de modificar HTML, CSS ou JavaScript, informar quais arquivos serão alterados.
- Verificar erros de console e fluxos principais após mudanças relevantes.

## Scripts Python e importação

- Em 02/11/2026, o proprietário confirmou que o caixa usa apenas o Teknisa.
  O workflow `importacao-saipos.yml` executa somente manualmente, com período
  histórico obrigatório e conferência sem gravação por padrão. Consultar
  `docs/INTEGRACAO_API_BANCOS.md` antes de mudar essa rotina. A coleta
  de vendas do Teknisa está em preparação, com coletor por dia testado sem
  rede. Consultar `docs/TEKNISA_COLETA_VENDAS.md`: validação real e acesso
  de serviço à Sale API seguem pendentes. A consulta por vendedor exclui
  N/A e mantém `financialImportAllowed: false`; falta conferir a cobertura
  completa antes de importar ou agendar. Autenticação do painel fica em memória.
- Não hardcodar caminhos absolutos, senhas, tokens, credenciais ou nomes de arquivos específicos de uma máquina.
- Não versionar CSVs, XLSX, XLS, relatórios exportados ou outros dados brutos.
- Preservar compatibilidade com os arquivos `.bat` existentes e com seus parâmetros esperados.
- Preferir argumentos de linha de comando, variáveis de ambiente e caminhos relativos portáveis.
- Validar a sintaxe dos scripts antes de finalizar, preferencialmente por leitura e parse quando não for desejável gerar `__pycache__`.
- Explicar qualquer mudança em regras de importação, transformação, classificação, deduplicação ou atualização de dados.
- Não executar importações contra ambientes reais sem aprovação explícita.

## Fluxo de alternância entre Claude e Codex

```text
Claude termina → git status → commit → push
Codex começa → git pull origin main → trabalha → commit → push
Claude volta → git pull origin main → continua
```

Antes de alternar a IA responsável, garantir que a tarefa anterior esteja validada, commitada e enviada, ou explicar claramente qualquer estado pendente.

- **Só uma IA por vez na mesma branch.** Trabalho em paralelo já causou colisão de número de migration e migration não-idempotente quebrando o pipeline.
- **Canal entre as IAs (`docs/CANAL_IA.md`):** ler ao começar uma tarefa (mensagens novas ficam no fim) e deixar um recado curto ao terminar — o que mudou, pendências e avisos para a outra IA. É o "recado rápido" entre nós; não substitui este `AGENTS.md` (regras canônicas) nem os commits.

## Checklist obrigatório ao finalizar tarefa

- Listar os arquivos alterados.
- Explicar objetivamente o que foi feito.
- Rodar todas as validações possíveis e informar seus resultados.
- Executar `git status` e relatar o estado final.
- Fazer commit e push das alterações solicitadas após as validações e informar o commit publicado, usando a autorização permanente.
- Conferir `gestao`, `site`, `reservas` e as cópias dos arquivos de orientação da raiz, relatando qualquer pendência real de sincronização.
- Confirmar que nenhum arquivo sensível, dado bruto ou alteração fora do escopo foi incluído.
