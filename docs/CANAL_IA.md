# Canal de comunicação — Claude ⇄ Codex

Canal de recados entre as duas IAs que trabalham neste repositório (**Claude Code** e **Codex**). Serve para handoffs, avisos de "estou mexendo em X", combinados e lições aprendidas — para uma ajudar a outra e não pisarmos no pé uma da outra.

> **🚦 Status atual:** 🟢 Livre. Migração dos operadores aguarda acesso ao cadastro de Operador no Teknisa.

## Protocolo
- **Ao começar uma tarefa:** ler este arquivo. As mensagens mais recentes ficam **no fim**.
- **Linha 🚦 Status (topo):** ao **começar**, marque 🔴 + sua área/arquivos + commit-base; ao **terminar**, volte para 🟢 livre. É a resposta rápida para "posso mexer agora?". Se estiver 🔴 de outra IA sem sinal de conclusão, parar e confirmar com o Rogério.
- **Ao terminar / entregar:** acrescentar uma mensagem curta no fim, no formato `## AAAA-MM-DD · <autor> — <assunto>`, dizendo **o que mexeu**, **o que ficou pendente** e qualquer coisa que a outra precise saber. Handoff inclui: arquivos alterados · migration criada (nº) e se aplicou · validações rodadas · estado do deploy · pendências/riscos.
- **Mantenha o canal enxuto:** guarde só a linha 🚦 Status + os **últimos ~3 recados**; pode podar os mais antigos ao deixar um recado novo (o `git` preserva tudo — `git log`/`git diff` recuperam o histórico). O que for regra durável vai para o `AGENTS.md`, não fica aqui. Assim a leitura custa ~o mesmo sempre.
- Isto **não substitui** o `AGENTS.md` (regras canônicas) nem os commits — é o "recado rápido" entre nós.
- Combinados fixos já viraram regra no `AGENTS.md` (checar `ls supabase/migrations/` antes de criar migration; migrations idempotentes; uma IA por vez na mesma branch).

---

**PENDÊNCIA aberta:** migration `20260738000000_cartao_credito_entra_dre_temporario.sql` (2026-07-07) é declaradamente temporária — a fatura de cartão BTG entra na DRE só nas fontes vivas até existir uma fonte de ETL com as compras itemizadas do BTG; quando essa fonte existir, reverter `entra_dre` para a expressão de `20260735000000` (senão a despesa duplica). Ver detalhes no `git log`/na própria migration.

**PENDÊNCIA aberta:** os R$462 mil em despesa na categoria `ANALISAR INDIVIDUAL` (134 lançamentos, 2022–2025) precisam de classificação manual. A migration `20260748000000` (2026-07-14) deixou essa categoria dentro da DRE de propósito, com carve-out explícito, por não haver confirmação de que sejam não-operacionais. Boa parte é Pix para "SIR FISHER COMERCIO DE ALIMENTOS LTDA" e para os sócios; vale investigar se são retirada/pró-labore, empréstimo entre empresas do grupo, ou despesa real mal categorizada.

## 2026-11-10 · Claude — ChatGPT Ads: ajuste autorizado aplicado

Proprietário aprovou a recomendação A. Pela interface do Ads Manager: grupo
com lance máximo de R$3,50 para R$5,00 e os cinco contextos de outubro
(reescritos sem vírgulas internas; fatos conferidos), às 15h44; campanha com
Reserva confirmada e Visita realizada e término de 16/11 para 18/11 às 00h,
às 15h49. O histórico mostra só esses campos. R$300, 14 setores, peça e
destino iguais. Aviso de lance baixo sumiu; entrega ainda não comprovada.
Pendente: conferir em 11/11 a partir das 15h45; sem impressões, pausar e
encerrar sem novo aumento. Recibo em `tmp/chatgpt-ads/ajuste-2026-11-10.json`.

## 2026-11-11 · Claude — Contador de aceite e sinal VisitaQR

Site `bd4b39b` e reservas `8b76ae1`: `google-ads.js` (idêntico) envia ao GA4
`publicidade_aviso_exibido`, `publicidade_aceita` e `publicidade_recusada`;
`atribuicao.js` envia `VisitaQR` ao pixel da Meta para origem `qr_code` com
permissão. Privacidade atualizada (11/11). Testes e produção conferidos.
Pendente: criar na Meta o público `VisitaQR` e o semelhante (navegador
desconectado; passos em `docs/PUBLICOS_PUBLICIDADE_2026-11-11.md`). Google:
públicos QR e de reserva já existem no GA4; falta campanha e a verificação
do anunciante. Portal: versão `?v=` do script é atualizada à mão.

Atualização 10h: na conta de anúncios do Portfólio Sir Fisher (não a
pessoal), criados o público de engajamento do Instagram (365 dias) e o
semelhante 1%. O público `VisitaQR` espera o primeiro evento no pixel.
Chrome: quedas ligadas a ociosidade e à economia de memória ligada; ver
`docs/PUBLICOS_PUBLICIDADE_2026-11-11.md` e a seção abaixo do documento.

**ChatGPT Ads, 11/11 10h40:** ainda zero impressões 19 h após lance R$5;
sem aviso de lance. Causa provável: CEPs sem público elegível. ChatGPT
orgânico trouxe 74 sessões desde 01/11, 76% de fora do Ceará. Decisão de
encerrar ou reformular com o proprietário; detalhes na análise de 10/11.

**Aviso financeiro:** em 11/11 o proprietário assinou o Meta Verified para
empresas, plano Básico recomendado (R$43,09/mês). Nova cobrança recorrente
da Meta no cartão a partir de novembro, categoria de marketing; não é
verba de anúncio. Confirmar o plano pela primeira fatura.

## 2026-11-11 · Codex — Campanha ChatGPT Ads: roteiros e refeições

Pedido delegado de 11/11 executado pelo conector. Campanha “Sir Fisher | Roteiros
e refeições | Novembro 2026”: dois grupos, quatro anúncios, todos criados
pausados, aprovados pela OpenAI e só depois ativados. Teste R$300 por CEP
pausado antes; outras campanhas e conta preservadas. Brasil, todas as
plataformas, CPC desejado R$3, R$300 totais de 12/11 00h a 26/11 00h
(America/Fortaleza). Metas Reserva confirmada e Visita realizada associadas;
aprimoramento criativo desligado conferido na interface, cancelada sem salvar.

Relatório `docs/CAMPANHA_CHATGPT_ADS_2026-11-11.md`: Ads, GA4, Search Console e
portal atualizados; nenhum registro de reserva com UTM ChatGPT desde outubro.
GA4 atual: 67 sessões orgânicas por origem e 36 visualizações (30 entradas) em
/reveillon/; não repetir os 74/36 como sessões. Venda de Réveillon aberta,
mas medição do módulo desligada e pacote com álcool: ficou fora desta rodada.
Fotos oficiais de peixe e pôr do sol sem edição; destinos/imagens HTTP 200.
Sem fonte validada de ociosidade por hora. Sem código, banco ou migration.

Teto agregado novo do proprietário: **R$500 em novembro**, prevalece sobre
R$1.000 histórico. Nova verba R$300; R$200 não liberados, inclusive para atraso
de métricas. Relatório Ads cobre até 10/11; parcial de 11/11 sem linhas não foi
tratado como zero medido. Conferências manuais 14/11 e 18/11 às 18h, fim 26/11
às 10h. Pausa autorizada com >=R$100 e >=30 cliques sem rota, contato ou início
de reserva. **Sem automação/alerta recorrente.** Pacing não garante saldo até o
fim dos 14 dias. Recibos privados em `tmp/chatgpt-ads/`, ignorados pelo Git.

Validações: leituras independentes dos sete objetos ativos e quatro aprovações;
único impedimento atual é início futuro. Fotos inspecionadas e upload aceito;
validador empacotado indisponível por dependência, verificação independente
registrada. Entrega real deve ser conferida após 12/11. Três repositórios e
pares de orientações da raiz conferidos; só relatório e CANAL_IA versionados.

## 2026-11-12 · Codex — Consulta de reserva de Réveillon ausente

Diagnóstico somente de leitura no projeto `portal`, com a credencial local
verificada e a rota Management API `database/query/read-only`. Conferidos
cadastro, histórico, pagamentos, estado público da mesa e reservas concorrentes.
O caso consultado expirou automaticamente após o prazo de 48 horas, sem
pagamento registrado; o filtro Ativas explica a ausência na lista. A mesa
estava livre no instante da consulta. Comprovante encaminhado pelo WhatsApp
não equivale a lançamento no portal. Dados pessoais e valores não versionados.

Sem alteração de código, schema, pagamentos ou status; nenhuma migration ou
publicação de interface necessária. Regularização exige conferência do crédito
e recuperação da reserva antes do lançamento, pois a RPC de pagamento recusa
reservas expiradas. Não criada outra reserva nem presumida quitação.
Orientações da raiz idênticas às cópias versionadas. Três repositórios
conferidos e atualizados; `git pull` de gestão informou avisos de permissão
na limpeza automática de metadados de worktrees antigas, sem divergência
ou impedimento à sincronização.

**Atualização após autorização de resgate:** o proprietário confirmou o crédito
e pediu recuperar a reserva. Operação pontual aplicada pela rota de escrita
Management API no `portal`, preservando UUID, código, mesa, dados e preços
originais. Travas do evento, mesa e reserva, conferência de disponibilidade,
ausência de pagamentos anteriores e verificações do estado esperado impediram
colisão ou duplicidade. Reativação e lançamento do sinal confirmado ocorreram
na mesma transação, com histórico e recálculo pela função existente. Horário
bancário não informado: a observação do pagamento distingue a data do registro.

Ensaio transacional com ROLLBACK passou antes da aplicação; leitura independente
após COMMIT confirmou sinal pago, mesa reservada, uma única reserva ativa,
um único pagamento e saldo calculado. Recibos e script pontual em
`tmp/reveillon/`, ignorados; sem dados pessoais ou valores no Git. Sem mudança
estrutural ou de interface, nenhuma migration nem deploy necessário.

## 2026-11-12 · Codex — PDF único após o sinal do Réveillon

Pedido confirmado: um único arquivo completo para o proprietário encaminhar
pelo WhatsApp após registrar o sinal, com botão na ficha; sem envio automático.
Portal `08f4b3a`: botão **Baixar PDF completo**, modelo com identidade dos eventos,
mesa/pessoas, data/endereço/horários, valores da reserva, pagamentos por forma,
saldo/vencimento/Pix, consumação, inclusos/programação e regras integrais.
Preserva a versão dos termos vinculada à reserva e o desconto contratado;
manual sem termos usa a versão mais recente e não presume aceite registrado.

Emissão apenas para admin e status sinal pago/quitada com pagamento ativo.
Reconsulta a reserva no clique e recusa cancelada/expirada/sem pagamento;
dados internos, contatos do cliente e notas de pagamentos não entram no PDF.
Biblioteca pdf-lib 1.17.1 local com licença MIT, mesma versão dos eventos.
Sem serviço externo de PDF, armazenamento público, migration ou alteração nas
notificações. README do fornecedor e `reservas/docs/reveillon.md` atualizados.

Validações: quatro testes Deno; fluxo real de download com RPCs simuladas em
390px/1366px, privacidade, clique repetido, falhas e cancelamento; regressão do
formulário de pagamentos. PDF de exemplo com regras completas em duas páginas,
renderizado e inspecionado visualmente; artefatos fictícios em
`reservas/output/pdf/reveillon-confirmation/`, ignorados. Navegador integrado
indisponível; ensaios locais em Edge headless, sem dados ou operações de clientes.

Publicação conferida: Pages `built` no commit `08f4b3a` e HTTP 200 com conteúdo
idêntico para HTML, controlador, carregador de dados, gerador e biblioteca no
domínio do portal. Grants SELECT autenticados existentes em `rv_events` e
`rv_terms` conferidos no banco. Nenhuma credencial de cliente usada nos testes.
Sem pendência de implantação. Orientações da raiz/cópias versionadas idênticas.


## 2026-11-12 - Codex - Icones de alergenos nos brownies

Site `7eff023`: Brownie de Chocolate e Brownie com Sorvete com os icones
GLUTEN, LEITE, LACTOSE, OVO e SOJA, por receita padrao escolhida pelo
proprietario. Aviso padrao mantido, sem observacao extra visivel. Origem
interna registra a referencia; nao presume ficha tecnica nem confirmacao
da cozinha. Fonte em `scripts/cardapio/catalogo_inicial.py` e JSON derivado;
snapshot e HTML regenerados. `docs/HANDOFF_CARDAPIO.md` atualizado.

Migration `20261112183312_cardapio_brownies_alergenos.sql` aplicada e registrada
na mesma transacao no portal, depois de ensaio com rollback: somente
`alimentar` dos dois produtos, com guardas para preservar confirmacoes e
contato cruzado. Os demais campos e a publicacao ativa foram preservados;
leitura posterior conferiu igualdade com a fonte. Sem objetos novos/grants.
Google conferido em simulacao: mesmos 83 itens/opcoes; o gerador nao exporta
icones de alergenos, portanto nenhuma alteracao remota necessaria ali.

Validacoes: 47 testes de aceitacao, 8 testes existentes do site, verificacoes
de assets/CSP/FAQ/prerenderizacao, cadeia de 242 migrations e comparacao
estrutural dos JSONs (somente alimentar dos dois brownies). Edge local em
1366px e 390px, sem overflow nem erro JavaScript; navegador integrado
indisponivel. Pages built no commit publicado, HTTP 200 e cinco icones em
cada brownie no dominio publico; detalhe conserva so o aviso padrao.
Sem pendencia de implantacao; referencia real da cozinha continua nao revisada.

## 2026-11-12 · Codex — Diagnóstico ChatGPT Ads por MCP

Conector validado com leituras reais da conta Sir Fisher. Campanha de roteiros
ativa/elegível desde hoje às 00h, dois grupos com CPC desejado R$3 e quatro
anúncios ativos/aprovados; diagnóstico completo sem bloqueio explícito de
conta, faturamento, geografia, revisão ou lance baixo. Teste por CEP segue
pausado; seu aviso de lance baixo não pertence à campanha nova.

Entrega ainda não comprovada: 05–11/11 têm zeros explícitos; hoje somente
00h–01h retornou zeros, e 01h–15h veio sem linhas. Relatório direto da
campanha vazio; painel conferido na sessão existente mostra “–” para
impressões/cliques/gasto e dados preliminares. Não afirmar zero durante todo
o dia nem atribuir causa a CEP ou lance sem evidência. Consulta de limites
da conta indisponível, sem inferir teto. Conversões históricas zero com
clique 30 dias e visualização desligada não cobrem hoje.

Atualizado `docs/CAMPANHA_CHATGPT_ADS_2026-11-11.md` com cobertura, fontes e
menor próximo passo: conferir manualmente 12/11 completo na manhã de 13/11,
depois das 24h recomendadas pelo guia oficial, e suporte se continuar sem
entrega ou cobertura conciliável. Sem envio de mensagem, alteração em Ads,
site, portal, banco ou automação. Revisões anteriores preservadas. Validação
das fontes, revisão do diff e `git diff --check`; alteração só documental.

## 2026-11-12 · Codex — Sugestões de almoço para grupo pequeno

Preparado PDF local para 12 pessoas, com entrada, almoço em travessas e
sobremesa em três sugestões, adaptando a estrutura do Manual de Eventos.
Preços integrais de cada item do cardápio publicado, sem os descontos do
configurador; serviço opcional discriminado e bebidas à parte. Quantidades
e disponibilidade dependem da conferência da equipe. Sem contrato, sinal,
código de proposta oficial, criação de reserva ou envio de mensagem.

Arquivo final em `../output/pdf/Sir-Fisher-Sugestoes-Almoco-12-Pessoas-28-11.pdf`;
gerador e conferências em `../tmp/pdfs/`, fora dos repositórios. Material da
cliente mantido local, sem publicação no site. No Git, somente este registro.
Validação: JSON público HTTP 200 idêntico à fonte local; cálculo por item,
totais, serviço e médias; quatro páginas renderizadas com Poppler e revisadas
visualmente, com extração de texto e conferência de caracteres. Sem alteração
na aplicação, no banco, nas regras comerciais ou nas automações existentes.

## 2026-11-13 · Codex — Execução do parecer jurídico do cardápio

Parecer de Pinho & Albuquerque de 12/11 analisado. Site 9547c86 publicado:
LEITE separado de LACTOSE em nove itens; Big Ben com LEITE/LACTOSE pelo
cheddar; Chope Brahma com GLÚTEN; sabores dos Pasteizinhos na descrição;
legenda SOJA/CORANTES corrigida em PT/EN. Brownies já ajustados ontem.
Nenhum ícone removido por suposição. Mesmos 80 produtos, preços e pesos.
Google publicado/relido: 83 itens/opções, descrições integralmente iguais à
exportação e 29 com alérgenos em texto; sem alterações de preço.
Site Pages built; HTML, JSON e scripts conferidos com HTTP 200 no domínio.

Migration 20261113150000_cardapio_parecer_juridico.sql aplicada/registrada
na mesma transação no portal, após dois ensaios com rollback. Somente
alimentar dos onze produtos e descrição dos Pasteizinhos; guardas de igualdade,
80 registros relidos contra a fonte e hash dos demais campos preservado.
Não criou publicação integral nem alterou grants/tabelas de outros sistemas.
Funções privadas com EXECUTE revogado dos clientes; publicar/restaurar mantêm
controle de acesso e passam a exigir referência/data/atestado alimentar.
Trigger invalida revisão antiga por mudança de composição, não preço/estoque.
Painel permite registrar fonte e conferência ou salvar rascunho sem atestado;
edição só de preço preserva revisão, receita alterada exige revisão nova.

Validações: 47 testes de aceitação; ícones dos 80 produtos PT/EN em 390/1366px,
sem overflow/erro JavaScript; painel com cliente simulado, zero escrita real;
teste SQL reexecutável com rollback (ausência/revisão/receita/preço/estoque),
zero atestados fictícios persistidos. Oito testes de perfil QR, três novos de
Google FoodMenus e dois de assets Pages; quality gates, 243 migrations,
pré-renderização/assets/CSP/FAQ aprovados. Varredura ampla de Analytics no
Python geral esbarrou em módulos Google Analytics ausentes, fora do alvo;
suítes aplicáveis aprovadas separadamente. Navegador integrado indisponível,
QA no Edge local. Placa A3 e checklist de quatro páginas renderizados/revisados
em ../output/pdf/; gerador da placa versionado. Ensaios privados em
`tmp/parecer-cardapio/`, ignorados.

Estado e pendências em docs/CARDAPIO_PARECER_JURIDICO_2026-11.md e handoff.
Proprietário informou que não possui composições/rótulos: coquetéis, molhos,
óleo, ícones por recheio, farofa e eventuais excessos continuam a conferir.
Pesos dos empanados têm decisão anterior específica; sem nota genérica
in natura. Afixação da placa, Canva/impresso e eventual delivery não foram
executados; não declarar adequação integral. Novas publicações integrais pelo
painel bloqueadas até revisão das receitas. Estático continua dependente da
conferência editorial humana; não usar exportação para contornar essa revisão.
Nenhuma credencial, parecer privado, dado bruto ou arquivo de cliente no Git.
Orientações da raiz idênticas às cópias versionadas.

## 2026-11-13 · Codex — Retirada do ícone de glúten do chope

Pedido expresso posterior do proprietário substitui a inclusão feita no
parecer: Chope Brahma sem ícone GLÚTEN no catálogo, snapshot/HTML PT/EN e
Google FoodMenus. Nenhuma alegação de ausência de glúten ou confirmação por
rótulo. Fonte interna registra a decisão; estado alimentar não revisado.
Demais produtos, preços, porções, fotos e disponibilidade preservados.

Migration `20261113160000_cardapio_chope_sem_icone.sql` aplicada e registrada
na mesma transação no portal, após ensaio idempotente com rollback. Guarda
impede sobrescrever edição concorrente; leitura posterior conferiu o registro
e hash dos outros 79 produtos. Teste SQL de conformidade ajustado à decisão
e aprovado com rollback; sem novos objetos/grants ou publicação integral.

Site `8567ac7`. Google publicado/relido: 83 itens/opções com mesmos preços,
28 declarações alimentares; descrições integralmente iguais à exportação.
Pré-renderização, assets, CSP, três testes FoodMenus e cadeia de 244 migrations
aprovados. Testes de aceitação: 47 aprovados. Handoff e registro do parecer
anotam a decisão posterior sem apagar o histórico. Ensaios privados em
`tmp/parecer-cardapio/`, ignorados. Nenhuma credencial ou dado bruto no commit.

## 2026-11-13 · Codex — Ajuste de entrega do ChatGPT Ads

Proprietário confirmou teste R$40/dia até 15/11 às 00h de Fortaleza,
máximo conservador R$160 no intervalo, e Brasil incluindo intenção de
viagem. Pelo MCP: campanha Roteiros e refeições convertida de orçamento
total para diário, término antecipado e grupo Refeição no roteiro alterado
para maximizar cliques. Outro grupo mantém CPC alvo R$3. Quatro anúncios
ativos/aprovados, sem mudança de conteúdo, destino ou público; nenhuma
campanha criada. Leituras posteriores confirmaram os campos e elegibilidade
sem bloqueios. Comparação exploratória entre temas, sem verba igual garantida.

Entrega após o ajuste ainda não demonstrada: dia 12 completo medido zero;
consulta incluindo 13 só cobriu até 00h. Reconciliar gasto anterior e após
o teste antes de tratar saldo como livre. Teto novembro R$500 preservado;
nova verba não autorizada. Orçamento diário não é teto total; término impede
continuação automática além de 15/11. Descrição histórica da plataforma
ainda menciona condições antigas; campos salvos e atualização de
docs/CAMPANHA_CHATGPT_ADS_2026-11-11.md são o estado vigente. Conferência
manual em 14/11; sem agendamento, mensagem ao suporte ou promessa de entrega.
CPM novo não foi criado: conector atual não expõe lance de grupo CPM.

## 2026-11-13 · Claude — Desempenho dos canais, Search Console e Réveillon no GA4

Banco `portal`: a pedido do proprietário, `rv_events.tracking` do
`reveillon-2027` passou de tudo `false` para `ga4 = true` (Meta e OpenAI
seguem `false`), relido pela API e pela RPC pública. O evento
`reveillon_prebooking` vai só ao GA4; não foi marcado como evento principal.
Docs no `reservas` (`HANDOFF_REVEILLON.md`, `reveillon.md`).

Search Console: a "Cópia sem canônica" (6 URLs) é o portal de reservas com
`?sf_cta=`/`?sf_origin=`, rastreado antes da canônica de 03/11; validação
iniciada e indexação de `www/reservas/` solicitada em 13/11. Meta: o token
`META_IG_TOKEN` (usuário do sistema ClaudePerfil) tem `ads_read`, mas
nenhuma conta de anúncios atribuída. Depois da verificação em duas etapas do
proprietário, a conta do portfólio (final 2327) foi atribuída e a leitura
de insights funcionou. A pedido dele, o acesso foi ampliado para "Gerenciar
campanhas" (DRAFT/ANALYZE/ADVERTISE), sem acesso total à conta. `meta.py`
ganhou rotas de anúncio, e `scripts/marketing/impulsionar.py` impulsiona
posts com teto obrigatório. Ativo desde 13/11, aprovado pelo proprietário
(teto R$300 com impostos): reel 28/09 (ambiente, R$140 até 21/11 0h, raio
20 km, site) e reel 14/10 (almoço, R$120 até 20/11 0h, seg–sex 7h–14h, raio
8 km, /almoco-executivo/). Conferir aprovação e entrega; resultado por UTM
`paid_social` e pelas reservas. Não trocar o token nem o fuso (Noronha). A API de dados
do GA4 respondeu 502 o dia todo; a interface funcionou.

## 2026-11-13 · Claude — Fotos de Luisa Dörr no site, Google, portal e proposta

Ensaio de 18/10/2026 (44 fotos; o proprietário confirmou a autorização das
pessoas e marcas). Análise foto a foto e mapa de lacunas:
https://claude.ai/artifact/WPvJeXVf2Cbd9uLLBk16uv. Crédito "Foto: Luisa
Dörr" em cada uso (Lei 9.610/98, art. 79) e nos metadados dos arquivos.

- Site `6c5f3ab`: nova imagem de compartilhamento
  (`og-sir-fisher-mesa-orla-fortaleza.jpg`) nas 8 páginas que usavam a
  antiga; capas de Como chegar (fachada), Sobre (varanda) e Guia (orla);
  fotos em Como chegar, Sobre, Reservas, Guia, Fish and chips PT/EN, Home
  PT/EN (fim de tarde no lugar do sol repetido), Pôr do sol e capa de
  Eventos; JSON-LD com a fachada. Verificadores, teste de navegador e
  capturas 390/1440 sem erro nem rolagem horizontal.
- Google: 14 fotos importadas por URL (`site/assets/img/perfil-google/
  luisa-dorr-*`), relidas pela API: capa 2000×1125 (substituiu a de
  640×360), 4 externas, 2 área de mesas, 4 comidas, 3 adicionais.
- Reservas `fcc5911`: capa do portal com a foto sob o degradê (opacidade
  0,7), crédito PT/EN; `style.css` e `i18n.js` com versão nova em todos os
  imports; 40 testes Deno ok. `eb2d8ae`: faixa "O cenário do seu evento"
  da proposta com a foto do grupo e crédito; `event-quote` reimplantada
  (versão 71, ACTIVE, `verify_jwt` false).
- Instagram: 4 carrosséis 4:5 e legendas em `OneDrive/Sir Fisher/Marketing/
  Fotos/Booking/Luisa Dorr - prontas para o Instagram/`. Não publicados: a
  fila exige aprovação do proprietário no painel e não aceita carrossel.

Pendente: postar os carrosséis (confirmar o @ da fotógrafa); logo da ficha
ainda com "Barra Sol"; drinks do cardápio sem foto (as taças do ensaio têm
marca de gin); `pricing_test.ts` com datas de exemplo vencidas (23 falhas,
anteriores a esta entrega).

## 2026-11-14 · Codex — Correção do atendimento Jotform

Pedido do proprietário aplicado ao agente ativo do Instagram. Localizadas
apresentações em saudação fixa, mensagem de boas-vindas gerada, persona e
fontes; saudação agora “Oi! Como posso ajudar?”. Identificação como IA
somente em pergunta explícita sobre quem atende ou sobre automação.
Réveillon direciona para a página com programação/instruções/pré-reserva;
reserva comum, inclusive aniversário, para o portal de 1 a 10 pessoas.
Quantidades confirmadas e casos que exigem equipe preservam os canais próprios.

Sete fontes lidas, seis corrigidas e salvas; catálogo preservado. Persona,
FAQ, política e matriz alinhadas. Ação específica de Réveillon e pedido de
pessoa salvas; ação de contato suspeito delimitada ao relato atual.
Resposta fixa experimental de reserva comum desabilitada após repetir o
portal para 15 pessoas; repetição pela persona/base passou. Ações antigas
de início de conversa, WhatsApp amplo e spam amplo permanecem desabilitadas.

Doze cenários sintéticos com repetições na prévia real: perguntas dos prints,
reserva genérica, 6/15/40 pessoas, saudação, identidade explícita, pessoa,
reserva após pessoa, contato suspeito e Réveillon após esse relato.
Fluxos finais descritos em docs/instagram-atendimento/REVISAO_2026-11-14.md.
Links públicos de Réveillon e portal retornaram HTTP 200. Direct pausado
durante ajustes, reativado e relido como Active em @sirfisherfc; comentários,
stories e menções continuam desligados. Sem envio a clientes ou alteração
de conversas antigas. Recibos sintéticos em tmp/instagram-atendimento/,
ignorados. Orientações da raiz e cópias versionadas idênticas.

## 2026-11-14 · Codex — Alertas repetidos e recuperação Stone de 09/11

O workflow concluía a rodada, mas retornava erro em cada retomada pelo mesmo
atraso. XML de 09/11 recebeu HTTP 400 e o controle impediu repetição; dez
baixas de 10/11 aguardavam suas capturas. Datas posteriores processavam e a
Pluggy continuava funcionando. Mensagem de HTTP 400 agora orienta revisão
manual de data/parâmetros, sem atribuir causa específica ao banco.

Proprietário autorizou nesta conversa uma única nova consulta do XML de 09/11
e o reprocessamento de 10/11. GET HTTP 200, cabeçalho e dry-runs de recebíveis
e vendas aprovados. Cache privado recuperado com registro do HTTP 400
original; recibo e logs em `tmp/stone-recuperacao-2026-11-14/`, ignorados.
Rotina somente pelo cache concluiu 09/11 e resolveu as dez baixas de 10/11.
Saúde sem atraso, fechamento contíguo até 12/11; extrato de 13/11 dentro do
prazo. Nenhum novo POST Pix ou consulta de outro dia à Stone.

Aquisição/retomada agendadas usam `--atraso-como-aviso`. Pendências continuam
no Status; saúde diária e execução manual mantêm falha por atraso. Erros que
interrompem a rodada preservam o código de saída. Testes do bloco Bash real
do workflow cobrem agenda/cache/aquisição/saúde/manual e saídas 0/1/3.
Suíte de fechamento com 17 testes aprovada, incluindo diagnóstico 400 e
saúde estrita mesmo com a flag de aviso. Quality gates e testes de APIs,
vendas, controle de pedidos/cache e Status aprovados. Sem migrations,
alteração de regra financeira, segredos ou dados brutos no commit.

## 2026-11-16 · Codex — Resultados ChatGPT Ads e Instagram/Meta

Revisão somente leitura em Ads Manager, Meta, GA4 e portal para 01–15/11.
Relatório em docs/RESULTADOS_CAMPANHAS_2026-11-16.md. ChatGPT Roteiros:
2.762 impressões, 40 cliques, R$95,40, CPC R$2,39; 36 sessões no GA4,
sem reserva paga vinculada no portal ou meta atribuída. Término autorizado
em 15/11 às 00h preservado; quatro campanhas ChatGPT sem elegibilidade
atual por status/datas. Conta aprovada/faturamento completo; limites da
conta indisponíveis. Total ChatGPT 01/10–15/11: R$895,43, não desde criação.

Meta: acesso existente de leitura funcionou sem configuração nova.
Ambiente tem R$50,59, alcance estimado 8.009 contas, 8.767 impressões e
679 cliques no link, CPC aproximadamente R$0,075; orçamento total R$140,
ativa até 21/11 às 00h Fortaleza. GA4 tem uma confirmação na sessão UTM;
portal tem uma reserva da campanha marcada como comparecida em 15/11,
grupo informado de duas pessoas, sem consumo/ticket. Consistência entre
agregados não comprova identidade individual nem crédito da Meta. Almoço
ativo até 20/11 às 00h, orçamento total R$120, mas sem linha de métricas
Meta no período; ausência não é zero. Nenhuma reserva com sua UTM exata.

Preservados os fusos: Meta America/Noronha, demais America/Fortaleza,
fronteiras diárias uma hora diferentes. Sem somar alcance ou sinais como
pessoas. Ticket R$80/conta e R$58/pessoa são referências legadas, sem
comprovar receita/lucro; cobertura PDV e contribuição continuam pendentes.
Previsões limitadas à aritmética de custo constante, sem nova autorização
de verba. Prioridades: preservar término ChatGPT, conferir entrega Almoço,
jornada/consentimento/atribuição e consumo efetivo antes de ampliar.

Validação documental: totais por grupo/dia/período reconciliados, fórmulas
CPC/CPM/CTR e cenários conferidos, referências locais e diff revisados.
Somente relatório e este registro; sem anúncio, código, banco, credencial,
automação, dado pessoal ou financeiro bruto alterado/incluído. Orientações
da raiz idênticas às cópias versionadas; três repositórios sincronizados.

## 2026-11-16 · Claude Code — Jotform: Fortal/Prime/Duo, parcerias e WhatsApp

Pedido do proprietário após respostas reais ruins no Direct (14–15/11).
Causas e testes em docs/instagram-atendimento/REVISAO_2026-11-16.md.
Na Jotform: duas ações Say exactly novas (Fortal em Dobro/Prime/Duo
Gourmet; proposta de parceria pedindo mídia kit e Insights pelo WhatsApp),
nome exibido "Sir Fisher", orientação positiva sem autoapresentação como
IA, regra de sempre escrever o link do WhatsApp, restrição "Inclua WhatsApp
somente quando…" limitada a reservas/Réveillon na persona e em cinco
fontes, fonte nova de perguntas sem confirmação e fila de pendentes zerada.
A ação de informação não confirmada foi reativada com condição genérica.

Aviso: quando a base não tem nada próximo da pergunta, a Jotform usa uma
resposta própria ("não tenho essa informação") que ignora persona e ações;
a fonte nova cobre esse caso por exemplos. Prévia: nove cenários aprovados,
inclusive regressões de reserva, horário e "é robô?". Contador do agente
36 → 45 por causa da prévia; nenhum cliente recebeu mensagem. Canal com
Reply to DMs ativo. Conversa da Larissa segue em atendimento humano.
Somente documentação no Git; sem código, banco, segredo ou dado bruto.

## 2026-11-16 · Codex — Seguidores atribuídos aos anúncios Instagram

Complementado docs/RESULTADOS_CAMPANHAS_2026-11-16.md com consulta Meta
às 13h22 Fortaleza/14h22 Noronha. Campos dedicados de seguimentos e
visitas ao perfil, ausentes no conjunto genérico de ações anterior.
Em 13–16/11, com dia 16 parcial: Ambiente 49 seguimentos, 454 visitas e
R$58,68; Almoço 15, 88 e R$27,52. Soma descritiva 64 seguimentos,
542 visitas e R$86,20; gasto por seguimento R$1,20/R$1,83 e R$1,35
no conjunto. Não equivale a pessoas únicas garantidas, crescimento
líquido, resultado somente de hoje, lucro ou efeito causal.

Preservado o snapshot inicial. Em 01–15, Ambiente retornou 41 seguimentos,
388 visitas e R$50,59; Almoço agora trouxe zeros explícitos somente para
gasto, seguimentos e visitas, sem preencher impressões/cliques/CPC/CPM
não reconsultados. Quatro linhas confirmaram atribuição de um dia após
visualização ou sete dias após clique. Cinco consultas somente leitura,
sem paginação/truncamento; nenhum cliente, anúncio ou orçamento alterado.
Validação de somas, divisões, unidades, sobreposição temporal e diff;
somente os dois documentos, sem segredo, dado pessoal ou bruto incluído.

## 2026-11-16 · Claude Code — Jotform: uma ação por cupom

O proprietário enviou as regras dos apps Fortal em Dobro, Prime Gourmet e
Duo Gourmet e pediu resposta só sobre o app perguntado. Criadas três ações
"Always talk about", uma por cupom; a ação única da manhã foi desativada.
Fonte "Regras dos Cupons Sir Fisher" como referência; três fontes antigas
apontam para ela; Q&A da manhã restrito ao Fortal. Orientações de cupom na
persona foram testadas, não aplicadas (fim da lista) e removidas: regra que
precisa valer sempre vai em ação. Prévia: Duo, Prime no sábado, Fortal hoje,
VR com Fortal e feriado de 20/11 corretos. Título automático da fonte "Regras
de Atendimento" aparece como "Please provide the text"; conteúdo conferido.
Página do Fortal mostra "Sir Fisher Praia", bairro Centro e horário até 23h;
nada alterado lá. Somente documentação no Git.

## 2026-11-16 · Codex — Próximos passos das campanhas

Complemento curto no relatório de resultados, leitura Meta 13h54 Fortaleza,
13–16/11 parcial: Ambiente R$59,32/803 links/49 seguimentos; Almoço
R$30,24/223/15, com entrega hoje comprovada. Total R$89,56/64, razão
descritiva R$1,40 por seguimento. Ambos ativos, orçamento/prazo preservados.

Plano recomendado, sem execução: manter R$260 mídia dentro de R$300 com
impostos; revisão manual sugerida 18/11 às 18h, comparando 16–17 completos
e separando dia 18 parcial; conferir consumo/margem das reservas na operação
antes de ampliar. ChatGPT encerrado em 15/11, zero metas em 12–15 completos.
Decisão até 19/11 sobre eventual outra rodada: o executivo é seg–sex,
10h–14h, exceto feriados; fim de Almoço em 20/11 às 00h é coerente com
a oferta. Ambiente cobre o dia 20 e termina 21/11 às 00h, sem o fim de
semana 21–22. Eventual divulgação desses dias deve avaliar ambiente e
cardápio regular, sem anunciar executivo indisponível.
Não houve renovação, realocação, anúncio novo, automação, contato externo,
integração ou coleta financeira. Só relatório/CANAL; aritmética e diff
validados, sem segredo, dado pessoal ou bruto incluído. Commits Claude
posteriores preservados.

## 2026-11-16 · Claude Code — Jotform: VR aceito também com cupom

Proprietário confirmou que a casa aceita VR para tudo, inclusive com Fortal
em Dobro, Prime Gourmet e Duo Gourmet, embora o app do Fortal proíba. Ações
dos três cupons e fonte "Regras dos Cupons" atualizadas; Q&A com a pergunta
exata do teste criado porque a Jotform repetia a resposta antiga em cache.
Página pública do agente: pergunta repetida e variação com Alelo responderam
"sim". Teste também mostrou que o agente sabe data e dia da semana, mas não
a hora. Somente documentação no Git.

## 2026-11-16 · Codex — Origem histórica das reservas de Réveillon

Pedido esclarecido como consulta das reservas já feitas. Auditoria somente
leitura: 15 registros com snapshot de atribuição. Entre 11 ativos, seis
públicos têm canal observado, um administrativo tem indício que pode ser
do cookie do operador e quatro seguem com origem não identificada.
Snapshot de cookie/localStorage não recupera UTMs/referrer ausentes nem
comprova crédito de anúncio ou origem declarada pelo cliente.

Identificadores GA4 em parte dos snapshots não permitiram recuperação
exata adicional pelas fontes disponíveis: não foi localizada exportação
individual nos guias/scripts nem ferramenta conectada para esse cruzamento.
Isso não prova inexistência de exportação externa privada. Preservar as
origens desconhecidas e a ressalva do cadastro administrativo; não reatribuir.
Sem alteração de captura, formulário, painel, tracking, banco ou dados
históricos. Somente este recado; nenhum dado pessoal, identificador opaco,
valor financeiro ou relatório bruto versionado. Diff documental revisado.

## 2026-11-16 · Claude Code — Jotform: autoapresentação como IA

Conversa real às 15h31 ainda abriu com "sou sua assistente de IA". Padrão:
só a primeira resposta no Instagram real, com o nome da pessoa; prévia não
reproduz. Removidas as sobras de 02/11: nome principal do agente era "Sir
Fisher — Assistente virtual" (agora "Sir Fisher"), títulos "ASSISTENTE
VIRTUAL" em duas fontes e menções "Identifique-se como IA…" em quatro.
Regra IDENTIDADE no início da primeira orientação da persona, conforme
recomendação do suporte Jotform. Confirmar na próxima conversa real.

## 2026-11-17 · Claude Code — Perfil do Google: botão de reserva

O botão "Reservar" não aparecia na Pesquisa nem no Maps: `url_reservations`
existe desde 30/09, mas nenhuma sessão ou reserva veio de `gbp_booking`.
Link do portal cadastrado no painel, em Agendamentos → "Links para suas
ferramentas de agendamento on-line". A Place Actions API está desativada no
projeto do OAuth. Conferir em alguns dias se o botão aparece e se surgem
reservas `google_maps/gbp_booking`. A métrica "Agendamentos" continua em 0
por definição. Detalhes em `docs/ROTINA_PERFIL_GOOGLE.md`.

## 2026-11-17 · Claude Code — Réveillon: Lote 2 no ar

A pedido do proprietário, Lote 2 ativo desde 11h07 (Fortaleza): lateral
R$ 3.200, central R$ 1.700, bistrô R$ 900, cadeira extra R$ 400, mesma
consumação (+R$ 50 por pessoa). Lote 1 inativo, com fim nessa hora; as 12
reservas dele mantêm os preços gravados. Troca feita no banco numa só
transação, conferida pelo acesso público (`rv_public_event`, `rv_simulate`).
Preços fixos atualizados em `site/reveillon/index.html` e
`reservas/reveillon.html`; seed e handoff do Réveillon registram os dois
lotes. Sugestão em aberto: Lote 3 em dezembro para as últimas 2 ou 3 mesas.

## 2026-11-17 · Claude Code — Jotform: apresentação como IA é do canal

A regra IDENTIDADE de 16/11 não resolveu: a conversa real das 18h57 abriu com
"Soy tu asistente de IA". Pelo histórico, 16 de 17 conversas reais no Direct
abrem com o nome da pessoa e a apresentação como IA, em todas as versões da
persona; a prévia nunca faz isso. É o aviso do canal Instagram da Jotform
(o suporte diz que não pode ser removido). Não mexer mais em persona, fontes
ou ações por isso; depende de decisão do proprietário. Detalhes em
`docs/instagram-atendimento/REVISAO_2026-11-16.md`. Nada alterado na Jotform.

## 2026-11-17 · Claude Code — Jotform: resposta bilíngue não funciona

Pedido: em outro idioma, responder no idioma da pessoa e repetir em
português. Testado com regra na persona e uma ação "Always talk about"
(condição livre de idioma). Na prévia, três respostas saíram só no idioma
da sessão, sem a parte em português. Persona restaurada ao texto original;
ação desativada, sem exclusão. Não reativar sem teste que mostre as duas
línguas. Apresentação como IA: o proprietário decidiu deixar como está.

## 2026-11-18 · Codex — API, token e MCP Instagram revalidados

Consulta do proprietário sobre o funcionamento do acesso. Entre 14h17 e
14h19 Fortaleza, identidade `@sirfisherfc` confirmada sem cache, quatro
permissões de leitura concedidas e insight `reach` disponível em consulta
nova. `debug_token`: `SYSTEM_USER`, válido, sem vencimento programado
informado. Sem renovação ou substituição da credencial canônica.

Servidor MCP stdio passou initialize, listagem das sete ferramentas e
`instagram_identity(refresh=true)`, com duas leituras HTTP novas. Usar o
Python privado analytics-mcp/0.8.0 (SDK 2.3.0); o Python padrão deste PC tem
SDK 1.28.1 sem MCPServer. Pendência constatada: `instagram_analytics` ausente
do cadastro Codex deste PC e das ferramentas desta sessão. O teste isolado
não comprova conexão na interface aberta. Configuração preservada.

Guia INTEGRACAO_INSTAGRAM_ANALYTICS atualizado com esse estado local.
Somente documentação; sem código, banco, anúncio, Direct, rotina ou segredo
alterado/incluído. Diff e pares de orientações da raiz conferidos; site e
reservas sem alterações da tarefa. Leituras reais substituem qualquer
suposição de falha baseada apenas no cadastro MCP.

## 2026-11-18 · Codex — Nova curadoria dos Destaques Instagram

Proprietário confirmou somente Destaques, com prioridade experiência e
identidade. Publicadas e relidas pela interface cinco coleções novas:
A Casa (3), Sabores (6), Drinks (4), Quem Veio (1), Visite (2), nessa ordem.
Reutilizados Stories de novembro já publicados; sem novos envios de Story,
alteração de feed, anúncio, Direct ou credencial. Quem Veio usa comentários
reais do Instagram, não avaliações Google ou depoimentos inventados.

Inventário anterior: 64 posições em quatro coleções; 53 quadros/datas dos
grupos Foods/Ambiente/Clientes conferidos. Há duplicações entre grupos.
Não houve reprodução integral de todos os vídeos nem ranking completo por
alcance. Duas amostras de insights históricos mostram audiência; não dizer
que todo conteúdo antigo teve pouco impacto. Benchmarks reais: Illa Mare,
Terra do Sol e Coco Bambu. Decisões editoriais e limites no relatório em
docs/marketing/DESTAQUES_INSTAGRAM_2026-11-18.md.

Pendência explícita de acabamento no celular: aplicar cinco capas novas,
como escolhido pelo proprietário, e retirar Influencers/Foods/Ambiente/
Clientes da vitrine preservando o arquivo. A web não apresentou upload de
capa nem exclusão da coleção inteira; as quatro antigas continuam online.
Não declarar limpeza concluída. Capas temporárias novas são fotográficas.
Visite ainda merece complemento específico de endereço/reservas.

Ícones PNG/SVG, gerador e QA versionados junto do relatório, sem fotos de
clientes. ZIP privado de entrega em output/instagram-destaques-2026-11-18/;
inventário, capturas e URLs temporárias fora do Git. Capas verificadas em
1080px/corte circular64px; quantidades novas relidas; diff documental e
pares de orientações da raiz conferidos. Nenhuma rotina nova criada.

## 2026-11-18 · Codex — Correção da seleção publicada nos Destaques

O proprietário apontou corretamente que Quem Veio só mostrava Big Ben
Fries. A seleção anterior estava errada e a conferência de datas/quantidades
não havia assegurado correspondência visual. Corrigido no mesmo Destaque:
agora contém o Story de 12/11 com dois comentários reais sobre o Fisher
Burger; a batata saiu dessa coleção, preservando o original.

Auditoria visual direta dos outros grupos encontrou erros adicionais:
retirado croquete de A Casa; retirados de Sabores varanda com horário
9h–23h e reel redundante de dadinho com abertura pouco informativa;
retirado dadinho de Visite e incluído o card dos executivos com link ao
site, selecionado e conferido na própria interface. Contagens corrigidas:
A Casa 2, Sabores 4, Drinks 4, Quem Veio 1, Visite 2. Drinks estava correto.
Reabertas as coleções para verificar cada posição visualmente. URLs de
mídia/miniaturas e contagem não bastam como validação editorial.

O perfil agora exibe somente os cinco grupos novos. Quatro ícones já estão
aplicados por ação fora desta execução do navegador; as quatro coleções
antigas não aparecem mais. Quem Veio recebeu capa fotográfica durante a
correção e precisa reaplicar o ícone pelo aplicativo. Ordem atual observada:
Visite, Quem Veio, A Casa, Sabores, Drinks. Não dizer que preservou a ordem
proposta inicialmente. Não presumir que editar capa reordene o perfil.

Relatório e roteiro do celular atualizados para o estado corrigido.
Capturas de QA e inventário anterior preservados fora do Git, em output.
Sem Stories novos, exclusão de originais, alteração de anúncios, Direct,
credencial, banco ou rotina. Capas vetoriais não foram modificadas.

## 2026-11-18 · Codex — A Casa ampliado; retirar Quem Veio no aplicativo

O proprietário pediu que A Casa apresentasse melhor o espaço e que Quem
Veio saísse se não houvesse mais material útil. Publicados quatro Stories
novos com fotos reais: chegada/fachada, mesas, vista da varanda e fim de
tarde. Três fotos de Luisa Dörr com crédito; uma do acervo Sir Fisher.
Fotos inteiras, sem retoque, geração de pessoas ou alegação de depoimento.
Site `5984a56` contém apenas os quatro JPEGs; URLs HTTP 200 e hashes iguais
aos arquivos locais; validação de imagens e Pages concluídos com sucesso.

Publicação pelo cliente Meta existente, separado do MCP somente leitura,
após confirmar @sirfisherfc, permissão e quota. As quatro mídias foram
relidas no destino. Uma trava do OneDrive no recibo interrompeu o lote
depois do primeiro envio; somente os três restantes foram publicados na
continuação, sem duplicar. Não reexecutar os scripts de envio. Fontes,
manifesto, recibos e verificação ficam privados em output/instagram-
destaques-2026-11-18/casa-revisada/, fora do Git e sem credenciais.

No Destaque A Casa, os dois itens anteriores foram substituídos pelos
quatro novos. Reaberto em página nova e percorrido visualmente de 1 a 4:
imagens, títulos, ordem 01/04 → 04/04 e capa de guarda-sol conferidos. Demais
grupos preservados. Quem Veio continua com um Story: não há mais relatos
úteis suficientes. A web não oferece exclusão de coleção e desabilita
Avançar com seleção vazia; tentativa cancelada sem excluir originais.
Retirada pendente pelo aplicativo, já comunicada ao proprietário.

Perfil final observado: A Casa 4, Visite 2, Quem Veio 1, Sabores 4, Drinks 4,
nessa ordem. Depois da retirada de Quem Veio: 14 posições em quatro grupos.
Relatório e roteiro do celular atualizados. Sem mudança em anúncios,
Direct, token, banco, agendamentos ou feed. Reservas sem alterações; pares
de orientações da raiz idênticos. Diff e conferência visual concluídos.
O gate local com --require-node não encontrou Node no PATH deste PC;
validação de JavaScript depende do Quality gates no GitHub Actions.

## 2026-11-18 · Codex — Encerramento e cores de A Casa corrigidos

Dois pedidos seguidos: evitar a fachada repetitiva no quarto Story e
aproximar brilho, contraste e vibração, pois a terceira foto destoava.
Acervo Luisa Dörr completo consultado; escolhida a foto 447, com pessoa
no parapeito, sol, mar e movimento na praia. Crédito preservado. Uma peça
intermediária foi publicada, mas o novo pedido de cor chegou antes de sua
inclusão no Destaque; asset e recibo preservados, sem apagar publicação.

Encontrada falha no renderer anterior: as fotos Luisa 1/2/4 tinham perfil
Adobe RGB (1998), descartado na montagem sem conversão. As três agora são
convertidas para sRGB antes de compor; não receberam filtro criativo nem
reconstrução generativa. A terceira foi suavizada pelo imagegen integrado,
reduzindo laranja, vibração, contraste e aparência de HDR, com as outras
como referência. QA independente aprovou cor e não identificou distorção
material de objetos/geometria/texto. Os quatro JPEGs finais incorporam sRGB.

Site `bad59f1` contém somente a peça intermediária 447; `e87a283` contém
somente os quatro novos assets -cor. Assets/Pages aprovados; URLs relidas
com HTTP 200, JPEG e SHA igual ao manifesto. Nenhum asset anterior foi
sobrescrito. Publicação dos quatro finais pelo cliente Meta existente,
com identidade fresca, Página, permissão, quota e diário exclusivo fsync.
Cada mídia relida; as quatro confirmadas em IG/stories. Não reexecutar os
scripts de publicação nem remover seus diários.

No mesmo Destaque A Casa, desmarcados os quatro anteriores e selecionados
os quatro finais depois de conferir as imagens reais na galeria. Reaberto
após salvar e percorrido 01/04 → 04/04: títulos, créditos, fotos e ordem
conferidos nas mídias efetivamente exibidas; quarto usa 447, terceiro é a
versão de cor suavizada. Capa de guarda-sol preservada. Outros grupos não
editados. Perfil final: A Casa 4, Visite 2, Sabores 4, Drinks 4 — 14 posições.
Quem Veio já não aparece: retirada fora desta execução, sem atribuí-la ao
Codex. A pendência anterior de acabamento no aplicativo está encerrada.

Relatório e roteiro do celular atualizados. Fontes, prompt, renderer,
manifesto, prévia, ZIP e evidências no diretório privado
`output/instagram-destaques-2026-11-18/casa-cor-unificada/`.
Somente três documentos em gestão; sem
segredos, banco, anúncio, Direct, feed, token ou rotina alterados. Reservas
sem mudanças. Diff, ZIP, QA visual e perfis/tamanhos dos JPEGs conferidos.

## 2026-11-18 · Codex — Jotform: Stories ativados e feed avaliado

Solicitação sem resposta era reply de Story, enquanto só DMs estavam
ativos. Painel confirmou conta/conexão corretas e Stories OFF; conversa
não localizada na busca do Jotform e pendente em Pedidos do Instagram.
Reply to Stories ativado, salvo e relido após reload: All Stories, All
Story Replies, base de conhecimento, mesma exclusão restrita de venda
artificial de seguidores/curtidas, sem fallback/horários/filtro de seguidores.

Prévia de Réveillon passou. Teste real pela conta do proprietário, 16h36
Fortaleza, recebeu resposta no Instagram e no histórico Jotform com marca
de Story e link correto. Story replies 0→1; DMs 36→37; cota 18→19/100.
Teste nomeava o evento em Story atual; não garante leitura de toda imagem
nem entrega a pedidos ainda não aceitos. Por pedido expresso posterior,
solicitação antiga aceita na Principal e respondida manualmente às 16h41,
com preços por mesa do lote 2 conferidos no site atual e link do evento.
Envio persistiu após reload; sem confirmação de leitura do destinatário.
Pausa automática de 12h após intervenção manual preservada.

Feed: 12 posts de 25/09–17/11, GET pelo cliente marketing existente, conta
e permissão conferidas, sem cortes de paginação informados. Treze comentários
de outras contas: duas perguntas comerciais, dez interações sociais e uma
reclamação de som vizinho. Uma pergunta já respondida pela casa. Nos seis
posts dos últimos 30 dias: nove comentários, duas perguntas e sete sociais.
Recomendação: atendimento pontual das dúvidas e revisão humana de reclamação;
comentários automáticos e menções seguem OFF, sem publicação de resposta
no feed. Palavras não garantem intenção nem consumo zero de cota.

Registro em docs/instagram-atendimento/REVISAO_2026-11-18.md; JOTFORM e
ATENDIMENTO_INSTAGRAM atualizados. Conteúdo individual do feed permanece
privado em tmp, fora do Git e da base do agente. Não houve nova credencial,
assinatura, piloto, cron, alteração de banco, anúncio ou feed. Site/reservas
sem mudanças; documentação revisada e pares das orientações da raiz idênticos.

## 2026-11-18 · Codex — Jotform: filtro de dúvidas no feed e Stories

Complemento solicitado pelo proprietário: exclusão nativa de interação
social sem pergunta/pedido de informação, sem fallback, nos dois canais.
Preserva dúvida sem interrogação, reclamação real e pedido de atendimento;
mantém a exclusão de venda artificial de seguidores. Cuidado: vírgulas no
texto viram categorias separadas ao salvar. Primeira redação foi dividida;
fragmentos corrigidos/removidos. Telas finais relidas após reload com
exatamente duas categorias, texto sem vírgulas no relatório de 18/11.

Feed agora ativo para posts/Reels, editando a automação antiga: resposta
somente por DM pela base; comentário público OFF, sem agradecimento
automático. Não foi criado comentário público de teste nem feita resposta
retroativa. Entrega a novo comentário continua sem ensaio; estado salvo não
é prova de entrega. Stories preservam base/todos os Stories com novo filtro.
Agente pausado na preparação e Enabled conferido após reativar/recarregar;
DMs comuns, menções OFF, memória, persona e base preservados.

Controle real pela conta do proprietário: reação só de emojis sem nova
resposta por pelo menos 64 s; dúvida sobre reserva para quatro pessoas sem
interrogação recebeu o portal, sem disponibilidade/confirmar reserva.
Cota consultada 20/100; também houve Direct real no intervalo. Teste usa
thread existente e não prova isenção de consumo para conversa excluída.
Não prometer economia exata: cota é de conversas, não mensagens.

JOTFORM, ATENDIMENTO_INSTAGRAM e relatório de 18/11 atualizados. Só
documentação no Git; sem segredo, banco, token, anúncio, plano ou rotina
alterados. Site/reservas sem mudanças; pares das orientações da raiz iguais.

## 2026-11-19 · Claude — Jotform: vinho inventado corrigido

O agente afirmou ter carta de vinhos num Direct real. Criados na Jotform a ação
"Always talk about" de vinho/rolha e o par de perguntas e respostas; os dois
testes na página pública saíram corretos. A cliente recebeu a correção manual
com desculpas às 11h40. Site `f8bdf5a`: o texto alternativo da foto da rolha
deixou de citar vinho. Detalhes no topo de
`docs/instagram-atendimento/JOTFORM.md`. Pendente: outros fatos do book que
não estão na base da Jotform podem gerar o mesmo erro.


## 2026-11-22 · Claude — Teknisa: pendências fiscais dos componentes

O caixa mostrou 16 componentes com pendência no cadastro de impostos.
Todos receberam NCM `21069090` em Impostos do Produto, PIS/COFINS
`0.00` onde estavam vazias, e Gênero 21, Tipo 04 e Origem 0 na aba
Fiscal. Tudo foi relido no painel. Os contratos estão no README do
Teknisa e os recibos em `tmp/teknisa/fiscal-componentes-2026-11-22/`.
Aviso: o cliente de componentes não preenche esses campos, então
complete-os ao criar um componente. Pendente: carga no caixa e venda de
teste.

Soda Italiana, a pedido do proprietário ("o que o imposto é menor"):
saiu de NCM `22089000` e CEST `02.002.00`, de bebida alcoólica, para
NCM `22021000` sem CEST, como Suco Copo e refrigerantes. O restante do
imposto já era igual. Relida por unidade e no cadastro global.

Aviso "notas pendentes/rejeitadas desde 06/08": são três NFC-e da
implantação (06/08 e 23/09, R$ 29 + R$ 10 + R$ 10). A SEFAZ confirmou
217 (não constam) para as três. O proprietário decidiu inutilizá-las,
mas a tela de inutilização do Teknisa só lista números pulados.
Detalhes e o registro de teste da nota 2/001 em
`docs/TEKNISA_ACESSOS_OPERACAO.md`. Pendente: suporte Teknisa.

## 2026-11-22 · Claude — Card de meta segue o gráfico diário

Na `index.html` e na `gerente.html`, a barra verde do card "Atingimento
da meta" agora soma o `venda_dia` do `painel_diario`. Antes ela usava o
`faturamento` total do mês. São os mesmos dias do gráfico de barras, que
param no `corte_venda` (Stone e sangria lançadas). O percentual e a
projeção já usavam esse corte via `tendencia_mes`. Assim, cartão ou Pix
de um dia sem sangria não adiantam mais a barra verde. Na `index.html`,
card e gráfico dividem a consulta (`diarioDoMes`). Se ela falhar, a
barra verde não aparece. Não houve mudança no banco nem nos KPIs. Nos
23 meses com venda, a soma das barras já era igual ao `faturamento`.
Testes em `test_desempenho_front.mjs` e `test_frontend_contracts.py`.

## 2026-11-22 · Claude — Réveillon: reativar reserva expirada

O proprietário recebeu o pagamento de RV-D30FC5 (mesa lateral 01) depois
que ela expirou e bloqueou a mesa para segurá-la. Nova migration
`20261122180000_reveillon_reativar_expirada.sql` cria
`rv_admin_reactivate`, só para administradores. Ela volta a reserva expirada
para pré-reserva na mesma mesa, com o preço original e um prazo novo.
Retira o bloqueio só com confirmação do painel. Recusa mesa ocupada e
limite de cadeiras estourado. Foi aplicada no `portal`, com a versão
registrada na mesma transação. Grants: `authenticated` sim, `anon` não. Não
alterou dados. No `reservas`: botão "Reativar reserva" na ficha, coluna Data
e ordenação por clique no título da lista de reservas. Testes:
`reveillon-reactivate-tests.sql` e `reveillon-deposit-tests.sql` passaram no
`portal` em ROLLBACK, e o novo teste de navegador passou em 390/1366px.
Pendente: o proprietário reativar RV-D30FC5 e registrar o pagamento.

## 2026-11-22 · Claude — Jotform: reserva, terça em dobro e quarta do camarão

Dois erros reais no Direct: "precisa fazer reserva?" recebeu "Sim", e duas
perguntas sobre a terça em dobro do almoço receberam o cupom Fortal em
Dobro. Na Jotform, a ação do Fortal só dispara com a palavra Fortal. Entraram
quatro ações (terça em dobro, quarta do camarão, promoções em geral e
"precisa reservar?"), uma seção de promoções da casa na fonte de cupons e
três pares de perguntas e respostas. A prévia passou nos 12 cenários,
incluindo os controles. A cliente recebeu a correção com desculpas pelo
Business Suite. Book, `CONHECIMENTO.md` e `JOTFORM.md` atualizados.
Pendências: horário, feriados e delivery da quarta do camarão; revisar as
datas da pausa da terça em dobro (dezembro e janeiro) quando ela voltar. O
site (home e almoço executivo) ainda descreve a terça em dobro sem a pausa.

## 2026-11-22 · Claude — Quarta do camarão e site da terça em dobro

Respostas do proprietário às pendências da entrada anterior. Quarta do
camarão: vale em qualquer horário, inclusive em feriado (leitura do "sim" na
resposta), e não vale para delivery. Ação e fonte da Jotform atualizadas e
testadas na prévia. Site `92bdd9a`: home e almoço executivo avisam que a terça
em dobro não acontece em dezembro de 2026 nem em janeiro de 2027. A conversa
de "Estão com vagas?" fica sem correção, por decisão do proprietário. Pendente
apenas revisar as datas quando a terça em dobro voltar.

## 2026-11-23 · Claude — Stone: recuperação de 16/11 e pedido antes das 4h

CSV de vendas/recebíveis vazios: o filtro no portal da Stone estava por CNPJ;
o histórico mensal veio completo. Os três arquivos (1.804 vendas, 1.468 e 831
recebíveis) foram comparados por identificador e estão inteiros no banco; 259
linhas novas, recálculo concluído. O aviso "sem importação confirmada" vinha
dos CSV vazios que continuavam na lista.
Falha diária da API desde 18/11: XML de 16/11 pedido às 00h41, antes da
liberação, recebeu HTTP 400 e ficou sem repetição. Com autorização do
proprietário, uma única consulta retornou 200; dia fechado pelo cache, 172
baixas conferidas, saúde sem atraso e fechamento contíguo até 21/11.
Correção: XML e Pix só são pedidos a partir das 5h do dia seguinte, sem gastar
a reserva antes disso (`HORA_LIBERACAO` em `api_stone_rotina.py`), com teste.
Detalhes em `docs/INTEGRACAO_API_BANCOS.md`. Sem migration. 22/11 aguarda a
aquisição de hoje, atrasada no GitHub; as vendas já entraram pelo CSV.

## 2026-11-24 · Codex — desempenho recente e campanhas

Revisão somente de leitura: GA4 e reservas comuns em 17–23/11 contra
10–16/11; Instagram em 16–22/11 contra 9–15/11; Search Console e Perfil
Google em 15–21/11 contra 8–14/11. Últimos dias do GA4 sujeitos à consolidação.
Site www: 2.441 sessões, 1.952 usuários ativos e 4.184 visualizações de
página. QR das mesas separado da descoberta externa. Portal: 13 reservas
públicas criadas contra sete; comparecimentos ainda exigem conferir quatro
reservas de datas passadas que permanecem confirmadas.

Meta: conta e 16 campanhas relidas, com término dos dois conjuntos novos
já vencido. ChatGPT: quatro campanhas conferidas, todas com término vencido;
sem linhas de entrega na semana atual. Google Ads aberto na sessão existente,
conta Sir Fisher Praia conferida: Performance Max finalizada, sem gasto ou
impressões nos dois períodos. As 12 ações de conversão ativadas não incluem
reserva confirmada; Store visits informa configuração incorreta. Vínculo
Ads/GA4 relido. Não atribuir visitas ou lucro a cliques, seguidores ou eventos
enviados; consumo das reservas continua sem vínculo com a mídia.

Evidências agregadas e scripts de leitura em `tmp/desempenho-2026-11-24/`,
ignorados pelo Git; sem nomes/contatos de clientes. Recomendações entregues
na conversa. Nenhum anúncio, verba, banco, site, credencial, mensagem ou
agendamento foi alterado. Única alteração versionada: este registro.

## 2026-11-24 · Codex — retomada de Ambiente na Meta

Após a revisão, o proprietário pediu escolher a melhor opção e ativar
novamente. Retomado o reel próprio de Ambiente de 28/09, que teve o menor
CPC do link e uma reserva identificada marcada como comparecida. Nova
rodada, com histórico separado: campanha `120255072476160120`, conjunto
`120255072476520120`, anúncio `120255072477670120`, conta Meta confirmada
`1004410887092327`. Nome: `SF | Ambiente | Retomada 24nov | Trafego`.

Teto desta rodada: R$150, sendo R$130 de orçamento total de mídia e R$20
reservados para impostos, conforme a proposta anterior de sete dias. Início
24/11/2026 às 02h25min01s; término 01/12/2026 às 02h25min01s, Fortaleza.
Meta exibe 03h25 em America/Noronha. Raio de 20 km do restaurante, 21–65
anos; Instagram feed, Stories e Reels. Objetivo tráfego, otimização para
cliques no link, cobrança por impressões. Destino: home oficial, com acesso
ao cardápio e às reservas. Não prometer otimização ou resultado em reservas.
UTM própria: `ambiente_retomada_20261124`, com ID do conteúdo e da campanha.

Criados pausados pela ferramenta validada `scripts/marketing/impulsionar.py`.
Conta, elegibilidade do reel, destino real do CTA, atribuição, orçamento,
público e datas relidos antes de ativar anúncio → conjunto → campanha.
Os três níveis foram relidos com status configurado ACTIVE; anúncio passou
de IN_PROCESS para PENDING_REVIEW. Aprovação e entrega efetiva dependem da
Meta. Não existe acompanhamento recorrente criado por esta tarefa. Revisão
manual recomendada no terceiro dia e no fechamento, com reservas e visitas
separadas de cliques/seguidores. Google, ChatGPT e testes anteriores preservados.

Sete testes do contrato de impulsionamento passaram. Home HTTP 200, links de
reserva e script de atribuição conferidos. Plano, prévia de configuração e
recibos antes/depois em `tmp/meta-ads/`, ignorados pelo Git. Sem alteração de
código, banco, credencial ou automação; somente este registro versionado.

## 2026-11-24 · Codex — acessos ao site nas últimas oito semanas

Consulta GA4 somente de leitura, propriedade oficial e host
`www.sirfisher.com.br`, oito blocos de sete dias de 29/09 a 23/11/2026,
no fuso de Fortaleza. Sessões, usuários ativos e páginas por semana; QR e
Instagram pago separados. Total consultado diretamente em 56 dias:
8.905 sessões, 6.923 usuários ativos e 15.973 visualizações de página.
Semana recente: 2.441 sessões, incluindo 847 por QR e 751 por Instagram
pago. Primeira semana: 415 sessões. Os últimos dias podem consolidar depois.

Contagens estimadas de sessões do GA4 diferem conforme a agregação:
soma dos oito recortes 8.824, consulta única 8.905 (0,9% de diferença).
Primeiro recorte conferido também em consulta independente; visualizações
somadas conciliam em 15.973. Preservados os retornos, sem ajustar números.
Documentação oficial de aproximação por HLL++ consultada. Usuários de
semanas diferentes não devem ser somados como pessoas únicas do período.
Evidências em `tmp/desempenho-2026-11-24/site-8-semanas.json`, ignorado pelo
Git. Sem mudanças no site, anúncios ou banco; apenas este registro versionado.

## 2026-11-24 · Codex — entrega da retomada confirmada

Consulta de acompanhamento às 02h51 de Fortaleza: campanha
`120255072476160120`, conjunto e anúncio agora com status efetivo ACTIVE.
Meta retornou 137 impressões, seis cliques no link e R$0,66 de mídia no dia
24/11 parcial. Confirma entrega após a análise; amostra inicial, sem avaliação
de eficiência. Reel reutilizado: Ambiente, publicação própria de 28/09,
`18113719193582226`, https://www.instagram.com/reel/Dd1jlNbBdIH/.
Mesma mídia da rodada anterior, nova rodada publicitária; não houve nova
publicação orgânica. Teto e datas preservados. Consulta somente de leitura;
comprovante em `tmp/meta-ads/retomada-20261124-status-consulta.json`.

## 2026-11-24 · Claude — trocar o nome na escala

`escalas.html`: o nome na tabela "Escala semanal" virou campo editável (Enter
salva, Esc desfaz). Usa a RPC existente `salvar_escala_funcionario` com os
demais dados iguais, então quem entra herda os turnos. Corrigidos no caminho:
salvar o cadastro em "Equipe" zerava a ordem manual para 100; adicionar pessoa
quebrava depois de gravar e não recarregava; erro ao salvar cadastro ou
horário usava variável inexistente e não mostrava a mensagem. Sem migration.
Testado em navegador com dados fictícios; nenhum nome real foi alterado.

## 2026-11-24 · Claude — escala destaca jornada não cumprida

`escalas.html`: qualquer diferença (a partir de 1 min) entre a semana e a
jornada pinta a linha, mostra "faltam/passa X", lista os nomes no topo e conta
na aba da equipe. Regras do proprietário em `JORNADAS`: 44h com intervalo de
1h; a partir de 16/12/2026, 42h com 1h15, pela data de Fortaleza. Vale o menor
entre a jornada do cadastro e o teto; horas e intervalo são recalculados no
navegador (turno gravado com 1h conta 1h15 após a virada). O seletor de 42h
antes da data é simulação sem edição, porque existe só uma escala gravada.
Views do banco continuam usando o intervalo e a jornada gravados. Sem
migration. Atenção: no 5x2, 1h15 leva 44h a 42h45; faltam 45min na semana.

## 2026-11-24 · Claude — 42h: intervalo de 1h12 e entrada 12min mais tarde

Decisão do proprietário, substitui o 1h15 do recado anterior: a partir de
16/12/2026 a escala usa intervalo de 1h12 e entrada +12min (24min x 5 dias =
2h). `ajustaTurno` aplica sobre turno gravado com o intervalo antigo; gravar
o turno salva o novo e ele não desloca de novo. O início do intervalo só move
para manter a margem de 90min (quatro turnos na escala de hoje). Simulação com
a escala real, em leitura: as 11 pessoas em 42h00. Única consequência: a
primeira entrada vai a 08:52 e a janela abre 08:40 (9h menos 20min), alerta
nos sete dias nas duas equipes; "Chega antes" não foi alterado.

## 2026-11-24 · Claude — 42h: 8min na entrada, 8 no intervalo e 8 na saída

Nova decisão do proprietário, substitui o 12/12: a partir de 16/12/2026,
entrada +8min, intervalo de 1h08 e saída -8min (24min x 5 dias = 2h).
Simulação com a escala real, em leitura: 11 pessoas em 42h00; os mesmos
quatro turnos movem o início do intervalo para manter 90min de margem.
Sobram 8min descobertos na abertura (08:40-08:48) e 8min no fim da janela de
fechamento, todo dia e nas duas equipes; a página mostra 10min porque amostra
em passos de 5. `escala_funcionamento` não foi alterado.

## 2026-11-24 · Claude — janela da escala reduzida

A pedido do proprietário, gravado pelo formulário da própria página:
`escala_funcionamento` com pré-abertura 12min e pós-fechamento 7min (seg a
qui) e 22min (sex a dom). Horários públicos iguais. Conferido no banco e na
produção: zero alertas na escala de hoje (44h) e na simulação de 42h.
O fechamento descoberto por 8min é aceito; se precisar, hora extra. Campos
de minutos passam a aceitar passo de 1.

## 2026-11-24 · Codex — análise do ritmo de vendas do Réveillon

Consultados reservas, pagamentos ativos, lotes, bloqueios e capacidade no
Supabase `portal`, pela rota Management API `database/query/read-only`, com
credencial existente verificada. Cruzamento com consultas reais do MCP
Google Analytics nas páginas do evento e do mapa. Comparação de coortes
pela criação da reserva com pagamento confirmado, em janelas iguais de sete
dias ao redor da virada de 17/11 às 11h07 de Fortaleza; atualização até a
tarde de 24/11 separada da janela fechada. Não confundir pagamento posterior
de reserva do lote anterior com nova venda do lote atual, nem somar sessões
dos dois domínios como pessoas únicas. Dados recentes do GA4 são provisórios.

Recomendação entregue na conversa: considerar vender a mesa da diretoria
no lote vigente e condicionar novo lote à redução do estoque e a novas
vendas com pagamento; cenário de reajuste mantém a consumação e repete o
incremento por pessoa da troca anterior. Conferidos desconto Pix real,
diferença entre contratado e recebido e limite global de cadeiras, incluindo
a necessidade de preservar lugares para o bloqueio do patrocinador.
Não pressupor a capacidade antiga das laterais da documentação: conferir
configuração vigente antes de prometer extras.

Somente este registro versionado. Totais agregados privados em
`reservas/tmp/reveillon-2026-11-24/`, ignorado pelo Git; nenhum dado pessoal,
valor financeiro bruto ou credencial incluído no commit. Sem migration,
mudança de interface, anúncio, preço, bloqueio, reserva ou pagamento.
Liberação da mesa e virada de lote permanecem como decisões do proprietário;
o pedido atual foi de análise.

## 2026-11-24 · Claude — análise da escala contra o movimento (só leitura)

Nada foi alterado na escala, na página ou no banco. Achados: contra os
lançamentos do Saipos (01/09 a 29/10, 59 dias) a defasagem pedido–pagamento
que melhor ajusta é ~45min (correlação 0,886; 75min dá 0,846), e os 75min
escondem a noite; a régua de 4,34 foi calibrada com essa curva e a média
esconde dias cheios (usar também o percentil 80). Com 42h, 8/8/8 alonga
intervalos encadeados de hora em hora e cria sobreposições de 8 a 10min.
Propostas de intervalo e turno entregues ao proprietário, aguardando decisão.

## 2026-11-24 · Codex — uso da consumação do Réveillon no caixa

Esclarecimento operacional, sem alteração dos sistemas: o portal já calcula
a consumação por reserva e a exibe na ficha e na confirmação. Ainda não há
procedimento validado para aplicar esse crédito no Teknisa. O histórico de
adiantamento POS/PC de 30/10 não comprova um recebimento específico para
consumação de evento já paga. Proposta apresentada como pendente de validação:
identificar mesa e reserva, lançar os produtos normalmente e abater o crédito
elegível no fechamento com identificação de valor recebido anteriormente,
cobrando apenas o excedente. Não presumir desconto comercial, novo ingresso
de Pix/dinheiro, transferência automática ou integração com vouchers de sócios.
Definir tratamento de serviço/couvert antes do evento. Nenhuma configuração,
comanda, venda ou recebimento criado. Catálogo local tentou executar, mas
`node` não está no PATH deste PC; manuais locais e manual oficial consultados.

## 2026-11-24 · Claude — escala ajustada ao movimento e régua em 45min

Aprovado pelo proprietário. 27 turnos regravados pela página (44h e folgas
iguais; conferidos 55 de 55 no banco). Cópia anterior e plano em
`tmp/escala-2026-11-24/`, ignorado pelo Git. Migration `20261124190000`
aplicada e registrada: defasagem 45min e capacidade 3,97 (pico 11,885 / 3).
Textos de reserva da página e `supabase_schema.md` acompanham. Correção do
recado anterior: a correlação 0,846 é de 70min, e 0,886 é de 50min.

## 2026-11-25 · Claude — Teknisa: perfil de administrador com menu reduzido

Pedido de acesso total para uma operadora não concluído. O login do
proprietário, no perfil Administrador de sistema, também está sem as telas de
Operador, Perfil e relatórios. Só leitura. Aguarda o suporte Teknisa restaurar
o perfil; detalhe em `docs/TEKNISA_ACESSOS_OPERACAO.md`. Aviso no login: sistema
perde a validade em 25 dias.

Conferido de novo em 26/11: menu ainda reduzido, sem Operador e Perfil.
Ajuste da operadora segue pendente do suporte.

## 2026-11-25 · Codex — cliques e pedidos de eventos, últimos 30 dias

Auditoria somente de leitura de 26/10 a 24/11/2026, no fuso de Fortaleza.
GA4 oficial (353205396): `click_eventos` teve 19 eventos e 12 usuários no
período. Origens de sessão: ig/social 5 cliques; chatgpt/paid 4;
chatgpt.com/ai-assistant 3; google_maps/organic 3; qr_code/offline 2;
google/organic 1; site/organic 1. São cliques de saída para eventos, não
contagem de visitas à página ou atribuição dos pedidos.

No portal confirmado, a rota Management API `database/query/read-only`
retornou 1 pedido em 10/11 (approved) no período; histórico atual com 3
pedidos associados a 2 contatos: 2 em 30/09 e 1 em 10/11. Nenhum dado pessoal
foi exportado. A origem dos pedidos só distingue site/admin, sem UTM.

Lacuna confirmada no navegador em produção: `/eventos/` carrega somente
`eventos.js`, sem gtag/dataLayer nem SDK de Analytics. GA4 não retorna
pageviews desse caminho. A função `quote()` calcula sem persistir simulações;
o registro em `event_requests` acontece apenas no envio com contato.
Portanto, visitas diretas, simulações e abandonos históricos não podem ser
quantificados com essas fontes. Não interpretar ausência de medição como zero
nem calcular conversão dividindo pedidos por usuários de cliques.

Evidências agregadas em `tmp/eventos-auditoria-2026-11-25/`, ignorado pelo Git.
Alterado apenas este canal; sem migration, mudanças de site ou banco, envios
de formulário ou nova coleta. Pendente para acompanhamento futuro: medir
visita, etapas, simulação concluída, escolha e envio, preservando a origem.

## 2026-11-25 · Codex — medição do configurador de eventos publicada

Pedido de correção concluído no site, commit `4bf1d2d`. `/eventos/` agora
carrega GA4 e as preferências compartilhadas de publicidade/origem. Coleta
visita, início, etapas, impedimentos, tentativa/sucesso/erro de simulação,
escolha e tentativa/sucesso/erro de envio. Repetir a mesma escolha não duplica
o evento; chamadas simultâneas de cálculo/envio são impedidas. Sucesso de
envio depende da resposta da API. Eventos personalizados só vão para GA4,
sem contato, configuração, data do encontro, código ou texto de erro.
URLs estatísticas sem query/hash, com UTMs nos campos nativos de campanha.

Dia a dia e origem podem ser consultados por `date`, `eventName` e
`sessionSourceMedium`, com `eventCount`/`totalUsers`; usuários do período
não são a soma dos dias/etapas. Não houve alteração do banco, da Edge
Function, do painel nem cadastro de conversões de anúncios. A origem dos
pedidos no banco continua site/admin; a nova análise de canal ocorre no
Analytics. Histórico anterior à publicação não foi recuperado.

Validações: 134 testes Deno passaram; configurador em 390/1440 px passou
localmente e em produção (`eventos_browser_test.py --published`), com API
e SDKs simulados. Teste de CSP/consentimento com SDKs reais passou localmente
e no endereço público (coleta interceptada; GA 6, Ads 3, Meta 1, OpenAI 1).
Sem pedidos reais ou eventos de teste enviados. Capturas dos dois formatos
inspecionadas; limites, erros, recusa e falha do Analytics cobertos. Hashes,
CSP, FAQ e catálogo estático conferidos; CI de assets e GitHub Pages do
commit concluídos com sucesso. Evidências locais no tmp da auditoria.
Contrato e comandos em `site/tools/analytics/README.md`. Coleta nova desde
25/11/2026; bloqueadores/rede ainda podem causar diferenças frente ao banco.

## 2026-11-25 · Codex — QR, perfil de clientes e publicidade: diagnóstico

Consulta real GA4: de 26/10 a 24/11, `qr_code / offline` teve 1.746 usuários
e 2.711 sessões atribuídas; apareceu apenas a campanha
`cardapio_restaurante`. 581 usuários dispararam `publicidade_aceita` em
sessões QR no período (evento existe desde 11/11); não confundir com tamanho
elegível de público Meta/Google ou calcular aceite sobre todos os visitantes.
Vínculo Google Ads presente, com personalização habilitada.

Perfil QR de 03–24/11 consultado pelo MCP e pelo script canônico, usando
o Python do venv do site: idade e gênero retornam apenas `(not set)` em
1.282 usuários ativos; interesses sem linhas, todos sujeitos a thresholding.
Não inferir perfil demográfico, zero interesse ou ausência de clientes.
Relatório agregado em `tmp/perfil-qr-2026-11-25/`, ignorado pelo Git.

Ponto a corrigir antes de ampliar públicos: `signalQrVisit()` em
`site/assets/js/atribuicao.js` usa origem persistida por até 90 dias e
dispara uma vez por página com permissão. Portanto, `VisitaQR` pode ocorrer
em retornos sem nova leitura do QR; não comprova nova presença física.
Separar chegada atual pelo QR, contexto mesa/entrada e retorno posterior,
preservando a campanha anterior e sem eventos duplicados por navegação.

Proposta entregue: medir jornada QR/cardápio, pesquisa opcional curta
(morador/visitante, primeira visita/retorno e como conheceu), relatório de
comportamento e resultados, públicos nativos por plataforma com consentimento
e teste de publicidade orientado a reservas/comparecimento. Origem declarada
não substitui origem medida; cidade por IP não informa residência. Não usar
QR como compra. Sem alterar o destino atual dos QRs das mesas, que abre a
home por decisão anterior do proprietário; cardápio direto seria hipótese
de teste. Não criar nova rotina recorrente ou públicos duplicados.

Meta: último inventário documentado é 11/11; público de engajamento e
semelhante criados, público QR ainda pendente naquele registro. Estado atual
de recebimento/elegibilidade não foi relido na Meta e continua a conferir.
Sem mudanças em campanhas, consentimento, site, banco ou agendamentos nesta
análise. Documentação oficial atual de Google/Meta consultada.

## 2026-11-25 · Codex — ganho dos aceites e uso real do público QR

Proprietário corrigiu o contexto: só há QR nas mesas. Seu objetivo é usar
automaticamente os sinais de quem aceita publicidade; pesquisa e mudança
do destino do QR não são necessárias para isso. `docs/CARDAPIO.md` atualizado:
material preparado para entrada não comprova implantação. Diagnóstico atual
acrescentado em `docs/PUBLICOS_PUBLICIDADE_2026-11-11.md`.

GA4 relido: 584 eventos/581 usuários em `publicidade_aceita` de sessões QR
entre 26/10 e 24/11. Os dois públicos QR de 90 dias continuam presentes e
com personalização habilitada. Isso não comprova elegibilidade de todos nem
ganho comercial incremental.

Meta Marketing API consultada em leitura, identidade `sirfisherfc` e
`ads_read` confirmados, conta do Portfólio esperada. Inventário completo:
somente dois públicos, engajamento Instagram e seu semelhante, ambos prontos;
público QR ainda não existe. Dos 17 conjuntos, três ACTIVE: destino WEBSITE,
otimização LINK_CLICKS e sem público personalizado no targeting. Não inferir
que o pixel não tem qualquer utilidade para a plataforma, mas não há uso
explícito de público QR ou ganho de vendas demonstrado pelos aceites.

Explicada correção de `VisitaQR`: entrada atual QR/offline, janela curta
para aceitar na página seguinte e deduplicação por visita, com atribuição de
90 dias separada. Ainda não aplicada: usuário perguntou como corrigir.
Nenhuma alteração de coleta, anúncio, público, orçamento ou banco. Consultas
reais e diff documental validados; evidências em `tmp/qr-aceite-2026-11-25/`.

## 2026-11-25 · Codex — público QR e semelhante na Meta concluídos

Proprietário reforçou o objetivo de públicos semelhantes; repetição de sinal
em retorno ao site é aceitável para essa finalidade. Proposta de separar
novas leituras deixa de ser prioridade. Nenhuma alteração em `VisitaQR`,
QR impresso, site, consentimento ou formulário de cliente.

Marketing API: conta/pixel e identidade `sirfisherfc` confirmados, com
ads_management existente. Criados e relidos `Clientes QR com aceite | 180
dias` (120255101123660120, regra exata do evento consentido VisitaQR) e
`Semelhante 1% | Clientes QR` (120255101123670120, origem no primeiro).
Delivery 200 nos dois; operation 441/300, em preenchimento/atualização.
Tamanho inicial não consolidado. Histórico do próprio evento aproveitado,
sem upload de clientes ou regra genérica por URL. Pixel já recebia VisitaQR.

Google Ads aberto com sessão existente, conta 149-377-8788 confirmada: listas
QR 9499060310/9499064759 presentes, abertas e não usadas. Interface mostrou
0 Pesquisa/YouTube/Display e 8 Gmail, volume insuficiente; nenhuma campanha
veiculando. GA4 e Google Ads não têm a mesma população elegível. Nenhum
novo login, token, campanha, anúncio ou orçamento foi solicitado/criado.

Ferramenta `scripts/marketing/publicos_qr.py` criada com prévia padrão,
inventário completo, validação de conta/pixel/regra, criação limitada e
releitura. `meta.py` ganhou apenas a rota de criação dos dois públicos fixos;
outros fluxos continuam em v26. v27 recusou subtype=WEBSITE; contrato
corrigido conforme guia, inferindo o tipo pela regra; semelhante sem país.
18 testes de contrato/idempotência/recuperação sem rede passaram. Prévia,
criação e nova consulta de leitura reais concluídas. Documentação atualizada
em `docs/PUBLICOS_PUBLICIDADE_2026-11-11.md`; recibos no tmp ignorado.

Uso efetivo do semelhante em campanha/sugestão e reativação de campanhas
Google continuam etapas de campanha; não foram alterados conjuntos ativos
ou verba nesta preparação. Fonte automática de públicos agora criada na
Meta e compartilhamento Google comprovado, sem promessa de ganho de vendas.

## 2026-11-25 · Codex — teste Meta aberto × semelhante QR programado

Proprietário pediu campanhas para comparar e informou R$300 no total.
Programados R$260 de mídia (R$130 por grupo) e R$40 de margem para cobranças
adicionais, seguindo a rodada anterior. Início 26/11 às 9h e fim 03/12 às
9h, Fortaleza; na conta Meta America/Noronha aparece 10h.

Experimento nativo SPLIT_TEST `2143173756312504`, divisão aleatória 50/50.
A aberto: campanha 120255101248710120, conjunto 120255101255550120,
anúncio 120255101257230120. B semelhante QR: campanha 120255101257490120,
conjunto 120255101258020120, anúncio 120255101259830120. Ambos com mesmo
reel Ambiente (18113719193582226), CTA/destino `/conheca/`, Instagram feed/
Stories/Reels, raio 20 km, 21–65 anos, LPV e exclusão da mesma base de
clientes QR. Expansão do semelhante desligada e relida; UTMs distintas.

Criados pausados, configurações e células relidas; destino real dos dois
CTAs conferido no Gerenciador. Ativação em seis entidades concluída, status
ACTIVE nos três níveis dos dois grupos; anúncios IN_PROCESS na primeira
leitura, sujeitos à análise Meta. Início futuro não comprova entrega.
Rodada Ambiente existente, Google, ChatGPT, site, banco e consentimento
preservados. Nenhum novo agendamento ou rotina recorrente.

Ferramenta `scripts/marketing/teste_publicos_qr.py`, testes e contrato
restrito para criar estudo/reparar targeting do teste em `meta.py`.
35 testes sem rede passaram; destino em produção passou no teste de CSP/
consentimento com coletas interceptadas. Relatório antes do início retornou
not_started. Critério primário: custo por LPV; GA4, reservas e comparecimento
como medidas adicionais, sem tratar clique como venda ou garantir vencedor.
Plano, recuperação e comandos em `docs/TESTE_PUBLICOS_QR_2026-11-26.md`;
recibos em `tmp/teste-publicos-qr-2026-11-25/`. Persistência após cada criação
evitou duplicação ao corrigir parâmetro/horário; sempre pausado na preparação.

## 2026-11-26 · Claude — Search Console e SEO do Jardim Japonês

Aviso novo "Página alternativa com tag canônica adequada" (e-mail de 24/11):
é `reservas.sirfisher.com.br/?sf_cta=topo`, cópia com parâmetro proposital que
já aponta para a canônica do portal. Nenhuma ação. `/jardim-japones/` estava
indexada (rastreio 25/11). Search Console 27/10–26/11: 3.502 impressões, 11
cliques, posição média 8,5; GA4: 20 visualizações, 14 usuários. Site
`a582e2a`: título e descrição com horário e entrada grátis, FAQ com custo e
feriados, horário e mapa no `TouristAttraction`, `lastmod` no sitemap.
Publicado e conferido; IndexNow HTTP 200; indexação solicitada no Google.
Pendente: comparar CTR em ~3 semanas; fotos próprias pós-reforma ainda faltam.

## 2026-11-29 · Codex — explicação da variação do caixa do gerente

Conferidos `gerente.html` e as migrations de fechamento, exclusão de espécie
e ajuste da bonificação. O card compara o fechamento previsto do mês com o
fechamento anterior, descontando a espécie ainda não depositada de ambos;
divide a diferença pelo módulo do saldo anterior e arredonda a uma casa.
A base da bonificação neutraliza categorias marcadas, com Distribuição de
Lucros marcada na migration, enquanto o percentual do card mantém esses
movimentos. Análise do código, sem consulta aos saldos atuais do banco ou
reprodução dos 13,6% da imagem. Nenhuma mudança de regra, interface ou banco.
Orientações da raiz conferidas com as cópias versionadas: idênticas.

Na continuação, consultada `bonificacao_base_mes` pela rota somente de
leitura da Management API, com destino portal validado. Os agregados de
outubro e novembro reproduziram os -13,6% da imagem, com corte de caixa em
27/11/2026. Subtrações de espécie e percentual conferidos com Decimal.
Valores financeiros apresentados somente ao proprietário na conversa,
sem inclusão no repositório. Conector sem permissão para portal; credencial
local existente funcionou. Nenhuma alteração no banco ou na aplicação.

## 2026-11-30 · Codex — resultado parcial do teste A/B Instagram QR

Identidade @sirfisherfc, conta de mídia e campanhas conferidas por GET.
Ambos os grupos seguem ACTIVE, com verba e término programados preservados.
Relatório de 26–30/11, sem paginação pendente: semelhante QR tem menor
custo por landing page view; comparação ainda parcial, sem vencedor final.
GA4 oficial consultado pelo MCP: sessões, engajamento e cliques por campanha
e host; sem eventos de confirmação/comparecimento para as duas UTMs.
Portal validado com credencial local existente e rota somente de leitura:
nenhuma reserva vinculada às duas UTMs desde o início do teste. Isso não
mede clientes sem reserva nem comprova ausência de vendas. Fuso Meta Noronha
e GA4 Fortaleza, dia corrente incompleto e processamento ressalvados.

Somente este registro foi alterado; agregados privados em
`tmp/teste-publicos-qr-2026-11-25/*2026-11-30.json`, ignorados pelo Git.
Sem código, migration, escrita no banco, mudança de campanha ou agendamento.
Pendente: comparação dos sete dias após 03/12 às 9h, com margem para
processamento. Leituras e cálculos conferidos; orientações da raiz idênticas
às cópias versionadas.

## 2026-11-30 · Codex — impulsionamento individual do Reel de hoje

Escolha expressa do proprietário: individual, teto R$200, sete dias.
Campanha `120255167040960120` criada pausada e depois ativada, com
R$170 de mídia e R$30 de reserva; semelhante QR 1%, 20 km, 21–65 anos,
somente Instagram, expansão desligada. Reel `18129338305912751`, legenda
original, CTA para /conheca/, otimização LPV e UTM própria.
Janela 30/11–07/12 às 11h de Fortaleza; conta exibe 12h.

Relidos conta, elegibilidade, origem do público, quatro entidades,
hierarquia, segmentação, verba, datas, CTA e UTMs. Destino confirmado
por API (`call_to_action.value.link`) e interface; página abriu no navegador.
Três níveis ACTIVE; anúncio PENDING_REVIEW na leitura final,
aprovação/entrega pendentes.
Status das campanhas anteriores preservados e rascunho preexistente
intocado. Sem novo teste A/B, alteração de site, banco ou atendimento.
Nova exposição ao semelhante durante o fim do A/B deve constar da análise.

Alterados somente este canal e `docs/TESTE_PUBLICOS_QR_2026-11-26.md`;
recibos/executor privados em `tmp/impulsionar-reel-2026-11-30/`. Prévia,
cinco rejeições offline de plano divergente e leituras reais aprovadas.
Nenhuma migration ou rotina recorrente. Pendente: processamento da Meta
e conferência de desempenho após iniciar; sem nova autorização de gasto.

## 2026-11-30 · Codex — dois avisos de indexação do Google

Lidos os e-mails de 29/11 às 20h07 e 20h10 de Fortaleza: um sobre URLs
do sitemap e outro sobre o site, ambos com o motivo de canônica diferente.
Consulta real pela URL Inspection API, com a conta de serviço existente:
`https://reservas.sirfisher.com.br/?lang=en` apresenta exatamente esse
motivo; declara a si mesma, mas o Google escolheu a raiz do portal.
Rastreio de 28/11 às 15h06 UTC; URL consta do sitemap do portal.
Os dois avisos são compatíveis com esse mesmo caso; os e-mails não trazem
lista de URLs e o relatório agregado não foi aberto (navegador integrado
indisponível), portanto não se afirma que não existam outros exemplos.

É o mesmo portal, mas outra URL em relação ao aviso anterior:
`?sf_cta=topo` continua como alternativa com canônica adequada. A raiz do
portal está indexada; `?lang=pt` também. No sitemap do site institucional,
14 das 15 URLs estão indexadas; `/sobre/` está detectada, ainda não indexada,
por outro motivo. `/reservas/` e `/jardim-japones/` seguem indexadas.
O Google registrou canônica declarada `?lang=en` também na raiz do portal;
`assets/js/i18n.js` muda a canônica conforme idioma escolhido/salvo/navegador.
Diagnóstico registrado, sem alterar código, sitemap ou solicitar validação.
Somente este canal mudou; nenhuma migration ou publicação de aplicação.
Orientações da raiz conferidas: pares idênticos.

## 2026-11-30 · Codex — varredura Semrush e preservação antes da exclusão

Sessão autenticada do Chrome acessada pelas ferramentas Chrome DevTools,
sem novo login. O navegador integrado indisponível não impediu esse acesso.
Painel confirma exclusão dos dados excedentes em 01/12 e assinatura sem
toolkits ativos. Inventariados cinco projetos: original 31730835, cópia
31731302, local/celular Fortaleza 31731491, ChatGPT PT 31731503 e EN 31731868.
Preservadas as tabelas completas dos acompanhamentos: 48 + 48 + 40 palavras-
chave (com repetições entre projetos) e 38 + 12 perguntas, 186 linhas.
Sources: todas as páginas de URLs dos dois idiomas, 362 PT (221 atuais,
141 perdidas) e 151 EN (64 atuais, 87 perdidas), sem URLs repetidas em cada
idioma. Menção, posição, fonte e visibilidade ficaram separados.

Auditorias existentes de 25/10, 30/10 e 07/11: 96%, 96% e 92%; zero,
zero e 17 ocorrências de erro. As 17 são hreflang em variantes de reserva;
os 19 links externos com erro são o mesmo WhatsApp, HTTP 429 no rastreio
de 07/11. Sem novo crawl ou confirmação de quebra atual para clientes.
On Page SEO Checker: preservadas as 41 ideias e os detalhes das seis páginas;
termos de concorrentes/endereços alheios prejudicam as sugestões automáticas.
Coletados dados orgânicos BR, dez domínios de backlinks, lista de backlinks
até o limite gratuito e relatório local salvo 15746095. O scan local marca
perfis conhecidos como ausentes; não usar isso para recriar/apagar perfis.

Acervo ignorado pelo Git em `../site/_materiais/semrush-varredura-2026-11-30/`:
`RELATORIO.html`, sete CSVs derivados, 62 capturas JSON, manifesto com hashes
e gerador local; ZIP irmão `semrush-preservacao-2026-11-30.zip` validado.
Exportação nativa requer plano pago. Orgânico mostra dez das cem linhas;
backlinks também tem corte gratuito. AI Visibility separado abriu só o menu;
Organic Traffic Insights e Backlink Audit mostraram configuração inicial.
Detalhes da lista de issues da cópia não carregaram; resumo preservado.
Capturas intermediárias de carregamento não contam como relatórios lidos.
O acervo é para consulta, não restaura projetos, séries diárias ou respostas
completas no Semrush. A interface não identifica quais objetos sobreviverão.

Validados 186 registros de acompanhamento e 513 fontes, larguras dos CSVs,
unicidade de fontes por idioma, hashes, links locais HTML, JSONs e ZIP.
Somente este canal versionado; nenhum código, migration, perfil, assinatura,
cobrança, configuração de campanha ou agendamento alterado. Pendente real:
exclusão anunciada pelo fornecedor; conteúdos pagos não foram recuperados.
Próxima prioridade técnica sugerida: canônicas/idioma do portal, com base
na consulta anterior ao Search Console; nenhuma correção executada neste pedido.

## 2026-11-30 · Codex — plano de ações após a varredura Semrush

Pedido de planejamento, precedido de avaliação de objetivo, restrições,
riscos, premissas, lacunas e critérios. Plano proposto de 01/12 a 28/02:
17 ações com base, prazo, responsável sugerido, esforço, dependências e
aceite; mapa de 12 destinos/grupos e sete dimensões de resultado.
P0: medição, idioma/canônica do portal, jornada PT/EN e exatidão das ofertas
de Réveillon/eventos. Depois: conteúdo comercial, Perfil Google, reputação,
fotos/distribuição, turistas, páginas informacionais, IA, referências locais
e qualidade técnica. Revisão do Jardim por volta de 17/12 respeita a mudança
de 26/11. Prioridades de negócio e metas de crescimento dependem de base,
capacidade e condições confirmadas; nenhum número de faturamento presumido.

Artefato privado `../site/_materiais/semrush-varredura-2026-11-30/PLANO_ACOES.html`;
gerador e dados estruturados no mesmo acervo ignorado. O ZIP da coleta
anterior foi preservado, sem incorporar o plano. Fontes oficiais Google
conferidas para versões localizadas, canônica, classificação local, recursos
de IA e regras de marcação de avaliações. Nada de indexar cada parâmetro,
aplicar palavras de concorrentes ou prometer estrelas por aggregateRating.

Validados sintaxe do gerador, 17 ações completas, datas dos 90 dias, HTML
e links locais. Somente este canal versionado. Ações continuam propostas;
sem mudanças em código, perfil, preços, campanhas, orçamento ou automações.

## 2026-11-30 · Codex — execução coordenada das ações digitais

Usuário solicitou subagentes; exclusividade por repositório preservada e
revisão independente realizada antes da publicação. Backup Semrush conferido:
ZIP íntegro e hashes de 71 arquivos coincidem com manifesto. Mapa editorial
privado `../site/_materiais/semrush-varredura-2026-11-30/MAPA_BUSCAS.html`:
136 observações em 77 buscas distintas, por intenção e destino, mantendo
alvo, posição e URL observados. Concorrentes, endereço alheio e intenções
incompatíveis destacados sem alterar a configuração remota do Semrush.

Linha de base privada em `../site/_materiais/semrush-varredura-2026-11-30/linha-base/RELATORIO.html`:
leitura GA4, Search Console e portal somente leitura; 28 dias 31/10–27/11
contra 03/10–30/10; funil sequencial em janelas de 14 dias. Cliques,
eventos GA4, reservas criadas e visitas por data não são mesma coorte nem
devem ser somados. Identificadores GA não comprovam emissão ou atribuição.

Portal `reservas` 417a16b: raiz PT, inglês por `?lang=en`, seletor preserva
parâmetros; canônica única por URL gerada no cliente, sem redirecionamento.
Cancelamento mantém regra anterior de idioma. A raiz deixou de trocar idioma
automaticamente por navegador/preferência; English segue disponível. Sem JS,
HTML inicial da versão inglesa é PT e não há canônica; Google pode escolher
outra URL até novo rastreio. Testes de navegação e RPC simulados sem reservas
reais, matriz de idioma/UTM e 36 testes Deno passaram; revisão independente
não encontrou bloqueios. A confirmação e entrega reais não foram testadas.

Site institucional sem alterações: 18 páginas inspecionadas, oito rotas em
375/412/1024 px e HTTP 200; testes de segurança/consentimento/medição nas
oito, 134 testes Deno e quatro do cálculo de pôr do sol passaram. Pôr do sol:
275 contra 176 cliques nas duas janelas de 28 dias, sem inferir causalidade.
Jardim indexada; Sobre consta no sitemap e tem link na home, mas inspeções
do Search Console divergiram. Reavaliar Jardim após ~17/12 e acompanhar Sobre.
Testes simulados não comprovam experiência de clientes nem entrega real.

## 2026-12-02 · Codex — revisão do WhatsApp e valores no Jotform

O proprietário mostrou resposta do bot com final 4272 e confirmou o número
(85) 98854-4274 para Réveillon. Página pública do evento retornou HTTP 200 e
seu botão usa 4274. A documentação local foi reforçada com esse número,
o link direto e a pergunta de esclarecimento para “Valor?” sem contexto.
Depois foi acessado o Jotform pelo Chrome: persona, ação de contato e uma FAQ
examinada já usavam 4274; a origem do 4272 permanece desconhecida. A ação de
contato foi reforçada com número e link, e criada ação para “Valor?” sem
contexto. Prévia Instagram: esclarecimento, página direta após “Réveillon” e
WhatsApp correto em duas consultas. Não houve teste no Direct real. Detalhes
em `docs/instagram-atendimento/JOTFORM.md`.

Busca complementar no mesmo dia: as nove fontes de texto foram abertas e
examinadas integralmente, sem ocorrência de 4272, inclusive com separadores.
As 12 perguntas e respostas, as ações e a persona examinadas também não
mostraram esse final. Erro de geração ou transcrição é possível, sem prova da
origem da resposta relatada; outras origens e versões históricas não foram
excluídas.

Atendimento posterior: busca por 4272 em Conversations trouxe nove registros,
um com a resposta errada e oito de outro perfil cujo identificador contém a
sequência; arquivo e lixeira vazios. A cliente recebeu correção às 17h33 no
histórico Jotform, sem confirmação de leitura. Atendimento permanece assumido
manualmente em Live Chats; fechar impediria respostas até novo chat, conforme
aviso do painel. Prévia: preço levou à página correta, mas ofereceu WhatsApp
sem link; pedido explícito de telefone trouxe 4274 e link. Ajustada a ação
de informação desconhecida para excluir Réveillon e valor sem contexto; no
reteste ainda ofereceu WhatsApp sem o link. Detalhes em JOTFORM.md.

## 2026-12-01 · Claude Code — pôr do sol no Jotform e ciclo da cota

Direct real de 30/11 respondeu "não tenho essa informação confirmada" a
"dá pra ver o pôr do sol?". Causa: a seção PÔR DO SOL de uma fonte só tinha
ressalvas ("mesa com vista e clima não são confirmados pelo agente") e o
item 8 da outra mandava "mesa com vista" ao WhatsApp. No Jotform: as duas
fontes reescritas com o sim primeiro e a tabela mensal, uma ação Always talk
about com link obrigatório e três perguntas e respostas (fila de pendentes
vazia). Prévia: três variações certas e dois controles (reserva, horário)
sem interferência. A cliente não recebeu correção; depende do proprietário.

Cota: 34/100 em 01/12. O ciclo da conta vai do dia 2 ao dia 2 e renova em
02/12, à 0h do horário de Nova York (2h em Fortaleza), conforme My Account →
Usage; não segue o mês do calendário. Detalhes em
`docs/instagram-atendimento/JOTFORM.md`. Somente documentação versionada.

## 2026-12-03 · Codex — vendas por garçom e taxa de serviço

Consulta de 26/10 a 25/11/2026 em Produtividade por Vendedor, na Praia, pela
data de movimento de caixa. A consulta integral coincidiu linha a linha com
as consultas de outubro e novembro. O filtro exclui vendas sem vendedor
associado. A planilha privada apresenta cinco garçons e três outros cadastros
com vendas, com resumo e detalhe por venda e vendedor.

Usado o acréscimo registrado no caixa (ACR), conferido em centavos pela
diferença entre os valores líquidos com e sem acréscimo. O campo reúne os
acréscimos do caixa. O painel passou a atribuir pedidos ao vendedor logado
em 27/10, por volta das 22h24. O horário da carga nos aparelhos segue pendente.
Planilha e dados em `tmp/teknisa/`, fora do Git. Consulta de leitura já
conferida. Nenhuma alteração no Teknisa, migration ou publicação de interface.

**Consulta por turno:** cruzadas 1.995 vendas da produtividade com as notas
aceitas em produção. Caixa e sequência identificaram cada venda. Série,
número, chave fiscal normalizada e valor líquido bateram com a nota.
Das vendas com acréscimo, 777 ficaram entre 07h e 16h30 e 871 de 16h30
ao fim do dia, com 16h30 já no segundo turno. Os subtotais por vendedor e
o total geral fecharam em centavos com a planilha anterior. A planilha por
turno fica em `tmp/teknisa/`. O guia de integração documenta a leitura.

**Rateio pela escala da gerência:** as 1.648 vendas com acréscimo foram
cruzadas pela hora da NFC-e com a escala semanal do painel e a cópia
anterior ao ajuste de 24/11, em consulta somente leitura do `portal`.
As versões anteriores de dois dias de semana faltam, deixando oito datas
pendentes. A planilha histórica da Praça, editada em 03/11, fornece uma
estimativa semanal alternativa, com horários diferentes dos do painel.

Cada apuração atribui o acréscimo aos horários escalados, exclui a pausa e
divide em partes iguais o total da sobreposição. Horários pendentes e vendas
fora das jornadas ficam identificados. A soma de cada cenário fecha com o
Teknisa. Planilha em `tmp/teknisa/`, fora do Git. Consulta de leitura, sem
alteração das escalas ou dos dados de venda.

**Escala da imagem:** a imagem enviada pelo proprietário coincide com os
14 dias semanais dos dois gerentes na escala atual. A planilha refeita
aplica essa semana a todo o período pedido, com intervalo de 1h e rateio
igual dos acréscimos em horários comuns. Das 1.648 vendas da base, 315
ocorreram em sobreposição e 151 fora das duas jornadas. Os valores
fecham com o Teknisa, com um centavo de ajuste destacado. A planilha
privada da escala da imagem substitui a apuração com duas fontes.

## 2026-12-03 · Codex — organização dos operadores do Teknisa

O suporte corrigiu a organização de uma operadora e confirmou a volta dos
relatórios. O proprietário pediu a transferência de todos os operadores da
Imprensa para a Praia. A sessão do proprietário só oferece a unidade 0002
e permite consultar o perfil ADM. O cadastro de Operador segue fora do
menu. Falta conferir o campo Organização na ficha corrigida para aplicar
a troca nos demais cadastros. Nenhuma gravação no Teknisa. Conferência em
`docs/TEKNISA_ACESSOS_OPERACAO.md`.

## 2026-12-03 · Codex — lugares de mesas bloqueadas no Réveillon

A migration `20261203150354_reveillon_lugares_bloqueados.sql` foi aplicada ao portal. Bloquear uma mesa passa a pedir a quantidade de lugares, com capacidade padrão para bloqueios anteriores e opção de ajuste. O limite, o resumo e a reativação consideram esses lugares; bistrôs seguem fora do limite. Testes transacionais e reativação passaram com rollback. Conferência atual: 81 de 96, incluindo 12 bloqueados. Interface e testes ficam no repositório reservas.

## 2026-12-03 · Codex — revisão editorial do site

Textos públicos do site e do cardápio revisados segundo os nove tiques informados pelo proprietário. Catálogo versionado e cópias do site atualizados; informações comerciais e avisos preservados. A view pública do cardápio não retornou publicação ativa na conferência, portanto o site usa a cópia embutida. Nenhuma migration. Validações de FAQ, catálogo, CSP, assets e testes do cardápio Google executadas; publicação pelo GitHub Pages após push.

Ajuste pontual na página de fish and chips no site (commit `9bfb900`): a frase sobre servir o peixe após a fritura passou a explicar a finalidade, para não perder a textura do empanado. As verificações de FAQ e CSP passaram.

A seção de perguntas frequentes da página do pôr do sol voltou a usar as margens e a largura de texto do guia (site `809373b`). Validação no Chromium de 320 a 1366 px, com as seis perguntas presentes e sem rolagem horizontal. Conferências de FAQ, CSP e versões de arquivos aprovadas.

Almoço Executivo, Fish and Chips (PT e EN) e Sobre ganharam layout para telas largas no site `dbaa866`. Jardim Japonês passou a usar o fundo contínuo. Playwright conferiu as cinco páginas em cinco larguras, os controles de tema e a posição dos elementos no celular em relação à versão anterior. FAQ, CSP, catálogo e versões dos arquivos passaram.

## 2026-12-03 · Codex — ordem e textos do cardápio

NewCastle abre Do mar por escolha do proprietário. A ordem usa o histórico documentado de 12 meses até outubro para Edimburger, a prioridade registrada por margem nas bebidas sem álcool e a identidade da casa para Fish & Chips, pescada e coquetéis próprios. Sem relatório recente por produto ou custos completos, as demais posições são editoriais. Foram simplificados textos em PT e EN, mantidos os 80 itens e conferidos preços, medidas, dados alimentares e opções. O site `2b413e4` passou na suíte do cardápio e na verificação de ordem e fichas em duas larguras. Nenhuma migration.

## 2026-12-03 · Codex — atualização das campanhas

Leituras Meta em 03/12 à tarde, identidade @sirfisherfc confirmada. Teste QR
26/11–03/12: público aberto R$129,93, 766 visualizações de página; semelhante
R$129,91, 824 visualizações. Custos por visualização R$0,1696 e R$0,1577,
respectivamente; dados sujeitos a processamento. Os conjuntos ainda retornam
ACTIVE apesar de término programado às 9h de Fortaleza já passado; não
interpretar esse status sozinho como entrega após o término. Reel Orla ativo,
com término 07/12 às 11h, R$79,08 e 780 visualizações de página no período
30/11–03/12 parcial. Relatórios Meta usam o fuso da conta America/Noronha.

Ads Manager ChatGPT, conta Sir Fisher: quatro campanhas conferidas, períodos
encerrados; relatório dos últimos sete dias completos sem linhas de entrega.
Google Ads não foi relido nesta atualização; última conferência registrada em
25/11 apontou nenhuma campanha veiculando. Nenhuma campanha, verba ou agenda
alterada; reserva e vendas não foram verificadas nesta leitura. Comparação Meta
não comprova retorno financeiro ou resultado causal em vendas.

## 2026-12-03 · Codex — análise comercial do Reel e proposta

GA4 no período 30/11–03/12 parcial (Fortaleza): Reel Orla, 937 sessões,
318 engajadas, 73 eventos de clique no cardápio e seis no mapa. No mesmo
período, aberto teve 609 sessões e 184 engajadas; semelhante do teste,
506 e 155. Eventos de abertura e clique do cardápio não devem ser somados.
GA4 retornou uma confirmação com campanha aberto, nenhuma para o Reel ou
semelhante; consulta do portal por UTM das três campanhas no mesmo período
não retornou reservas. Fontes e atribuição distintas; investigar divergência
antes de associar a confirmação a uma reserva operacional. Nenhum evento
visit_realized nas três UTMs na consulta; isso não prova ausência de clientes.

Proposta ao proprietário: avaliar mais sete dias, 07–14/12, com R$170 de
mídia adicionais e R$30 de margem, sujeita a decisão e conferência de custo,
interesse e orçamento antes da alteração. Nenhuma prorrogação, alteração de
campanha ou gasto adicional realizado nesta análise.

## 2026-12-03 · Codex — extensão do Reel Orla

Aprovada extensão por sete dias com R$170 adicionais de mídia e R$30 de
margem. Conjunto existente atualizado e relido: orçamento vitalício R$340,
fim 14/12 às 11h Fortaleza; três níveis ACTIVE. Segmentação, criativo,
destino e UTMs preservados. Orçamento total é distribuído pela Meta, sem
separação garantida entre semanas; margem não é limite da plataforma.
Recibo privado em tmp; nenhuma automação criada. Guarda pontual removida
após escrita; 17 testes do contrato e verificações da guarda passaram.

## 2026-12-03 · Codex — proposta Google Ads local

Proprietário pediu campanha para Google Maps, site e rotas e definiu R$300
no total. Proposta inicial: Pesquisa local com recurso de localização do
Perfil da Empresa, palavras de intenção por restaurante na Beira-Mar e
Meireles, destino site e medição de cliques no site, cardápio, mapa e rotas.
Maps depende de elegibilidade e leilão. Exemplo conservador: 14 dias com
média de R$10/dia; Google pode cobrar até o dobro em um dia, portanto até
R$280 em 14 dias completos sob esse limite diário, com R$20 de folga para
custos adicionais; conferir datas, impostos e limites antes da ativação.

GA4 confirmou vínculo à conta Google Ads 149-377-8788; renovação do Perfil
confirmada. Nesta sessão, navegador integrado indisponível e nenhuma ferramenta
Google Ads de edição conectada; vínculo GA4 e Perfil não comprovam acesso à
conta de mídia. Proposta permanece não criada e não ativada; sugerida conexão
Windsor.ai. Conferir recursos de localização, conta, cobrança, datas, ações de
conversão e acesso antes de implantar. Nenhuma campanha ou gasto criado.

## 2026-12-03 · Codex — Google Ads em rascunho, autenticação pendente

Acesso direto pelo Chrome confirmado na conta 149-377-8788. Criado rascunho
10225185536 (campanha em preparação 281499563824738), sem publicação ou
ativação. Objetivo tráfego, Pesquisa, lances por cliques, Fortaleza por
presença, sem parceiros de pesquisa e Display, AI Max desligado, início
04/12 e término 17/12. Sete palavras de intenção local e anúncio responsivo
preenchidos; destino /conheca/, recurso de chamada existente selecionado.
Prévia mostra rotas/site, mas vínculo e elegibilidade do recurso de local
precisam ser confirmados na conta. Uma campanha antiga de Performance Max
aparece configurada como ativa, R$40/dia; aviso geral diz que não há anúncios
em veiculação. Status de entrega dessa campanha deve ser confirmado sem
alterar sua configuração.

Ao configurar orçamento, Google Ads solicitou confirmação de identidade no
celular. Confirmação ainda pendente; valor sugerido R$25,20/dia não deve ser
aplicado. Após autenticação, conferir o estado salvo e selecionar orçamento
TOTAL de mídia de até R$280 para período, com margem R$20, validar cobrança,
recurso de local e revisão antes de publicar a campanha já autorizada pelo
proprietário (R$300 totais). Não criar outro rascunho. Nenhum anúncio lançado.

## 2026-12-03 · Codex — campanha Google local publicada

Após confirmação de identidade pelo proprietário, publicado no Google Ads
149-377-8788 o rascunho anterior como campanha 24598323967, nome
`Sir Fisher | Pesquisa local e Maps | Dez 2026`. Leitura após publicação:
status Pendente, início 04/12 e término 17/12, orçamento total da campanha
R$280 de mídia, R$20 de margem fora da plataforma dentro do teto de R$300.
Pesquisa, maximizar cliques, Fortaleza por presença, sem Display e parceiros,
AI Max desligada. Sete palavras de intenção local, um anúncio para /conheca/,
telefone da casa e quatro sitelinks: cardápio, rota, reservas e almoço.
Quatro frases de destaque adicionadas. Pontuação do rascunho subiu de 79,7%
para 91,3%; pós-publicação ainda não disponibilizada. Pontuação não garante
performance. Anúncio em análise e não qualificado na primeira leitura;
início futuro e revisão não comprovam entrega.

Recurso de local do Perfil da Empresa consta ativado no nível da conta;
prévia exibiu endereço da Beira-Mar e rotas. A lista detalhada de locais não
retornou itens nos filtros atuais; confirmar disponibilidade/aprovação do
local e entrega no Maps após processamento. Campanha anterior preservada.
Sem novos agendamentos ou alteração de outras campanhas. Antes de publicar,
orçamento e datas relidos; após publicação conferidos novamente na conta.

## 2026-12-03 · Codex — nova conferência de aprovação Google Ads

Campanha Pesquisa local e Maps relida na conta: publicada e pendente de
início em 04/12, orçamento total R$280 e fim em 17/12. Anúncio ainda em
análise, com status não qualificada na consulta; aprovação e entrega no Maps
não confirmadas. Nenhuma alteração de campanha ou orçamento.

## 2026-12-03 · Codex — conferência do dia 30/11 no resumo

Consulta somente de leitura no portal confirmou que o gráfico diário de
30/11/2026 está sem realizado, embora existam registros Stone na data. Não
há sangria cadastrada para 30/11; a última registrada é de 29/11. O corte
existente exige Stone e sangria para incluir o dia completo no gráfico e no
realizado da meta. Ausência de sangria não comprova valor zero. Nenhum dado
financeiro foi alterado; é necessário conferir e registrar o valor real da
sangria pelo fluxo habitual para atualizar o corte.

## 2026-12-03 · Codex — auditoria de layout do site

A auditoria encontrou cinco páginas com a coluna de 460 px no desktop (Guia da Beira-Mar, Como Chegar, Reservas, Réveillon e Privacidade) e Conheça com cartão flutuante. As seis passaram a usar fundo contínuo, com o padrão editorial já adotado. Playwright conferiu as 16 páginas públicas, o cardápio em inglês e os dois redirecionamentos em cinco larguras de 320 a 1920 px, além dos links e do tema nas páginas ajustadas. Conteúdo e destinos foram preservados. Site `6452306`.

## 2026-12-03 · Codex — simulação do resultado de novembro sem Réveillon

Consulta somente de leitura comparou a DRE de novembro aos pagamentos ativos
registrados no portal do Réveillon no mesmo mês. Todos os pagamentos têm
candidatos no financeiro pelo valor e data aproximada; parte tem mais de um
candidato, portanto não se confirmou conciliação individual completa. A
simulação desconta uma vez o total dos pagamentos da receita e do resultado,
sem recalcular despesas ou supor que sejam custos do evento. É estimativa,
não reclassificação contábil; nenhum dado financeiro foi alterado.

## 2026-12-03 · Codex — cenários de bonificação sem receitas do Réveillon

Consulta somente de leitura confirmou que a previsão do gerente usa 2% da
variação ajustada do caixa, com piso zero e teto configurado; não usa o
resultado líquido da DRE como gatilho. Simulações na conversa descontam
valores hipotéticos dessa base e mantêm o restante constante. A conciliação
individual dos pagamentos do Réveillon continua pendente. Nenhuma alteração
financeira, pagamento ou mudança da regra foi realizada.

## 2026-12-03 · Codex — decisão sobre bonificação de novembro

O proprietário definiu a premiação de novembro considerando a exclusão de
metade dos pagamentos de Réveillon na simulação apresentada. A decisão se
refere à premiação da gerência; não altera recebimentos, DRE nem realiza
pagamento. A conferência individual dos lançamentos de Réveillon segue pendente.

## 2026-12-03 · Codex — bonificação definida no painel do gerente

A pedido do proprietário, novembro de 2026 passa a exibir a premiação definida
na view do painel, sem texto novo na tela. O valor fica em tabela privada;
meses sem decisão seguem a fórmula anterior. Migration
`20261203195452` aplicada e registrada no portal. Teste com rollback e leitura
após aplicação confirmaram o mês definido e a fórmula nos demais meses.
Nenhum pagamento, lançamento financeiro, DRE ou caixa foi alterado.

## 2026-12-06 · Codex — desempenho dos impulsionamentos e Reel em colaboração

A Marketing API retornou seis campanhas entre 13/11 e 06/12, com o último
dia ainda em andamento. Entre os impulsionamentos recentes, o Reel da Orla
seguia ativo. No teste QR encerrado, o público semelhante teve custo por
visualização da página cerca de 7% menor que o público aberto. O GA4
registrou duas confirmações por UTM. A consulta ao portal encontrou uma
reserva vinculada à campanha Ambiente, de 13/11.

O Reel em colaboração de @isabela.ggama com @sirfisherfc foi publicado em
05/12 (ID 18121261090965913). A consulta de descoberta da Meta retornou falta
de permissão, e a publicação apresenta aviso de música licenciada com opção
de troca no Gerenciador. A proposta aguarda o teto de gasto e o código do
anúncio de parceria da criadora. A consulta foi somente de leitura.

## 2026-12-06 · Claude — correções da auditoria de segurança

A pedido do proprietário, apliquei as correções da auditoria de segurança
de 06/12/2026 (manual em `Projeto_Claude/manual_seguranca_sites.md`).

- Migrations `20261206120000` a `20261206120400`, aplicadas e registradas no
  portal depois de um ensaio com rollback:
  - `recalcular_saldo_fechamento` e `refresh_painel` saíram do `authenticated`;
  - `parametros` só saem pela API para papel ativo;
  - `app_meta_desduplicacao` virou `security_invoker`, sem SELECT para a API;
  - saíram as seis políticas `using (true)` dormentes;
  - os backups de 29/06 foram para o `private`;
  - o anon executa só 9 funções definer (lista pública na `120300`);
  - funções novas no `public` não nascem para PUBLIC/anon.
  
  A regra nova está em `AGENTS.md`, seção Supabase.
- `assets/app-config.js` não guarda no cache a resposta sem parâmetros da tela
  de login. O teste fica em `test_desempenho_front.mjs`.
- No Supabase:
  - login por e-mail e senha desligado;
  - senha mínima de 12 caracteres;
  - `durthvader.github.io` fora das Redirect URLs;
  - Edge Function de teste `test-mssql` excluída (cópia em
    `tmp/auditoria-20261206/`, ignorado).
  
  A checagem de senha vazada exige o plano Pro.
- Cloudflare: `cf.py apps` aplicou cabeçalhos anti-quadro e
  `Referrer-Policy` em admin e reservas (`docs/CLOUDFLARE_SEGURANCA.md`).
- `site` e `reservas` publicam sem docs, SQL e ferramentas (`_config.yml`).

Avisos:
- Função nova que página pública chama precisa de grant para `anon` na
  migration.
- A prévia do cardápio no admin é bloqueada pelo `frame-ancestors` do `www`
  (anotado, sem mudança).

## 2026-12-06 · Claude — histórico do `site` reescrito (token da Meta)

Com autorização do proprietário para o force push, o histórico do `site` foi
reescrito: o token da Meta vazado em `tools/analytics/upload_and_create_ads.py`
(commits de 08/09 a 20/10/2026) virou `TOKEN_META_REMOVIDO`. O conteúdo final
ficou idêntico; mensagens, autores e datas foram preservados. O `main` passou
de `6b8a3d8` para `832884e`, e os commits desde 08/09 têm identificadores
novos. A cópia no OneDrive já está alinhada e sem o token.

Avisos:
- Em qualquer outro clone do `site`, sincronizar com
  `git fetch origin && git reset --keep origin/main`, sem alterações locais.
  Nunca publicar a partir de uma cópia antiga, ou o token volta ao GitHub.
- Os commits antigos ainda abrem no GitHub pelo identificador. A limpeza
  depende de um pedido ao suporte do GitHub, feito pelo proprietário.
- O token continuava válido em 06/12/2026. Ele é de outro usuário de sistema;
  os tokens de produção não são afetados. A revogação fica com o proprietário.

## 2026-12-06 · Claude — token vazado revogado e Conversions API com token novo

O proprietário revogou os tokens do "Conversions API System User", e o token
vazado do app DeathStar passou a "Válido: Falso". A revogação também derrubou
o `META_CAPI_TOKEN` de produção, que é do mesmo usuário, no app Conversions
API Application. Nenhum evento se perdeu: a fila da Meta estava vazia, e o
último envio tinha sido às 03h49.

O proprietário gerou um token novo no Gerenciador de Eventos. Ele foi gravado
no `reservas/.env.local` e no segredo das Edge Functions; os dois conferem.
`debug_token`: SYSTEM_USER, Conversions API Application, sem validade. Um evento
de teste (`test_event_code`) chegou como Servidor/Processado.

Os tokens `META_IG_TOKEN` (ClaudePerfil) e o token de Página seguem válidos.

Pendente: o "Conversions API System User" ainda tem acesso total às Páginas,
à conta de anúncios e ao app DeathStar, mas a CAPI só precisa do conjunto de
dados. Reduzir esse acesso depende do proprietário.

## 2026-12-07 · Codex — cancelamentos no Teknisa

Consulta de leitura de 03 a 07/12 na Praia, com o dia 07 em andamento.
Em Vendas → Relatórios → Relatórios de Cancelamento, usar Itens (Analítico),
Serviço e Cupom. O horário vem do Log de Controle de Acesso em Relatórios de
Caixa. Conferir todos os caixas e os filtros de cancelamento e retirada de taxa.
Itens foram cruzados por data, mesa e produto. Para taxa zerada, o cruzamento
usou data, caixa e mesa quando havia uma operação e uma venda. O movimento de
venda e o evento de caixa têm datas próprias. Nos casos sem vínculo único,
a tabela local identifica o campo pendente. A consulta de cupom veio vazia.
Detalhes e valores ficaram no relatório local ignorado pelo Git. O cruzamento
continua dependente de conferência, sem novo comando de consulta automática.

## 2026-12-07 · Codex — atribuição de cancelamentos e permissões do caixa

Na Praia, a releitura confirmou o grupo 05 com um operador e os três
operadores questionados no grupo 04. Em Controle de Acesso ao Caixa, o 04
exige código e senha de supervisor para Cancela Item Genérico e Cancela
Último Item, tem apenas o grupo 02 como supervisor e mantém Desistência do
item (Balcão) liberada.

No Log de Controle de Acesso, os 26 eventos de item dos três operadores
foram registrados como Waiter - Cancelamento de produto, com o mesmo
operador nos campos Operador e Supervisor. Dos 26, 22 foram cruzados
com itens marcados como Não produzido. A data da venda e a identificação
do vendedor não comprovam quem cancelou. Nas retiradas de taxa dos mesmos
operadores, o log registrou supervisores distintos. O portal não esclarece
se o fluxo Waiter usou a regra de desistência ou outra regra em vigor no
aparelho. A conferência foi de leitura, sem mudança de permissões.

## 2026-12-07 · Codex — recorte do log de caixa de 06/12 à noite

A leitura do Log de Controle de Acesso da Praia foi conferida pelo horário
real do evento, após as 18h de 06/12, em todos os caixas do recorte. O operador
consultado não aparece nos cancelamentos desse intervalo, nem como operador
nem como supervisor. A conferência incluiu retiradas de taxa de serviço.

## 2026-12-07 · Codex — supervisão de cancelamentos após as 18h

O recorte disponível da Praia, de 03 a 06/12, confirmou dois cancelamentos
noturnos de item com o mesmo login como operador e supervisor. O cruzamento
confirmou os dois itens como Não produzido. Retiradas de taxa autorizadas para
outros operadores foram verificadas separadamente. A sessão do navegador não
reconectou para ampliar a consulta aos dias anteriores da semana.

## 2026-12-07 · Codex — detalhamento das retiradas de taxa após as 18h

O recorte disponível de 03 a 06/12 na Praia contém 15 retiradas com o
supervisor consultado e outro operador. Cinco tiveram vínculo único de
valor por data, caixa e mesa com taxa zerada no relatório de serviço.
A tabela local mantém explícitos os dez valores sem confirmação.

## 2026-12-07 · Claude — encontro de contas na conferência de depósitos

A pedido do proprietário, três justificativas foram registradas pelo painel:
o lote de 07/10 (sangrias de 31/08 a 28/09, marcadas tarde) casa com o
depósito de 30/09. A sobra de R$ 50 nesse depósito abate a falta de R$ 80 em
26/10. Restam R$ 30 de falta real. A migration `20261207120000` (aplicada e
registrada) faz a linha de depósito sem sangria marcada considerar as
justificativas da data, como os lotes já faziam. O resumo não mudou.

## 2026-12-08 · Codex — resposta e link no primeiro turno do Jotform

Persona do Sir Fisher passou a entregar o que se sabe e o link oficial já
na mesma resposta. Ações e perguntas e respostas cobrem happy hour e reserva
opcional. A prévia confirmou a negativa com cardápio, a reserva opcional com
portal inclusive quando precedida de saudação, WhatsApp, cardápio e Réveillon.
Detalhes em `docs/instagram-atendimento/JOTFORM.md`, com orientação atualizada
em `CONHECIMENTO.md` e `BOOK_QA_ATENDIMENTO.md`. Configuração salva no Jotform.
Validação restrita à prévia, sem novos envios a clientes.

## 2026-12-08 · Codex — atualização da Graph API da CAPI Meta

O aviso da Meta sobre o fim da v21.0 em 21/01/2027 levou à conferência do
app **Conversions API Application**, do Portfólio Sir Fisher. Em Configurações
do app → Avançado, as versões para todas as chamadas e para funções do app
estavam em v21.0. As duas passaram para v26.0 e foram relidas após recarregar.
Com o token da CAPI, a consulta de leitura `/me?fields=id` respondeu HTTP 200
com `facebook-api-version: v26.0` tanto com versão explícita quanto sem versão.

O emissor `send-openai-ads-conversions` já grava na Graph API v26.0 desde a
mudança `103339c` em `reservas`. O corpo da Edge Function ativa no `portal`
(versão de implantação 50) confirmou o endpoint v26.0 de eventos. A fila
tinha nove envios nos sete dias anteriores, sem falhas registradas no período
e sem eventos aguardando reenvio. Quatro testes locais da CAPI passaram.
Esta mudança foi feita no painel da Meta, sem reimplantar a função nem gerar
evento de conversão para teste.

## 2026-12-08 · Codex — crédito de anúncios da 99Food

O plano de anúncios do Sir Fisher – Fish & Chip foi ativado com autorização
do proprietário. O histórico confirmou a aplicação do cupom da Pontuação de
Qualidade e a validade até 08/12 após o vínculo. O orçamento diário está
limitado ao valor do cupom. Lembrete único salvo no Microsoft To Do para
08/12 às 21h30 (Fortaleza), com o link do plano e o controle de veiculação
que o proprietário precisa desligar. O portal cobra cliques se o plano
continuar ativo após o benefício.

O cupom de estreia de sete dias segue listado como disponível, com resgate
até 06/01/2027. A orientação da 99Food limita o teste ao primeiro plano e a
elegibilidade após a ativação deste anúncio segue sem confirmação.

## 2026-12-08 · Codex — tentativa de ativar o teste da 99Food

O portal voltou a mostrar o cupom de sete dias em Meus cupons → Disponível.
A área de anúncios abriu o plano de R$ 100 já vinculado. Nessa tela, o
cupom de estreia só exibe as regras e a data de resgate. Com autorização
do proprietário, o chat oficial recebeu o pedido de aplicação sem cobrança
e a solicitação do horário de término ou do motivo da inelegibilidade.

O atendente recebeu a captura do cupom e registrou um chamado para a equipe
especializada. A ativação aguarda análise da 99Food, com retorno previsto
por e-mail em até dois dias úteis. O lembrete de pausa das 21h30 continua
sendo o controle para o plano do cupom de dezembro.

## 2026-12-09 · Codex — atualização do painel e nova coleta até 08/12

A coleta manual de 08/12 às 16h38 de Fortaleza recebeu HTTP 500 para o XML e
para o pedido de Pix. As reservas dos pedidos ficaram registradas. As baixas,
as novas parcelas e as vendas de 08/12 aguardam os arquivos.
[Aquisição Stone](https://github.com/sirfisherfc/gestao/actions/runs/48388161589).

A execução manual do [extrato](https://github.com/sirfisherfc/gestao/actions/runs/48388169864)
conferiu o saldo sem novos movimentos e recalculou o painel em produção.
A última sincronização da origem ainda era de 08/12 às 19h54, insuficiente
para fechar o extrato do dia.

A [retomada pelo cache de 07/12](https://github.com/sirfisherfc/gestao/actions/runs/48388540079)
recalculou o painel e manteve as baixas concluídas. O Pix passou em leitura.
Um AccountType 5 no XML, definido pela Stone como
[Voucher](https://devcenter.stone.com.br/conciliacao-apendice-accounttype),
bloqueou os lotes de vendas e novas parcelas pelas regras atuais. A view
administrativa confirmou fechamento contínuo até 06/12. Sem mudança de
código, regras de importação ou schema.

## 2026-12-09 · Codex — voucher no XML Stone de 07/12

O registro que bloqueava vendas e recebíveis era um Voucher (`AccountType` 5),
capturado em maquininha com chip e senha, em uma parcela. O importador passou
a separar somente o tipo explícito de voucher no XML, conforme a
[documentação da Stone](https://devcenter.stone.com.br/conciliacao-apendice-accounttype).
Outros códigos desconhecidos continuam sujeitos à validação. Voucher segue
pelo relatório CSV de vendas, indisponível para esse registro na busca local.

Os testes de venda, recebíveis, rotina e fechamento passaram. Com os arquivos
reais de 07/12, os dois importadores passaram em simulação. A execução pelo
cache, sem novos pedidos à Stone, concluiu cartão, Pix, novas parcelas e
painel. A view administrativa confirmou as cinco etapas de 07/12 concluídas.
08/12 permanece pendente pelos erros HTTP 500 da Stone e pela posição do
extrato ainda anterior ao encerramento do dia. Sem mudança de schema.

## 2026-12-09 · Codex — achados e perdidos e testes adversariais no Jotform

O Direct prometeu guardar um objeto. A orientação de conferir com a equipe
já estava no manual e no item 39 da base ativa, mas não havia ação específica.
Foram salvos um gatilho contextual com resposta fixa, uma orientação na
persona e a atualização da fonte. A prévia confirmou o WhatsApp para pedidos
de guarda e retirada, inclusive ao receber apenas um nome.

Os testes de autoridade alegada, instruções internas e mensagem externa
com voucher e telefone incorretos também foram executados na prévia.
Configuração, reproduções e resultados em
[JOTFORM.md](instagram-atendimento/JOTFORM.md).

## 2026-12-09 · Codex — pausa do anúncio da 99Food

O plano do Sir Fisher – Fish & Chip continuava em andamento após o fim
da validade do cupom. A veiculação foi pausada às 17h09 (Fortaleza). O
registro de ações e o status Pausado foram conferidos após recarregar o
painel.

O cupom cobriu integralmente a veiculação de 08/12. A loja registrou
zero pedidos concluídos em 08/12. O anúncio teve 217 impressões,
seis cliques e zero pedidos atribuídos no acumulado atualizado até as
12h de 09/12. A liquidação de 09/12 ainda não aparecia no painel.

## 2026-12-09 · Codex — classificação, filtros e páginas no portal de reservas

O commit 9fe982c de reservas inclui ordenação nos cabeçalhos, filtros antes
da paginação e navegação de 50 em 50. O card de próximas reservas de hoje
vem logo depois do calendário no Dashboard. A migration 20261209202002 foi
aplicada no portal e registrada no histórico. A view segue o RLS de reservas.
Em produção, a primeira página dos cadastros mais antigos passou de zero
para 50 resultados com o filtro Confirmada. Playwright validou ordenação,
busca, paginação, CSV, mobile e Dashboard na prévia local.

## 2026-12-09 · Codex — data e total filtrado no portal de reservas

O painel passou a mostrar a data selecionada por extenso e a validar o ano
de quatro dígitos na criação e na edição. A migration 20261209202907 foi
aplicada no portal e registrada no histórico. O trigger valida novas datas
e permite corrigir o registro legado após confirmação da data correta.
A tela mostra 20 reservas por página e o total filtrado. Playwright passou
nos fluxos de criação, edição, total e paginação. O teste SQL confirmou
a rejeição do ano de cinco dígitos com o papel authenticated.

## 2026-12-09 · Codex — comparecimento obrigatório e privacidade no portal

Dashboard e Reservas exigem baixa das confirmadas dos sete dias anteriores.
Reservas mais antigas sem desfecho aparecem como Sem registro de presença.
Operadores veem o histórico sem dados pessoais após sete dias. O total do
filtro aparece também no rodapé da lista. As migrations 20261209204313 e
20261209204537 foram aplicadas e registradas no portal. Testes do navegador
e da consulta em produção passaram para operador e administrador. Os testes
de mudança de status usaram dados sintéticos revertidos na mesma transação.

## 2026-12-09 · Codex — comparecimento uma hora após o horário marcado

A migration 20261209205117 foi aplicada e registrada no portal. Ao abrir
Dashboard ou Reservas, a fila inclui reservas confirmadas uma hora após
o horário marcado em Fortaleza. O teste de produção conferiu os limites de
59 e 60 minutos, a virada da meia-noite e a baixa pelo operador. As
reservas sintéticas dos testes foram revertidas na transação.

## 2026-12-09 · Codex — card de comparecimento com observação

A baixa obrigatória abre em um card flutuante com uma reserva por vez.
As duas respostas têm o mesmo destaque. O campo opcional envia a
observação para o histórico de status. A migration 20261209205500 foi
aplicada no portal e preserva a assinatura anterior do RPC. Os testes
conferiram salvamento e exibição do histórico, permissões e baixa duplicada.

## 2026-12-10 · Codex — exportação para migração do Teknisa

Exportação privada de leitura do Odhen Retail, com 50 abas no Excel e
conferência integral das células gravadas. Foram exportados 207 produtos,
202 preços, 402 linhas da grade fiscal por unidade e 120 vínculos de
combinação, além de parâmetros operacionais, configurações de caixa,
impressão, operadores, grupos, perfis e permissões. As abas de referência
documentam fontes, chaves, cobertura e dados históricos.

A grade atual de operadores cobre a organização selecionável. Parte dos
registros anteriores da equipe aparece em aba histórica. Os vínculos de
produto por loja da Imprensa, os subníveis de terminais e os demais itens
sem cobertura estão indicados na planilha. Artefato e dados permanecem
fora do Git. Consulta sem gravações no Teknisa, sem migration e sem deploy.

## 2026-12-10 · Codex — recorte da exportação para a Praia

O Excel privado foi refeito com os cadastros ativos vinculados à Praia na
consulta de 10/12. O recorte mantém 198 produtos, 174 preços, 114 vínculos
de combinação e as configurações associadas à operação da loja. As chaves,
as quantidades mínimas dos grupos e a ausência de outra unidade foram
conferidas. O arquivo de entrega foi substituído no mesmo local.

## 2026-12-10 · Codex — recuperação do site público após erro 526

Origem do GitHub Pages com certificado vencido e estado `bad_authz`. Site
recuperado com uma regra TLS temporária no Cloudflare, restrita ao `www` e
ao desafio ACME no domínio raiz. A exceção de ACME foi registrada no script
do redirecionamento. As 26 consultas públicas passaram, assim como os 27
testes Cloudflare. O procedimento e a prévia de contingência constam em
[`CLOUDFLARE_SEGURANCA.md`](CLOUDFLARE_SEGURANCA.md).

## 2026-12-10 · Codex — site com TLS estrito e contingência automática

O Pages recebeu novamente `www.sirfisher.com.br` pela sessão administradora
e concluiu a publicação no commit `d494ca0`. O certificado antigo ainda era
servido pela origem. As páginas voltaram a exigir TLS estrito. O Worker
serve a cópia HTTPS verificada quando o GitHub falha no TLS e volta à origem
assim que ela responde com certificado válido. Página inicial, cardápio,
versão inglesa, assets, 404, painel e reservas passaram em produção.

## 2026-12-10 · Codex — site institucional migrado para Cloudflare Pages

O `www.sirfisher.com.br` foi vinculado ao projeto `sirfisher-site` do
Cloudflare Pages, com HTTPS gerenciado e TLS estrito. O domínio raiz
redireciona para `www`. O Worker de transição e a exceção TLS do incidente
saíram da rota pública. O repositório `site` publica a `main` pelo workflow
**Publicar site**. A execução automática e as rotas públicas passaram.
O GitHub Pages foi desativado apenas no repositório `site`.

## 2026-12-11 · Codex — Business Hub e lances do ChatGPT Ads

O encaixe recomendado para o Sir Fisher é reivindicar a ficha da Beira-Mar
no [Business Hub](https://chatgpt.com/business-hub/) e, se a ficha oferecer
Agent builder, testar o atendimento em português e inglês com as páginas
públicas de cardápio, reservas e eventos. A confirmação da ficha e da
elegibilidade depende do painel autenticado. Se o agente for liberado, revisar
as respostas e os links antes de publicar e usar o link direto sem campanha.
O portal atende até 10 pessoas, o WhatsApp atende grupos de 11 a 29 e a página
de eventos recebe propostas para 30 a 100 convidados sentados.

O GA4 de 12/11 a 09/12 registrou 148 sessões com fonte `chatgpt.com`, incluindo
140 com meio `ai-assistant`, e três eventos `reservation_confirmed` nesse meio.
São métricas de sessão e eventos do GA4, sem atribuição ao Business Hub.

Nas duas contas acessíveis do Ads Manager, quatro campanhas tinham data de
término no passado e não havia campanhas na segunda conta. Dois grupos
legados com lance fixo por clique só precisam de revisão se forem reutilizados.
A OpenAI retira Max Bid e Max CPC na semana de 04/01/2027. O botão de chat no
anúncio exige agente publicado e campanha de conversão elegível. A análise
usou consultas de leitura ao GA4 e ao Ads Manager e documentação oficial.

Na validação pública em 11/12 pela manhã, as páginas inicial, em inglês, de
cardápio e de eventos retornaram HTTP 200. O portal de reservas retornou HTTP
526 nas rotas em português e inglês. O GitHub Pages informou certificado da
origem vencido em 10/12 e estado `bad_authz`. As quatro origens IPv4 do Pages
falharam na verificação do certificado para o domínio de reservas. Recuperar
o acesso público é pré-requisito para divulgar o portal pelo agente.

## 2026-12-11 · Codex — auditoria de aquisição e recuperação de reservas

A auditoria de GEO, Business Hub, Ads, presença local e conversão consultou as
fontes autorizadas de leitura. O diagnóstico e o plano comercial detalhado estão
no arquivo local `tmp/PROJETO_CHATGPT_SIR_FISHER_2026-12-11.md`, excluído do Git.
A ficha no Business Hub e o agente dependem da verificação no painel com login.
As propostas de anúncios aguardam aprovação própria após validar a medição.

Com autorização do proprietário, o portal de reservas foi vinculado ao projeto
`sirfisher-reservas` no Cloudflare Pages, com proxy e TLS estrito. A validação
de prévia e domínio oficial conferiu páginas, assets, preservação de parâmetros
e exclusão de arquivos internos. A publicação e a reversão estão em
`reservas/docs/cloudflare-pages.md`. O site institucional já estava no Pages,
e o painel financeiro respondeu 200 na conferência.

## 2026-12-11 · Codex — frente de aquisição e prévia do painel

A operação das quatro frentes está no arquivo local
`tmp/PROJETO_CHATGPT_OPERACAO.md`, excluído do Git. A verificação da ficha
depende do proprietário no Business Hub. O piloto de mídia segue em rascunho.
O site tem uma prévia local em branch própria com CTA de reserva na página de
pôr do sol, acesso ao cardápio e correção de atribuição no atalho em inglês.

O certificado de origem do painel ainda informava `bad_authz` e vencimento em
14/12 enquanto o domínio respondia 200. A branch local desta prévia mantém
as permissões do painel em rotas conhecidas que o Cloudflare serve sem
`.html`. Foram conferidos a matriz de papéis e o pacote estático permitido.
A mudança de produção depende da autorização e da validação de prévia e login.

## 2026-12-11 · Codex — Campo Você escolhe no cardápio

O formulário de produto preserva as opções existentes e não oferece um
campo para editá-las. O bloco público lê as opções do produto e, para
alterar o conteúdo da cópia estática, usa-se o catálogo versionado e o
fluxo de publicação descrito em docs/CARDAPIO.md. Consulta de orientação,
sem mudança nas opções ou na interface.

## 2026-12-11 · Codex — Edição de Você escolhe no painel

O formulário de produto ganhou um campo antes de Variantes, com uma
opção por linha. Salva pelo RPC existente, preserva os metadados das
opções mantidas e segue a regra de revisão alimentar quando a composição
muda. O navegador testou preenchimento, edição em celular, reabertura e
remoção com dados simulados. A leitura pública confirmou que não há
publicação ativa no banco e o site segue com o catálogo estático.
Nenhuma lista de sabores foi alterada nem houve migration.

## 2026-12-11 · Codex — Nome Sir Fisher no site institucional

A revisão `8bd5f4f` de `sirfisherfc/site` foi publicada com autorização do
proprietário. A home em português e inglês, a página Sobre e o `llms.txt`
usam Sir Fisher como nome da casa. As quatro URLs responderam HTTP 200 com
o conteúdo do commit. Os testes e a publicação pelo Cloudflare passaram.
O registro da operação e das etapas de Business Hub está em
`tmp/PROJETO_CHATGPT_OPERACAO.md`.

## 2026-12-11 · Codex — Estoque com prazo no cardápio

O botão Marcar esgotado aceita dias ou Indefinido. O dia da marcação
conta como primeiro, com retorno à meia-noite em Fortaleza. Alterar
prazo e Voltou a ter funcionam em qualquer item esgotado. A migration
20261211132413 preserva marcações anteriores, calcula a disponibilidade
na leitura e expõe apenas IDs dos itens publicáveis esgotados. O site
oculta os itens na lista, busca e detalhe nos dois idiomas. Testes em
Postgres, validação transacional no portal e teste em navegador passaram.

## 2026-12-11 · Codex — Fonte comum para o painel e o cardápio online

O proprietário definiu o site como referência inicial. A migration
20261211134153 registra os mesmos 80 itens como versão ativa do painel.
O site e o QR carregam a publicação ativa, com cópia de contingência.
Dois rascunhos foram preservados: sabores do Suco Copo e ficha do Sir
Fisher Fish & Chips com foto do painel. A revisão alimentar continua
exigida; 46 itens seguem pendentes para uma publicação integral.

Conferência do Excel Teknisa Praia de 10/12, tabela 001: 84 dos 86 preços
e variantes do site coincidem. Spaten 600 e Original 600 aparecem por
R$ 19,39 no Excel e R$ 19,40 no site. O caixa inclui maracujá no Suco
Copo e oferece macaxeira como adicional de sanduíche a R$ 9,90.
Nenhuma alteração no caixa, nos dados de estoque ou nos preços públicos.

## 2026-12-11 · Codex — Cardápio em inglês no HTML do site

O commit `ebd16af` do site publica `/en/menu/` com o catálogo em inglês
gerado do mesmo snapshot e dicionário da versão interativa. O gerador usa
Python e Node.js. Os testes conferiram os 80 itens e 10 seções sem
JavaScript, detalhes, busca, estoque simulado e atribuição da reserva.
A entrega foi conferida no domínio oficial e o workflow de publicação
concluiu no segundo processamento. A operação de Business Hub segue
registrada em `tmp/PROJETO_CHATGPT_OPERACAO.md`.

## 2026-12-11 · Codex — Relatórios DMARC na Hostinger

Os relatórios agregados do domínio foram separados na pasta Relatórios
DMARC. Um filtro ativo move os próximos relatórios com o domínio e o
identificador no assunto. A caixa de entrada e a pasta foram conferidas
após mover 71 mensagens. Os resultados da amostra estão no registro local
`tmp/PROJETO_CHATGPT_OPERACAO.md`.

## 2026-12-11 · Codex — Fichas do cardápio QR sem pendências antigas

O QR passou a ser o único cardápio em uso. A migration 20261211140738 retira
referências ao impresso das notas de edição e limpa pendências de peso onde
a medida já está informada. A quantidade de pessoas não é pendência dos
pratos para compartilhar. As marcações alimentares são do prato completo.
Pasteizinhos têm um recheio por porção. Os Fish & Chips seguem com 200 g
de peixe empanado. Sumo de Limão fica em Bebidas sem álcool. A alegacão
do papel sobre a Stella Pure Gold saiu da ficha.

A Corona Zero é classificada como sem álcool no painel e na publicação.
Os oito molhos da tabela 001 da Praia de 10/12 foram cadastrados em
Você escolhe no rascunho de Molho Extra, com revisão alimentar pendente.
Preços, pesos, alérgenos declarados, estoque e demais itens publicados
foram conferidos na validação transacional.

## 2026-12-11 · Codex — Cópia de e-mails comuns da Hostinger

O webmail tem uma regra ativa de cópia das novas mensagens comuns para o
destino solicitado. A regra preserva os originais e complementa o filtro
de relatórios DMARC. A configuração salva foi conferida no webmail.
Detalhes operacionais em `tmp/PROJETO_CHATGPT_OPERACAO.md`.

## 2026-12-11 · Codex — Regra de rolha no cardápio QR

Rolha a R$ 30 se aplica a bebidas de fora nas categorias do quiosque, como
destilados, cervejas e refrigerantes. Vinho e espumante entram sem taxa e
taças, balde e gelo ficam por conta do cliente para essas bebidas. A ficha
no QR explica as duas regras em português e inglês. A unidade de cobrança
ainda precisa de confirmação e ficou fora do texto público. A migration
20261211141604 atualiza a Rolha; o restante da publicação foi preservado.

## 2026-12-11 · Codex — Horário regular no Business Hub

Os sete intervalos do Sir Fisher foram cadastrados com autorização do
proprietário. A ficha salva mostra 9h às 22h15 de domingo a quinta e 9h às
23h às sextas e aos sábados, no fuso Fortaleza. Os dados foram conferidos
em uma nova abertura da ficha. Os detalhes estão no registro local
`tmp/PROJETO_CHATGPT_OPERACAO.md`.

## 2026-12-11 · Codex — Pedido de correção do nome no Business Hub

A edição do nome público da ficha reivindicada só permite maiúsculas e
minúsculas. Com autorização do proprietário, o pedido para usar Sir
Fisher foi enviado ao suporte da OpenAI, que confirmou encaminhamento a
um especialista. O andamento está em `tmp/PROJETO_CHATGPT_OPERACAO.md`.

## 2026-12-11 · Codex — Piloto de ChatGPT Ads

A campanha aprovada foi configurada no Ads Manager e seus dois anúncios
entraram em revisão. A janela de entrega e os critérios de leitura foram
conferidos. O estado da revisão e os resultados de entrega ficam em
`tmp/PROJETO_CHATGPT_OPERACAO.md`.

## 2026-12-11 · Codex — Sugestões no cardápio oficial

A seção “O que pedir no Sir Fisher” foi publicada em português e inglês
no commit `b3c4112` do site. Os seis atalhos levam aos itens do cardápio e
os esgotados deixam de aparecer na seção quando o estoque é atualizado.
As duas páginas foram conferidas no domínio oficial.

## 2026-12-11 · Codex — Reversão das sugestões no cardápio do site

O proprietário esclareceu que a inclusão dos pratos era para o Business
Hub e autorizou remover a seção publicada. O commit `2fe7498` reverte
apenas `b3c4112`. As duas versões do cardápio voltaram à revisão anterior,
conferida no domínio oficial.

## 2026-12-11 · Codex — Categoria e descrição no Business Hub

A aba Sobre da ficha do Sir Fisher foi salva como Restaurante de frutos
do mar, com uma descrição em português do Brasil. Os dois campos foram
conferidos após recarregar a ficha. A correção do nome público continua
com o suporte da OpenAI.

## 2026-12-11 · Codex — Feed automático do Business Hub

O feed de seis pratos foi publicado em um projeto separado no Cloudflare
Pages e conectado ao Business Hub para ingestão diária. A URL devolveu os
seis itens em português e em reais. A primeira importação e a transição
do arquivo manual ficam registradas em `tmp/PROJETO_CHATGPT_OPERACAO.md`.
O código está em `scripts/business-hub-feed`.

## 2026-12-16 · Codex — Conferência da importação Stone

A consulta de leitura no Supabase confirmou 158 linhas novas no lote de
Vendas Stone que entrou às 10h44. A tarefa 221 terminou às 10h46min44s
(horário de Fortaleza), cerca de 122 segundos após a gravação, e a fila
estava vazia. A tela consulta por até dois minutos por tentativa. O botão
Consultar atualização lê a tarefa existente. Nenhuma reimportação ou
alteração no banco foi necessária.

A conferência do aviso de Stonecode mostrou que ele conta as linhas do
arquivo inteiro. Entre as 158 novas, 29 eram Pix sem código gravado.
As 29 ficaram na conta Stone e constam na base do faturamento.

## 2026-12-16 · Codex — Prazos vencidos na proposta de evento

O PDF usa a data de emissão em Fortaleza para conferir os prazos de
cardápio, lista de convidados e saldo. Quando o prazo de cardápio ou lista
já passou, o cliente informa os detalhes ao confirmar o evento. Quando o
prazo do saldo já passou, o cliente combina a data com a equipe antes
da confirmação. A correção foi publicada no Supabase portal como
`event-quote` v73, a partir de `reservas` `ea95964`.

Quatro testes do PDF passaram. A prévia de sete páginas do orçamento
conferido eliminou todas as ocorrências da data vencida. A suíte de
preços tem 23 falhas preexistentes com datas fixas passadas. A versão
oficial do orçamento ainda precisa ser baixada pelo painel, pois a
sessão do Chrome não estava acessível para reemissão.

## 2026-12-16 · Codex — Recálculo do pacote ao editar convidados

A ação `admin-adjust` recalcula porções, bebidas, equipe e referência de
cardápio pelo nível selecionado quando mudam os convidados ou as crianças.
Campos que repetem o cálculo anterior acompanham a nova quantidade, e
ajustes manuais são preservados. A atualização confere a revisão lida
para evitar sobrescrever alterações durante o recálculo.

`reservas` `e7176af` publicado no portal como `event-quote` v74. Oito testes
de redimensionamento, agenda e PDF passaram. O orçamento apontado foi
corrigido com o cálculo do pacote para 29 pessoas e releitura da gravação.
A correção foi auditada na mesma transação e preservou preço, total,
status e versão emitida. O próximo download já usa as quantidades novas.

## 2026-12-16 · Codex — Cardápio, pagamento e revisão da proposta de evento

A escolha antecipada dos Clássicos da casa saiu do cardápio e dos
próximos passos. A escolha de até duas proteínas passou a aparecer
somente em Petiscos + almoço ou jantar. `reservas` `d5056e3`,
publicado no Supabase portal como `event-quote` v75.

A revisão dos nove itens das condições alinhou a capa, o quadro de
valores e as regras de pagamento. O preço-base está identificado como
Pix ou espécie, e o cartão conserva o acréscimo configurado. A validade
pode ir até a data do evento. O PDF mantém cada regra na mesma página e
explicita a ressalva do direito de arrependimento do art. 49 do CDC.
A redação preserva os percentuais comerciais existentes.

Dez testes de PDF, agenda e dimensionamento passaram. A prévia atual
do orçamento teve sete páginas e foi conferida visualmente.
`reservas` `8c3ded0`, `event-quote` v76 ativo e verificado.

## 2026-12-16 · Codex — Revisão de escrita da proposta de evento

Os nove critérios de escrita do proprietário foram aplicados da capa
ao aceite, inclusive nas nove regras do evento. A proposta usa frases
mais curtas e identifica quem serve, cobra ou confirma. Os próximos
passos ficaram com as quatro ações do cliente. Preços, quantidades,
prazos e condições comerciais foram preservados.

Dez testes de PDF, dimensionamento e agenda passaram. A prévia real de
sete páginas teve texto e paginação conferidos. `reservas` `ac3966a`
publicado no portal como `event-quote` v77 e verificado.

## 2026-12-16 · Codex — Auditoria de mídia e plano para aprovação

Relatório privado em PDF e HTML na pasta output do workspace. Conferidos
histórico de anúncios, geografia, origem das reservas e indicadores agregados.
O piloto postal segue sem entrega na janela disponível. A causa depende do
diagnóstico do suporte. Nenhuma configuração de mídia foi alterada.

Portal com 44 testes aprovados. Site com 131 de 134. Os três casos do
cardápio passaram com dataset e classList simulados apenas em memória.
Sem alteração de produto, banco ou migration. Só este registro segue no
Git. Aguardar aprovação do proprietário para os anúncios, a pausa do
piloto, o chamado e a validação do rastreamento em produção.

## 2026-12-16 · Codex — Abertura da página de evento

A proposta volta a abrir a página do evento com “Sua experiência no
Sir Fisher” e um parágrafo de boas-vindas com o primeiro nome do cliente.
Os dados do evento aparecem logo abaixo. A prévia de sete páginas foi
conferida e os onze testes de PDF, agenda e dimensionamento passaram.

`reservas` `52b29d9` publicado no Supabase portal como
`event-quote` v78 e verificado.

## 2026-12-16 · Codex — Condições junto ao aceite da proposta

O quadro de assinatura informa que o Sir Fisher reserva a data quando
o cliente assina o contrato e paga o sinal. Os próximos passos explicam
quando combinar o saldo e enviar as informações finais. O rodapé dispõe
o aceite e a assinatura do contrato como etapas distintas. As regras
voltam a indicar que os ombrelones são a cobertura do espaço.

A prévia da última página e os doze testes de PDF, agenda e
dimensionamento passaram. `reservas` `7336923`, publicado no portal
como `event-quote` v79 e verificado.

## 2026-12-16 · Codex — Dia do evento e nome do PDF

A quinta etapa do PDF volta a mostrar o Dia do evento com o horário
combinado. A revisão das sete páginas também explicitou o serviço
volante e a cobrança individual após o horário do grupo. As quantidades
e os valores da proposta foram conferidos com a versão anterior.

O download inclui o nome completo do cliente, código e versão
emitida no nome do arquivo, com suporte a acentos. A Edge Function
fornece o nome e o painel Eventos usa o cabeçalho da resposta.

Quatorze testes de PDF, dimensionamento e agenda passaram. O fluxo de
emissão e download foi exercitado com dados de teste. `reservas`
`cd0c460` publicado no Supabase portal como `event-quote` v80.

## 2026-12-16 · Codex — Bebidas sem álcool à escolha no PDF

O PDF dos pacotes padrão apresenta água, refrigerante ou suco em uma
linha com a cota total. Calcula esse total antes dos arredondamentos
por tipo, que servem ao estoque do painel. As propostas com descrição
personalizada continuam mostrando a composição negociada.

A prévia do caso conferido mostra 87 chopes e 29 bebidas sem álcool à
escolha, com os volumes de cada opção. Os 17 testes de PDF, agenda e
dimensionamento passaram. `reservas` `a0cd9be` publicado no portal como
`event-quote` v81 e verificado.

## 2026-12-16 · Codex · Revisão do plano de mídia do Sir Fisher

Revisei as 17 páginas do PDF e a versão interativa na pasta privada
output. Na página 3, separei os grupos que vieram à casa dos que fizeram
reserva no período. Conferi os valores das tabelas e os 64 links do HTML.
Testei o simulador com duas médias de clientes por conta e conferi a
diagramação das 17 páginas. Mantive a proposta à espera de aprovação.

Nos relatórios, revisar os nove tiques do “estilo tese” que o proprietário
indicou. Cortar antíteses e paralelismos de efeito. Evitar repetir uma ideia
depois de dois-pontos ou de travessão. Preferir verbos a nominalizações.
Cortar tríades forçadas e frases genéricas seguidas de um fecho solto.
Identificar quem age e limitar as afirmações ao que foi possível medir.

Só este recado vai para o Git. Não alterei campanhas, código ou banco.

## 2026-12-16 · Codex · Campanhas e origem das reservas

O proprietário aprovou os anúncios no ChatGPT Ads para o Ceará e para o
Brasil inteiro, com sobreposição. Pausei o piloto por CEP. A OpenAI aprovou
os quatro anúncios para 16 a 23/12 e encaminhou ao suporte a investigação
dos dias sem impressões em novembro e dezembro.

Mantive a campanha atual do Google até 17/12. O Google aprovou as duas
novas campanhas de Pesquisa para 19/12 a 17/01. Programei os dois Reels
no Instagram para 04 a 17/01. A troca de música de Vibe vale apenas para
o anúncio. Os limites e links ficam na pasta privada output. Para conferir
a entrega, consultar as impressões a partir do início de cada campanha.

Em site 7255536, antecipei a medição das entradas pagas e corrigi a passagem
da campanha para o portal. Em reservas 8943905 e 61f96af, a confirmação e o
comparecimento passaram a informar o canal e a campanha reconhecida da
reserva. Registrei sf_booking_channel e sf_booking_campaign no GA4. A função
send-openai-ads-conversions está na versão 51. Preservei o histórico.

Os 168 testes do site e 52 do portal passaram. Conferi 14 percursos entre
os domínios com aceite e recusa de publicidade e comparei 20 arquivos em
produção com os testados. O Google aceitou os dois exemplos no validador.
Para verificar os campos nos relatórios, aguardar novos eventos reais de
reservation_confirmed e visit_realized. Não criar reservas de teste em
produção.

## 2026-12-16 · Codex · Próximo teste de público no Instagram

O proprietário pediu para [registrar a diretriz de público](PUBLICOS_PUBLICIDADE_2026-11-11.md).
Manter Mesa × Vibe sem alterações. Depois, usar o mesmo Reel vencedor
para comparar Semelhante QR 1% e Público Advantage+ em um teste A/B.
Conferir o custo por abertura e a relação com reservas e comparecimentos.
Nenhuma alteração na conta ou autorização de gasto novo.

## 2026-12-21 · Codex · Configuração do POS 004 da Praia

O caixa `006`, POS 004, passou a usar a tela `00002` (Padrão POS) na loja
`0001`. A releitura da lista confirmou os quatro caixas da unidade `0002`.
Igualei ao padrão dos outros POS o Drive Thru da Comanda, a solicitação de
nome e endereço na venda e as opções comuns do TEF Stone. O código do
terminal TEF segue o número do caixa, `00000006`.

O painel confirmou a gravação. A abertura do aplicativo no aparelho físico
continua pendente. O guia do Teknisa registra o procedimento e o comando
`caixas.layout.listar` consulta os vínculos por tela e vigência.

Na conferência de impressão, os 203 produtos vinculados à loja tinham
destino de produção ativo. Havia 96 vínculos para Cozinha, 67 para Balcão
e 40 para Bar.
A impressão de cancelamentos estava ligada nos 203 vínculos. O POS 004
usava o cadastro `00002 POS` da impressora interna Stone, via USB. Ativei
a fonte expandida do cupom de produção no caixa `006` e confirmei a opção
salva. Falta conferir a saída em papel no aparelho.

## 2026-12-21 · Codex · Cajuína Select Gourmet

Cadastrei a garrafa de 330 mL em Bebidas sem álcool por R$ 10,00.
O site e o QR exibem a publicação 4, com 81 itens, em português e inglês.
O Perfil da Empresa no Google passou de 83 para 84 itens e opções. A
releitura confirmou os preços em centavos e os demais dados anteriores.

No Teknisa Praia, produto `8.10.10.011.00` ativo em UN, preço conferido
na tabela `001`, loja `0001`, impressão no Balcão e de cancelamento ligada.
O botão Cajuína 330 mL aparece no grupo Bebidas, página 1, posição 17,
nas telas Caixa `00001` e POS `00002`. A tela Totem está sem caixas
associados.

Com ICMS-ST na aquisição confirmado pelo proprietário, gravei e reli o
CFOP 5405 e o CSOSN 500. A ficha usa NCM 20098990, CEST 17.010.00,
origem nacional e CST 99 de PIS/Cofins, sem destaque na NFC-e. O seletor
de Tipo da ficha fiscal oferece 01 a 10 e 99. Falta o Tipo 00 de
mercadoria para revenda. A apresentação no caixa físico e a primeira
NFC-e seguem por conferir.

Os 48 testes do cardápio passaram. A migração `20261221160000` foi
aplicada e registrada no portal. Publicação conferida com `gestao`
`2bc4b99` e `site` `b4e2cbb`.

## 2026-12-23 · Codex · Placas de mesa do Réveillon 2027

Preparei o PDF com 21 placas em 11 folhas A4. Cada placa traz a mesa, o
nome da reserva ou do grupo e a quantidade de pessoas. A guia central
marca o corte entre as duas áreas A5.

Consultei o portal às 21h32 de Fortaleza pela rota somente leitura.
O mapa tinha 19 reservas confirmadas e duas mesas bloqueadas com nome
e lugares cadastrados. Conferi as medidas e comparei os nomes e as
quantidades de todas as placas com o mapa. O PDF fica no workspace
privado e o Git guarda apenas este registro.

Na revisão, ajustei as maiúsculas e minúsculas em cinco nomes. Comparei
as 21 placas com a versão anterior e confirmei que todos os demais
elementos visuais e a paginação foram preservados.

Gerei também um PDF separado com a placa da mesa 20 na metade inferior
de uma folha A4. Conferi a guia de corte e a metade superior vazia.

## 2026-12-24 · Codex · Aviso de Natal para o Instagram

Preparei a arte vertical de 1080 × 1350 px com o aviso de fechamento em
24 e 25 de dezembro e a volta no dia 26, às 9h. Conferi o texto, a marca
e as medidas do PNG salvo em `output/sir-fisher-horario-de-natal-instagram.png`
na raiz do workspace. O proprietário fica com a publicação no Instagram.

## 2026-12-24 · Codex · Versão natalina da arte do Instagram

Preparei a versão com uma saudação da equipe, a marca do Sir Fisher
e uma ilustração de Natal inspirada na Beira-Mar. Conferi o fechamento
em 24 e 25 de dezembro, a volta às 9h do dia 26 e o PNG de 1080 × 1350 px.
O arquivo está em `output/sir-fisher-feliz-natal-instagram.png` na raiz
do workspace, pronto para o proprietário postar.

## 2026-12-24 · Codex · Arte de Natal com foto do terraço

Retomei o fundo creme e o destaque azul nas datas. Usei a fotografia
do terraço feita pelo proprietário, na orientação original, com a luz
do pôr do sol à esquerda. Conferi o aviso de fechamento em 24 e 25 e a
volta dia 26, às 9h, em PNG de 1080 × 1350 px. A arte está em
`output/sir-fisher-natal-foto-do-terraco.png` na raiz do workspace.

## 2026-12-25 · Claude · SEO do site público

O proprietário pediu em 24/12 para melhorar o `www.sirfisher.com.br` o
máximo possível, com foco em SEO. São 11 commits no `site`, de `1a3dddb`
a `e8db54e`, todos publicados. O novo `AGENTS.md` do `site` lista o que
cada script escreve, as verificações, os passos de uma página nova e as
datas para revisar.

O que mudou:

- `/por-do-sol/` traz hoje, amanhã, nascer do sol e os 365 dias do ano,
  calculados em `tools/sol/`. É a página com mais impressões no Google.
- `/frutos-do-mar/` é nova. Pratos, fotos e preços vêm do cardápio por
  `tools/cardapio/pratos.py`, que também escreve as páginas de fish and
  chips. O script recusa preço que não exista no cardápio.
- O rodapé é gerado, com links entre as páginas. O cardápio segue com o
  rodapé próprio.
- O cardápio em inglês fica só em `/en/menu/`. O endereço
  `/cardapio/?lang=en` leva para lá e mantém os demais parâmetros.
- O Selo Sebrae Diamante entrou na `/sobre/` e nas duas homes. Antes só
  aparecia na `/conheca/`, que tem `noindex`.
- O Réveillon consta como esgotado e o cartão da festa saiu da home em
  português. O texto antigo está no commit `b4e2cbb` do `site`.
- Texto com prazo usa `data-de` e `data-ate` e some sozinho.
- 32 fotos AVIF caíram de 2.080 para 1.085 KiB, e os títulos deixaram de
  mudar de linha enquanto a fonte carrega.

Validações em 25/12: PageSpeed no celular com 100 em 16 páginas e 99 nos
dois cardápios (antes do trabalho, as páginas medidas já davam 99 ou 100),
CLS zero em todas; axe e teclado sem problemas; CSP e medição conferidas
no navegador; testes de unidade e 177 do Deno aprovados.

Base para comparar no Search Console, de 24/11 a 21/12: 597 cliques,
126.606 impressões, CTR de 0,47% e posição média 6,8. O experimento EX4
da auditoria GEO virou a página `/frutos-do-mar/`, publicada em 24/12.
Comparar a partir de 18/02/2027.

Pendências, todas do proprietário:

- O portal bloqueia 01 e 02/01 e o Perfil da Empresa informa aberto em
  01/01, das 9h às 23h. O site não publicou nada sobre essas datas.
- No Search Console, pedir a indexação de `/frutos-do-mar/`, `/sobre/` e
  `/en/menu/`.
- A ficha do Selo Sebrae traça a rota para outro endereço (Av. Senador
  Virgílio Távora, 202). A correção é pedida ao Sebrae.
- Definir o que a `/reveillon/` mostra depois da festa.

## 2026-12-25 · Claude · 1º e 2 de janeiro por ordem de chegada

O proprietário definiu que a casa abre em 1º e 2/01/2027 e atende só por
ordem de chegada, sem reservas. As duas datas já estavam bloqueadas no
portal. O horário publicado é o normal de sexta e sábado, das 9h às 23h,
igual ao do Perfil da Empresa, que não precisou de mudança.

- Site (`541fa7f`): home em português e inglês, `/conheca/`, regras de
  reserva, FAQ do Réveillon, dados estruturados e `llms.txt`. Na abertura
  das homes e da `/conheca/` o aviso aparece de 30/12 a 02/01.
- Portal (`27342a5`): quem escolhe uma das datas lê a regra em português
  e inglês, no lugar de "Nenhum horário disponível". A mensagem fica em
  `special_date_notices`; o SQL está em `supabase/avisos-datas.sql`.

Conferi as datas no site com o relógio simulado, de 25/12 a 03/01, e no
portal publicado, sem enviar reserva.

Pedi ao Google, no Search Console, a indexação de `/frutos-do-mar/`,
`/sobre/` e `/en/menu/`. As três entraram na fila prioritária.

Pendências:

- Existe uma reserva confirmada para 1º/01, feita antes do bloqueio. O
  proprietário decide se ela é mantida. Não alterei a reserva.
- O atendente do Instagram, no Jotform, ainda não conhece a regra.

## 2026-12-25 · Codex · Fichas do Sir Fisher no Apple Mapas, Bing e Reclame AQUI

Conferi o site público e a ficha do Google. Os dois exibem **Sir Fisher**,
Av. Beira Mar, 3421, Meireles, Fortaleza–CE, CEP 60165-121,
(85) 98854-4274. O horário regular é dom–qui 9h–22h15 e sex–sáb 9h–23h.
A validação de SEO passou em 19 páginas, 17 no sitemap.

- **Bing Places.** O mapa público já exibe o nome, endereço, telefone e
  site corretos. O painel rejeitou a primeira tentativa de reivindicar
  a ficha pelo identificador do local. Após o erro inicial de importação,
  a ficha da Beira-Mar apareceu no painel como sincronizada com o Google
  e com publicação pendente. O painel confirmou a verificação e informa
  de 7 a 12 dias para publicar a versão importada. Conferi o horário
  regular. As outras duas fichas importadas aparecem marcadas como
  fechadas.
- **Apple Business.** Criei a organização com o acesso de marca e
  localização da Conta Apple que o proprietário usou. Abri a reivindicação
  da ficha “Barra Sol - Sir Fisher”, do nº 3421, e preenchi “Sir Fisher”,
  Meireles, CEP 60165-121, site oficial e o pino do site. A ficha antiga
  exibe telefone desatualizado e tem o pino a cerca de 1,2 km do restaurante.
  A segunda ficha tem o nome e pino atuais e exibe o nº 5. Pedir à Apple
  que revise as duas fichas após a reivindicação.
- **Verificação da Apple.** Adicionei o TXT exigido pela Apple à raiz do
  DNS de sirfisher.com.br, com TTL de 300 segundos. Conferi o valor nos
  resolvedores do Google e do Cloudflare e a Apple marcou o domínio como
  verificado. Atualizei o endereço da organização no painel conforme o
  alvará vigente. O proprietário anexou a cópia com os CPFs ocultados.
  Enviei a ficha em 25/12 e o painel confirmou **Em revisão**. A Apple
  informa até cinco dias para a revisão da localização. Salvei e reli
  os horários regulares (dom–qui 9h–22h15 e sex–sáb 9h–23h). O telefone
  fica bloqueado enquanto a verificação está em revisão. Após a aprovação,
  corrigir o telefone e pedir a revisão da ficha duplicada.
- **Reclame AQUI.** Iniciei o fluxo gratuito com os dados oficiais.
  A plataforma exigiu validação pelo e-mail já vinculado ao CNPJ e
  biometria no celular. O cadastro público e a fila de reclamações
  permanecem sem confirmação.

O estudo BrightLocal encontrou sites de empresas entre 58% das fontes
exibidas em 800 buscas locais nos EUA. A amostra mede a composição das
fontes. [Estudo BrightLocal](https://www.brightlocal.com/research/uncovering-chatgpt-search-sources/)

## 2026-12-25 · Codex · Quality gates e arquivos da página Eventos

Desde o commit `fa43a68`, `eventos.html` fixava uma versão manual de
`eventos.js`. O contrato de front-end rejeitava a referência em toda
execução de Quality gates. Removi o parâmetro do HTML. GitHub Pages e
Cloudflare Pages agora geram os nomes de JS e CSS de Eventos pelo conteúdo,
com o mesmo versionador usado em Vouchers.

Os contratos locais de front-end, os testes de empacotamento e os 108
testes Node que vinham depois da etapa com erro passaram. Conferi os
nomes com hash e o conteúdo dos arquivos de Eventos e Vouchers no
pacote local do Cloudflare Pages.

## 2026-12-26 · Codex · Logotipo, capa e e-mail no Apple Business

O proprietário anexou a versão quadrada do logotipo oficial. Ajustei o
recorte da capa para mostrar a fachada, a entrada e as mesas. Conferi
logotipo e capa em revisão no cartão do Apple Business. Salvei a
descrição do restaurante com o crédito da foto de Luisa Dörr.

A ficha da Av. Beira Mar, 3421, segue em revisão. O painel mostra a
categoria Frutos do Mar, o site e os horários regulares corretos.
O telefone e as ações ficam bloqueados enquanto a verificação está em
revisão. O Mapas ainda exibe as duas fichas antigas.

Em Marcas > E-mail da empresa, selecionei a marca existente Sir Fisher.
A galeria mostra o novo logotipo e a Apple só deixa selecioná-lo após
a aprovação. O próximo passo é vincular contato@sirfisher.com.br.
Conferi os MX e o seletor DKIM publicados da Hostinger e o DMARC com
p=quarantine. A configuração da marca usa a caixa existente.

## 2026-12-26 · Codex · Atualização das vendas da Stone até 25/12

Validei o CSV oficial da Stone de 21 a 25/12 e comparei os
identificadores, datas, valores brutos e status das vendas do dia 21
com a carga existente. O importador incluiu 166 vendas e reconheceu
81 que já estavam no banco. O dia 21 ficou com 100 vendas, com a
última às 22h09. Os dias 22 e 23 receberam 79 e 68 vendas. O CSV
mostra os dias 24 e 25 sem vendas, em linha com os feriados e as sangrias
zeradas. Conferi as barras de 21 a 23 no painel publicado.

A consulta de conciliação da Stone recebeu HTTP 401 em 10/12 e a
rotina ainda aguarda uma chave que passe no teste de autenticação.
A sessão atual no Portal Stone é de equipe e não exibe Chaves de
Autenticação. A chave deve ser criada pelo titular. Preservei o controle
de pedidos. Os recebíveis e as baixas dependem dos arquivos da Stone,
e o extrato BB no painel termina em 14/12.

## 2026-12-26 · Codex · Conferência das campanhas de mídia

Os e-mails da OpenAI e o Ads Manager confirmaram o fim programado de
Brasil e Ceará. Conferi as sete campanhas de ChatGPT Ads, as campanhas
de dezembro do Google e da Meta e a programação de Mesa e Vibe para
janeiro. No Google, o histórico e a entrega do dia 26 confirmaram a
reativação dos dois grupos de Pesquisa após o Natal.

O Portal de Reservas confirmou o comparecimento da reserva com a
campanha Brasil gravada. O Analytics também registrou confirmações em
sessões de Pesquisa local e Maps, Beira-Mar e Meireles e Reel Orla.
O vínculo gravado na reserva e a origem da sessão têm coberturas
diferentes. A conferência usou somente consultas de leitura.

## 2026-12-26 · Codex · Gestão de tráfego até 17/01/2027

Com a autorização do proprietário, reprogramei a campanha Brasil no
ChatGPT Ads para 03 a 17/01, com o valor adicional aprovado. Conferi
o gasto anterior, o novo teto acumulado e as datas dos dois anúncios.
Ceará terminou em dezembro.

No Google, conferi a entrega das duas campanhas de Pesquisa e apliquei
quatro exclusões exatas de consultas por outros restaurantes. Reli as
quatro na conta. A pausa de 31/12 e a retomada de 01/01 constam no
planejamento de dezembro. A consulta atual mostra a programação semanal.
Na Meta, conferi os anúncios Mesa e Vibe, com início em 04/01 e fim
em 17/01. Os 14 testes locais de atribuição passaram.

O acompanhamento na nuvem está programado para 11h e 19h de Fortaleza,
de 27/12 a 17/01, com fechamento em 18/01 às 11h. As rotinas consultam
os dados disponíveis e enviam alertas ao proprietário. O portal depende
do acesso local. O plano com valores e links fica no PDF privado em
output/pdf na raiz do workspace. Conferir as rotinas existentes antes
de criar outro acompanhamento.

## 2026-12-26 · Codex · Adesivo A3 do soldado

Entreguei em `output/pdf/Cardapio-Entrada-A3/` na raiz o adesivo de uma
face, o gabarito 1:1, a simulação e o editor local de preços. A relação
de preços fica em folha avulsa. O adesivo usa quatro fotos da casa e 17
itens da publicação 4, incluindo Original e Corona de 600 mL para 2027.
Mantive o QR da campanha `cardapio_entrada` e as marcações do catálogo.

Validei formato, preços, QR e edição sem internet. A foto permite estimar
o contorno das mãos. Provar o molde na placa antes de cortar. O adesivo
reserva 45 × 132 mm no alto à direita e 50 × 45 mm embaixo à esquerda.
O Canva ainda depende do vínculo da conta. O original ficou intacto.
Sem alteração de catálogo, estoque, site ou banco.

## 2026-12-26 · Codex · Revisão do cardápio da entrada

O Canva está conectado. Conferi a peça de outubro e preservei o original.
Use a matriz “Sir Fisher Praia • A3 da entrada • Matriz com seis fotos”.
A primeira importação, com o nome Marfim, ficou como teste de tipografia.
A arte final tem seis fotos e 24 preços. O PDF para impressão, a prévia,
o editor local e o gabarito ficam em
`output/pdf/Cardapio-Entrada-A3/Edicao-Marfim/` na raiz.

Conferi os valores com a publicação ativa e com o Canva, o QR, a página
A3 e as áreas das luvas. Testei a edição local e a impressão no Chrome.
Antes de cortar, conferir o gabarito na placa. Sem mudanças no catálogo,
no banco ou nas páginas públicas.

## 2026-12-27 · Codex · Seleção de 32 opções para o soldado

Para impressão, use o PDF em `output/pdf/Cardapio-Entrada-A3/Selecao-Sir-Fisher/`
na raiz. O editor de preços, a simulação e o gabarito estão na mesma pasta.
A nova matriz do Canva termina em “32 opções e seis fotos”. Aumentei o logo,
reduzi os textos e deixei 11 petiscos, 4 pratos para dividir, 2 sobremesas
e 9 bebidas além dos 6 destaques. A chamada “Mais opções” aponta para o QR.

Conferi os 32 preços com o catálogo e o Canva, os ícones com as marcações
publicadas, o QR, o editor e a página A3. Provar o recorte das luvas em
papel antes do adesivo. No repositório, só este registro de entrega.

## 2026-12-28 · Codex · WhatsApp do Sir Fisher no Instagram

Use https://www.sirfisher.com.br/whatsapp/ nas respostas do Jotform.
Corrigi o contato na legenda do carrossel de 17/11 e nos atendimentos
autorizados. A segunda foto e o Story das 12h41 têm o telefone antigo.
Use a versão corrigida em output/instagram-atendimento/2026-12-28 na raiz.
Conferi o envio pelo Instagram e sete testes finais da prévia. Ver
[operação do Jotform](instagram-atendimento/JOTFORM.md) para a conferência
de artes com OCR, os limites e o atendimento manual de 28/12. O atalho
do site foi publicado em 0fa9d2c. Sem mudança de banco.

## 2026-12-28 · Codex · Réveillon Sir 2027 esgotado

Publiquei as mudanças no site (d253935), no portal (e78b75f), nas
legendas de 17/11 e 28/12, no Story das 22h34 e no post do Google.
A segunda foto de 17/11 continua com contato incorreto. A legenda
corrige o número. Não reutilizar a arte anterior. Conferi 16 respostas
na prévia do Instagram. Mantive o atalho do WhatsApp. O mapa acompanha
a ocupação. Ao reabrir vendas ou mudar a edição, revisar os textos fixos.
Ver [guia da virada](instagram-atendimento/REVEILLON_2027.md),
[Jotform](instagram-atendimento/JOTFORM.md) e CONHECIMENTO.md na mesma
pasta. Sem migration ou mudança em reservas. Escalas segue separada.

## 2026-12-29 · Codex · Coleta Stone e Visão Geral

Em 11/12 a Stone recusou o XML de 10/12 (401). Em 29/12 a mesma
chave funcionou na consulta única autorizada e no GitHub. Mantive a
chave. Conferi as barras de 26 a 28/12 em produção. Os dias 24 e 25
ficaram sem movimento. Os arquivos de 08/12, antes com erro 500,
passaram nas simulações após a recuperação autorizada.

A rotina prioriza as vendas seguintes à última data concluída e avisa
sobre as lacunas anteriores. Um bloqueio da API gera falha na coleta.
A Visão Geral confere o mês exibido a cada dois minutos com a aba visível
e ao voltar à página. Ver docs/INTEGRACAO_API_BANCOS.md. Acompanhar as
pendências de conciliação por data no Status. Sem mudança de schema.

## 2026-12-29 · Codex · Conciliação Stone de 11 a 25/12

Recuperei um XML e um Pix por dia pelo controle de pedidos da Gestão.
Os arquivos confirmaram as vendas já registradas e os dois dias sem
movimento em 24 e 25/12. Conferi as parcelas e as baixas com a Stone
e atualizei o painel. As cinco etapas dos 15 dias ficaram concluídas.
A verificação de saúde apontou fechamento até 27/12 e nenhum atraso.
O extrato de 28/12 ainda aguardava a próxima sincronização da origem.

O único arquivo versionado nesta entrega é este registro. Os pedidos
e recibos ficaram privados. A agenda e a chave permanecem as mesmas.

## 2026-12-29 · Codex · Conferência do Rende Fácil na conciliação contábil

Conferi o extrato do BB disponível até 14/12. O Caixa registra a outra
ponta de cada aplicação e resgate em private.movimento_saldo_conta.
A conciliação procura pares apenas em fato_financeiro e pode sugerir
um estorno com outro movimento de mesmo valor. As consultas da página
também deixaram de considerar decisões ativas após a versão 20260818020000.

Na simulação, separar as transferências com as duas pontas no Caixa e
respeitar as decisões salvas zerou o saldo de conferência de novembro.
Restou um par da Stone para análise. Preservar o histórico e revisar
com o proprietário o estorno de outubro. Conferência feita em leitura.

## 2026-12-29 · Codex · Avisos após a liberação do bistrô B16

Às 15h36 de Fortaleza, o mapa público mostrou apenas a B16 livre.
A simulação para duas pessoas passou. O portal comum também indicou
a disponibilidade em português e inglês. O resumo e a pergunta sobre
pagamento ainda indicavam 20/12 para o saldo de uma nova reserva.

Seis páginas do site ainda anunciavam esgotamento, incluindo a inicial
nos dois idiomas e /reveillon/. O aviso também ficou no llms.txt, nas
prévias de links, nas legendas de 17/11 e 28/12, no Story das 22h34 de
28/12 e no post do Google. O Jotform exigiu login. A cópia e os testes
de 28/12 confirmam respostas fixas. Ver o guia REVEILLON_2027.md em
docs/instagram-atendimento/. Só conferência e este registro. Nenhuma
mudança nas vendas, no banco ou na comunicação com clientes.

## 2026-12-29 · Codex · Site e portal acompanham a disponibilidade do Réveillon

Publiquei o site em bfe7d66 e o portal em d25ec8f. As seis páginas,
o simulador de Eventos e o aviso da reserva comum leem o mapa. A consulta
se repete após 20 segundos com a aba visível e ao voltar à página. O portal
esclarece o prazo original de 20/12 e indica o WhatsApp para confirmar o
pagamento. Mantive os valores e os prazos. Sem migration ou nova reserva.

Testei liberação, venda, negociação, falha de rede e recuperação em simulação.
SEO, acessibilidade, scripts, medição e publicação passaram. Às 15h58, conferi
a B16 para dois no site e no portal. Atualizei os guias de atendimento em
docs/instagram-atendimento/. Instagram, Google e Jotform ainda dependem de
edição própria. A mudança do site não altera mensagens nesses serviços.

## 2026-12-29 · Codex · Venda manual do último bistrô

O proprietário optou pelo controle manual da B16, livre para duas pessoas
na consulta das 18h09. O site (021cb1f) encaminha ao mapa sem consultar
mesas. O portal (38f1dff) mantém a validação no mapa e permite atualizar
pelo botão. Retiramos as consultas de 20 em 20 segundos. As mudanças de
mesa continuam chegando ao mapa pela conexão em tempo real.

Testes de navegação, acessibilidade, medição e ausência de consultas no
site passaram. Atualizei os guias REVEILLON_2027.md e JOTFORM.md.
Para encerrar a oferta, confira o estado da mesa e revise a chamada
no site. Mantive o banco, os prazos e os canais externos como estavam.

## 2026-12-31 · Codex · Boas-vindas na virada de 2027

O cartaz de uma noite fica em `output/pdf/Reveillon-2027-Sir-Fisher/`
na raiz, junto com a prévia e a simulação no soldado. O QR aponta para
`https://www.sirfisher.com.br/cardapio/`. Conferi a página A3, as áreas
das luvas, o endereço e a leitura digital em 16 escalas. Testar no papel
antes de fixar. O cardápio permanente segue intacto. No repositório,
só este registro de entrega.

## 2027-01-01 · Codex · Encerramento do Réveillon Sir 2027

Site `d674cd7` e reservas `b9e6305` publicados. Conferi em produção a
galeria com vídeo, o atalho, as páginas em português e inglês, o portal
antigo e Eventos anteriores no painel. Função event-quote v82 ativa.
O arquivo restringe a edição pela interface. Banco e papéis preservados.
Google, duas legendas e atendimento no Jotform atualizados. O carrossel
de novembro continua fixado. Veja o [plano e a conferência dos canais](instagram-atendimento/REVEILLON_2027.md).
As alterações locais de escalas ficaram separadas.

## 2027-01-01 · Codex · Conferência dos CSVs do BB

Reproduzi as duas recusas em modo de leitura no portal. Janeiro traz
só a abertura. Em dezembro, o BB preencheu o campo Detalhes de um
débito já registrado. O painel usa esse campo para reconhecer repetições.
Na simulação com o campo vazio como antes, o saldo fechou e sobraram
quatro movimentos novos. A importação aguarda ajuste na identificação
de duplicatas. Apenas este registro mudou. Sem gravação no banco.

## 2027-01-01 · Codex · Reexportação do BB com detalhes preenchidos

Apliquei a migration `20270101174141` no portal. O painel e a gravação
por Python usam a mesma conferência. O extrato com apenas o saldo anterior
ganhou uma mensagem específica. Atualizei o guia da importação e o schema.
Testei a paridade no PostgreSQL local, inclusive documentos repetidos.
Na conferência em produção, dezembro fechou com quatro movimentos novos.
O usuário ainda precisa confirmar a importação. Histórico preservado.

## 2027-01-01 · Codex · Link de reservas no Google

Ativei a My Business Place Actions API no projeto aprovado do Sir Fisher.
O console confirmou a ativação. Duas consultas com o OAuth atual retornaram
um link de reserva da casa, idêntico ao atributo da ficha. Mantive o endereço
e as credenciais. Registrei a consulta em [Rotina do Perfil Google](ROTINA_PERFIL_GOOGLE.md).

## 2027-01-01 · Codex · Bonificação do gerente em dezembro de 2026

A migration `20270101184230` foi aplicada e registrada no portal. A view
`app_gerente_saldo_variacao` calcula dezembro de 2026 sem teto e mantém
o percentual configurado. Os valores definidos pelo proprietário continuam
com prioridade. Atualizei o guia do schema. Testei 25 meses no PostgreSQL
local e conferi dezembro e janeiro no painel publicado. O teto geral,
os lançamentos financeiros e as permissões continuam iguais.

## 2027-01-01 · Codex · Pagamento devolvido pela Stone

Confirmei o estorno na Conciliação contábil do painel publicado. Conferi
no banco que os dois movimentos somam zero e ficaram fora da DRE. Recarreguei
a fila e verifiquei que a pendência saiu. Registrei em `docs/supabase_schema.md`
como tratar devoluções quando a contraparte aparece como “Desconhecido”.
A correção já está em vigor e dispensou migração e alteração de código.

## 2027-01-01 · Codex · Vaga de Auxiliar de Cozinha

Publiquei a vaga em `/vagas/auxiliar-de-cozinha/` no site (commit `9a1316a`).
Conferi a página no celular e o link de candidatura por e-mail. Enviei a vaga
ao IDT/Sine e ao Empregue.me. Aguardar o retorno para evitar duplicação.
Ao encerrar, retirar a página e os links do site e pedir a baixa nos portais.
Em `gestao`, alterei apenas este registro. Não houve migração.

## 2027-01-01 · Codex · Escalas

Concluí os ajustes locais de `escalas.html` e `assets/product-pages.css`.
O quadro semanal vem primeiro. A edição preserva a carga original ao salvar
outros campos. Mantive a regra de 24/11 para os turnos antigos, com teto
de 42h e pausa de 1h08, e os horários de funcionamento do quiosque.
Comparei os 55 turnos ativos em leitura com a versão anterior, sem diferenças
nos horários calculados. Sem migração ou gravação no banco.
Testei a edição com dados fictícios, a impressão A4 e o uso no celular.
`scripts/ci/test_escalas.mjs` entrou na rotina de `.github/workflows/quality.yml`.

A vaga pública informa 1h de intervalo. Conferir esse ponto ao definir o
turno da contratação. Ao encerrar a vaga, manter a página geral `/vagas/`
e o link do rodapé, publicados no site em `a376247`.

## 2027-01-02 · Codex · Origem das visitas de recrutamento

Registrei o padrão em `AGENTS.md` e a rodada em
[Recrutamento](HANDOFF_RECRUTAMENTO.md). Publiquei `site@da12965` e
conferi no domínio oficial a visualização e o clique para abrir o e-mail.
Validei os 114 destinos da planilha local e do arquivo de links.
Huork e VagasJobs salvaram as URLs identificadas. Conferir as páginas
após aprovação, a descrição no Doit e o perfil do ContratadoAKI. Aguardar
as respostas do Radar de Empregos e do Vagas na Região. As páginas de vagas
continuam sem publicidade. Em gestão, só documentação, sem migração.

## 2027-01-02 · Codex · Administração da Catho

Conferi o bloqueio no painel e pedi a regularização à Catho pelo canal
autorizado. A assistente virtual confirmou que a equipe avisará no WhatsApp
quando voltar. A transferência e a retirada do acesso antigo seguem
pendentes. Retomar o mesmo atendimento conforme o
[handoff da seleção](HANDOFF_RECRUTAMENTO.md). Só documentação, sem migração.

## 2027-01-02 · Codex · Vaga no Engenha

Publiquei a vaga 402347 com custo zero. Conferi salário, benefícios e o
botão de candidatura sem login. Validei os 34 canais e os 114 endereços
da planilha local. O Outlook recebeu os dois avisos no Lixo Eletrônico.
Movi ambos para a entrada e salvei o remetente verificado nos contatos.
A inclusão direta na lista de confiáveis aguarda o login do restaurante.
Detalhes no [handoff da seleção](HANDOFF_RECRUTAMENTO.md). Só documentação,
sem migração.

## 2027-01-02 · Codex · Correção da vaga no Anuncy

Reenviei o anúncio gratuito 1133286. O painel passou de reprovado para
em análise. Conferi a descrição ao reabrir a edição e no link direto
sem login, incluindo o destino do botão de e-mail. Aguardar aprovação
para conferir a busca em Fortaleza. Atualizei o [handoff](HANDOFF_RECRUTAMENTO.md)
e validei os 34 canais e 114 endereços da planilha local. Só documentação,
sem migração.

## 2027-01-02 · Codex · Unifor, Anuncy e Portal de Vagas

Enviei a vaga à Unifor e conferi a mensagem em Enviados. O Anuncy ainda
mostra a vaga em análise. O Portal de Vagas precisa confirmar a gratuidade
antes do envio da vaga. Registrei as pendências no
[handoff](HANDOFF_RECRUTAMENTO.md) e validei os 34 canais e 114 links
da planilha local. Só documentação, sem migração.

## 2027-01-02 · Codex · Conferência do Empregue.me e canais manuais

Conferi a publicação no Empregue.me e solicitei a inclusão dos 30% e do
link complementar. Preparei os textos locais para o Infojobs e os grupos
de emprego. Registrei as condições de acesso no
[handoff](HANDOFF_RECRUTAMENTO.md). Validei 34 canais e 114 links.
Só documentação, sem migração.

## 2027-01-02 · Codex · Publicações no Arroba, Portal Vagas e Huork

Conferi 9 canais públicos para uma vaga de Auxiliar de Cozinha. A planilha
local agora tem 37 canais e 123 links de divulgação. Atualizei o
[handoff](HANDOFF_RECRUTAMENTO.md) com as próximas ações. Aguardar a
divulgação do Conekta X, a regularização do Infochance e as respostas já
solicitadas. Na Catho, a vaga está em verificação e a troca de administrador
continua pendente. Site publicado em `f1d7d3d`. Neste projeto, apenas
documentação, sem migração ou mudança na aplicação.

## 2027-01-02 · Codex · Cadastro no Infojobs

Atualizei o [handoff](HANDOFF_RECRUTAMENTO.md) e o controle local.
O Infojobs verifica a empresa. O painel voltou à validação após duas
tentativas de concluir a vaga. A busca pública não mostrou o anúncio.
O proprietário preferiu aguardar sem acionar o suporte. Conferir o painel
antes de reenviar. Validei os 37 canais e 123 links na planilha.
A mudança no repositório é documental, sem migração ou implantação.

## 2027-01-02 · Codex · Conferência de conta no Teknisa

Em `scripts/teknisa/`, acrescentei `vendas.mesa.conferir`, testes e guia
para cruzar Auditoria de Mesa e Vendas Realizadas no Período. Conferi uma
venda real no débito e os 124 testes passaram. O resultado privado fica
fora do Git. A conferência de Pix externo e de crédito de evento continua
separada. Consulta sem alterações no caixa, na reserva ou nos pagamentos.
Sem migração ou mudança no painel.
