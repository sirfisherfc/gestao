# Correções dos alertas do Cloudflare

## Publicação do painel no Cloudflare Pages

Em 11/12/2026, `admin.sirfisher.com.br` foi associado ao projeto
`sirfisher-admin`. O CNAME com proxy aponta para `sirfisher-admin.pages.dev`
e a zona mantém Full (strict). A origem anterior era GitHub Pages, que
informava certificado válido até 14/12, com falha `bad_authz` na renovação.
O domínio oficial, o backend Supabase e o callback de login permanecem os
mesmos. O painel reconhece também as URLs sem `.html` do Pages, aplicando
a matriz de papéis aos mesmos nomes canônicos de página.

Para publicar uma revisão, use `python -B scripts/implantacao/publicar_painel_cloudflare.py`
a partir de um checkout de `gestao` que tenha acesso à credencial Cloudflare
já configurada. O padrão é publicar na branch de prévia `validar-admin`.
Use `--preparar <diretório-vazio>` para gerar somente o pacote local ou
`--producao` para publicar a revisão atual de `origin/main` com o domínio
ativo. O procedimento exige a autorização de produção aplicável. Push para
o GitHub atualiza o código. O comando de publicação atualiza o site no Pages.

O pacote usa a lista oficial do workflow GitHub Pages e exclui documentação,
SQL, ferramentas e arquivos locais. A compilação versiona os arquivos de
eventos e vouchers pelo conteúdo. O pacote aplica `noindex`, política de
referência e proteção de enquadramento ao painel. Teste `/caixa.html` e `/caixa`, retorno do login
Google, página autorizada de um perfil de teste e negação da mesma rota para
perfil sem permissão. Confira `/`, `/status`, `/assets/auth.js` e 404 para
arquivos privados. O Supabase já autoriza o callback local em `localhost:8000`
para a prévia de autenticação. A hospedagem não amplia permissões no banco.

Para reverter conteúdo, selecione uma publicação anterior do projeto somente
quando disponível e verifique o domínio oficial. Antes de voltar ao GitHub
Pages, confira se o certificado da origem ainda é válido e se a resposta
direta passa com TLS. A configuração da zona deve permanecer estrita.

[Domínios do Cloudflare Pages](https://developers.cloudflare.com/pages/configuration/custom-domains/) · [Rollback de publicação](https://developers.cloudflare.com/pages/configuration/rollbacks/) · [Callbacks Supabase Auth](https://supabase.com/docs/guides/auth/redirect-urls)

## Publicação do site institucional no Cloudflare Pages

Desde 10/12/2026, `www.sirfisher.com.br` é um domínio ativo do projeto
`sirfisher-site` e aponta para `sirfisher-site.pages.dev` em um CNAME com
proxy. O site público é servido diretamente pelo Pages com HTTPS gerenciado
pelo Cloudflare. A zona usa `Full (strict)`. A rota do Worker de transição e
a exceção de rota ACME foram retiradas. A regra TLS temporária do incidente
foi desativada. O domínio personalizado foi retirado do GitHub Pages e a
publicação antiga do repositório `site` foi desativada.

O projeto `sirfisher-site` recebe a `main` de `sirfisherfc/site` pelo workflow
**Publicar site**. A publicação automática valida cardápio, assets, CSP e FAQ.
O script `tools/deploy/preparar.py` copia os arquivos públicos rastreados pelo
Git para um diretório vazio. O pacote mantém as páginas, os assets, o sitemap,
o robots.txt, a chave pública do IndexNow e a página 404. O endereço técnico
`sirfisher-site.pages.dev` e as prévias usam `X-Robots-Tag: noindex`.

A integração usa o secret `CLOUDFLARE_PAGES_API_TOKEN` e a variável
`CLOUDFLARE_ACCOUNT_ID` no repositório do site. O token de conta tem permissão
**Pages Write**. A publicação confere o cardápio servido antes de executar o
IndexNow para URLs do sitemap afetadas. Para restaurar conteúdo, use **Roll back
to this deployment** em uma publicação anterior do projeto no Cloudflare Pages
e confira o domínio público. Um push posterior à `main` publica a revisão atual.

O domínio `sirfisher.com.br` faz o redirecionamento 301 para `www` no
Cloudflare, preservando caminho e parâmetros. Seu DNS contém um A com proxy
para `192.0.2.1`, endereço reservado indicado pelo Cloudflare para domínio
usado exclusivamente em redirecionamentos.

[Publicação pelo GitHub Actions](https://developers.cloudflare.com/pages/how-to/use-direct-upload-with-continuous-integration/) ·
[Reversão de publicação no Pages](https://developers.cloudflare.com/pages/configuration/rollbacks/) ·
[DNS para domínio de redirecionamento](https://developers.cloudflare.com/fundamentals/manage-domains/redirect-domain/)

## Histórico do incidente no site público em 10/12/2026

O certificado da origem do GitHub Pages para `sirfisher.com.br` e
`www.sirfisher.com.br` venceu às 14h50min22s em Fortaleza. As quatro origens
IPv4 devolveram erro de certificado vencido. O GitHub informou `bad_authz`,
e o Cloudflare devolveu 526 em requisições que chegaram à origem.

Na recuperação inicial, a regra de configuração
`Incidente TLS GitHub Pages 2026-12-10 - site publico` aplicou `Full` ao
`www.sirfisher.com.br` e ao caminho de desafio ACME no domínio sem `www`.
A zona permaneceu em `Full (strict)`. O HTTPS público continuou validado no
Cloudflare durante essa fase, em que a borda aceitou o certificado vencido.
Após a regra, 26 consultas ao site, painel e portal de reservas retornaram
200, incluindo página inicial, cardápio e URLs sem cache. A origem e o fluxo
de publicação do site continuaram no GitHub Pages. A regra de redirecionamento
canônico preserva o encaminhamento para todos os caminhos públicos e deixa
`/.well-known/acme-challenge/` chegar à origem que responde pelo desafio.

O domínio foi removido e cadastrado novamente na sessão administradora do
GitHub, com os commits do Pages `af466a7` e `d494ca0`. O deploy foi concluído.
O GitHub continuou reportando `bad_authz` e o certificado vencido nas quatro
origens IPv4 conferidas.

As páginas públicas voltaram a exigir TLS estrito. A regra `Full` ficou
limitada a `/.well-known/acme-challenge/` no domínio raiz e no `www`, para
permitir as tentativas de emissão pelo GitHub. O Worker
[`sirfisher-site-contingencia`](../scripts/cloudflare/site_tls_contingencia.js)
atende `www.sirfisher.com.br/*`. Se a origem falhar no TLS, o Worker serve a
cópia HTTPS em Cloudflare Pages. A origem volta a ser usada automaticamente
quando responder com certificado válido. O DNS e a publicação pelo GitHub
Pages foram preservados.

A cópia é a branch `contingencia-tls` do projeto `sirfisher-site`, publicação
`d84c4da9`, do commit `d494ca0` com uma página 404. O Worker removia o
`noindex` da prévia ao servir o endereço público. Foram verificados
o redirecionamento da raiz, início, cardápio, inglês, localização, robots,
sitemap, JavaScript, `security.txt`, 404, painel e reservas. A rota isolada de
teste foi retirada. A migração para a publicação descrita acima encerrou a
dependência do certificado do GitHub Pages para o site público.

O certificado da origem de reservas também reportava `bad_authz` e vencia
em 10/12 às 23h14min49s em Fortaleza. O certificado do painel vencia em
14/12 às 19h12min48s.

Estado atualizado em 03/11/2026, no horário de Fortaleza, após autorização
do proprietário para corrigir os itens necessários. A primeira leitura
retornou 21 ocorrências em dez classes: 17 Moderate e quatro Low.

## Aplicado e conferido

| Item | Resultado |
| --- | --- |
| TLS antigo | Mínimo da zona elevado de 1.0 para 1.2, com TLS 1.3 mantido. Conexões reais em www, domínio sem www, admin, reservas, webmail, ativacao e reparos recusaram TLS 1.0/1.1 e aceitaram 1.2/1.3. |
| Certificado da origem | Em nova revisão de 03/11, modo SSL elevado de Full para Full (strict), após 16 conexões diretas com certificado validado nos quatro IPv4 do GitHub Pages para apex/www/admin/reservas. API confirmou `ssl=strict`; oito respostas HTTP posteriores mantiveram páginas, redirecionamentos e proteção Access funcionando. |
| Admin e reservas | Proxy Cloudflare ligado nos dois CNAME, mantendo destino GitHub Pages. Os HTMLs e cinco arquivos JS/CSS responderam 200 e coincidiram com os repositórios. |
| Webmail | Proxy ligado e regra 302 para `https://mail.hostinger.com/auth/login`, sem repassar consulta. O endereço próprio funciona como atalho para o login oficial da Hostinger, com TLS atualizado na nossa zona. |
| security.txt | Publicado pelo Cloudflare em `/.well-known/security.txt`, com `mailto:contato@sirfisher.com.br`, contato já público no site. Validade até 31/10/2027 às 23:59:59 UTC, idiomas pt-BR/en. Apex e www responderam 200/text/plain. Renovar antes do vencimento. |
| DNS do GitHub Pages | Oito A/AAAA classificados como `false_positive`, com justificativa e confirmação no histórico da API. Os quatro IPv4 servem www e redirecionam apex com certificados válidos; os IPv6 coincidem com a documentação oficial e não foram testados por conexão direta. Registros preservados. |
| Proteção do domínio no GitHub | O proprietário concluiu Verify na conta sirfisherfc após a publicação do TXT. API confirmou `protected_domain_state=verified`, Pages `built` e HTTPS obrigatório nos três repositórios. www/admin/reservas responderam 200 após a verificação. |
| DMARC | Em 03/11, teste atual da Hostinger passou SPF, DKIM e DMARC no Gmail. Publicado `v=DMARC1; p=quarantine; sp=none; rua=mailto:contato@sirfisher.com.br`, confirmado na API e no DNS público Google/Cloudflare. Quarentena para o domínio principal, subdomínios em monitoramento e relatórios preservados. Rejeição e política dos subdomínios dependem da análise posterior dos envios/relatórios. |

Na primeira rodada, dos 27 registros DNS, mudaram somente `proxied` em
admin/reservas/webmail e o TXT DMARC. Depois foi acrescentado o desafio TXT
do GitHub Pages, totalizando 28 registros. MX, SPF, DKIM e descoberta de
e-mail permaneceram iguais.
As duas regras WAF e o objeto Bot Management foram comparados antes/depois
e permaneceram iguais. A regra apex para www foi preservada junto do novo
atalho do webmail.

## Alertas que ainda podem aparecer

A nova consulta à API de 03/11 retornou **13 ocorrências não classificadas**,
com nove Moderate, quatro Low e nenhuma Critical. Sete trazem configurações
anteriores às correções: dois TLS, três CNAME, security.txt e DMARC. Por
exemplo, o payload DMARC ainda aponta `p=none`, enquanto o DNS já usa
`p=quarantine`. Duas ocorrências são autoconfig/autodiscover; quatro são as
sugestões opcionais descritas abaixo. Os oito falsos positivos A/AAAA
continuam fora dessa lista. A consulta de arquivados retornou zero.

TLS mínimo 1.2, security.txt ativo, proxy em admin/reservas/webmail e DMARC
em quarentena foram relidos na API e conferidos no serviço correspondente.
O scanner precisa reavaliar os dados antigos. No plano Free, a documentação
prevê varredura automática a cada sete dias e o botão **Scan now** no painel.
Não foi encontrada operação pública documentada de API para iniciar essa
varredura. Nenhum endpoint de varredura foi adivinhado ou chamado.

Arquivar/classificar pode suprimir um item indefinidamente; a documentação
não garante que uma recorrência reabra o mesmo item. Nesta nova revisão,
nenhum alerta foi arquivado ou reclassificado para reduzir a contagem.

| Item restante | Tratamento |
| --- | --- |
| autoconfig/autodiscover sem proxy | Mantidos DNS-only na Hostinger. Configuram clientes de e-mail; avaliar o suporte do provedor antes de usar proxy HTTP. |
| Duas regras Skip | Mantidas conforme autorização de 25/10: www, GET/HEAD e 15 caminhos públicos. Pulam somente `http_request_sbfm`, com logs; outras fases preservadas. Semrush exige faixa oficial, agente e consulta vazia. A regra de IA usa user-agent, que pode ser imitado. O percentual de regras Skip não mede o tráfego com exceção. |
| Bot Fight Mode | Mantido desligado. O modo gratuito ignora as exceções Skip e pode afetar os rastreadores autorizados. |
| AI Labyrinth | Recurso opcional mantido desligado; a decisão vigente permite leitura pública por robôs de IA. |
| Lista de IPs | Manutenção opcional para a única faixa atual, `85.208.98.0/24`; regras preservadas. |

## Robôs de IA liberados na borda em 09/11/2026

O proprietário confirmou em 09/11 a decisão de 25/10: os robôs de IA, inclusive
os de treinamento, podem ler todo o conteúdo público. A auditoria de GEO
([relatório](GEO_AUDITORIA_ESTRATEGIA_2026-11-09.md)) encontrou
`ai_training=disallow` no Bot Management. Com isso, GPTBot, ClaudeBot, CCBot e
Amazonbot recebiam 403 fora dos 15 caminhos da regra Skip "Robos IA", inclusive
em `/jardim-japones/`, `/llms.txt` e nas imagens.

O comando novo `python scripts/cloudflare/cf.py ia --aplicar` gravou
`ai_training=disabled` e releu a zona. A API ajustou junto o campo legado
`ai_bots_protection`, de `only_on_ad_pages` para `disabled`; o comando trata esse
campo como acoplado e recusa qualquer outra mudança. Os demais campos, como
Bot Fight Mode e robots.txt gerenciado, ficaram iguais. `--religar` devolve o
bloqueio de treinamento. Dez testes offline estão em
`scripts/cloudflare/test_ia.py` e rodam no workflow `quality`.

Conferência pública logo depois: 20 URLs (sitemap, `llms.txt`, Conheça, menu EN e
três imagens) com sete agentes declarados, 140 de 140 respostas 200. As duas
regras Skip foram preservadas; com o treinamento liberado, elas ficam sem
efeito prático e podem ser removidas numa revisão futura.

## Nova revisão pela API em 03/11

Além de conferir os alertas, foi encontrada a configuração `ssl=full`.
Nesse modo a conexão com a origem é criptografada, sem exigir as validações
de validade, confiança e nome do certificado oferecidas por Full (strict).
Os certificados do GitHub Pages foram validados para os quatro hosts em
cada um dos quatro IPv4 oficiais; todos retornaram 200 ou 301. Aplicado
`ssl=strict` pela API, e a configuração de `cf.py site` foi atualizada para
preservar esse modo em futuras execuções.

Depois da alteração, www/admin/reservas responderam 200 com HTML igual aos
repositórios; apex respondeu 301; webmail, reparos e ativacao responderam
302 para seus destinos esperados; security.txt respondeu 200. As oito
combinações de TLS verificadas em www/webmail recusaram 1.0/1.1 e aceitaram
1.2/1.3. DNS, regras WAF, Bot Management e security.txt foram comparados
antes/depois e permaneceram iguais. Os 17 testes Cloudflare e a verificação
de qualidade com 123 contratos e 31 de segurança passaram.

A rota de entrypoint `http_request_firewall_managed` retornou 404, enquanto
a lista inclui o Cloudflare Managed Free Ruleset disponível. A documentação
informa implantação padrão desse conjunto no plano Free. A tela fornecida
pelo proprietário mostra Web app exploits como All running. O 404 dessa
rota não comprova proteção Free desligada; nenhum conjunto gerenciado foi
recriado, plano contratado ou exceção WAF ampliada. As duas regras Skip
continuam limitadas a `http_request_sbfm`.

Recibos desta conferência em `tmp/cloudflare-seguranca-2026-11-03/revisao-api/`,
ignorados pelo Git. O avanço de DMARC para rejeição e a política dos
subdomínios continuam dependendo da análise dos relatórios e remetentes.

## Teste da Hostinger aprovado e quarentena DMARC ativa

O proprietário enviou pelo webmail uma mensagem de teste de
`contato@sirfisher.com.br`, recebida no Gmail em 03/11/2026. A leitura dos
cabeçalhos adicionados por `mx.google.com` confirmou SPF, DKIM e DMARC com
resultado `pass`, entrega na caixa de entrada e assinatura do domínio
`sirfisher.com.br`, seletor `hostingermail-a`. O Return-Path também usa
`sirfisher.com.br`. O teste ocorreu sob a política anterior de monitoramento.

O outro serviço conhecido é Resend/Amazon SES. Oito mensagens automáticas
recebidas de 06/09 a 30/09/2026 passaram SPF, DKIM e DMARC com alinhamento
do domínio. Essa amostra é histórica e não comprova todos os fluxos atuais.

Com as fontes conhecidas aprovadas, aplicada a etapa de quarentena no
domínio principal dentro da autorização de corrigir os alertas necessários:

```text
v=DMARC1; p=quarantine; sp=none; rua=mailto:contato@sirfisher.com.br
```

`p=quarantine` pede ao destinatário que envie ao spam mensagens do domínio
principal que falhem no DMARC. O alinhamento permanece relaxado, como antes.
`sp=none` mantém os subdomínios em monitoramento enquanto seus possíveis
endereços From são conferidos; o teste atual cobre o domínio principal.
O Return-Path de Resend em `send.sirfisher.com.br` não transforma o From
principal em um remetente de subdomínio. A mudança não alterou MX, SPF,
DKIM ou qualquer outro registro DNS; os 28 registros foram preservados.

API e resolvedores públicos Google/Cloudflare confirmaram a política exata.
A revisão independente confirmou Pages verified/built/HTTPS e HTTP 200
nos três sites. Recibos do teste e da alteração ficam em
`tmp/cloudflare-seguranca-2026-11-03/`, ignorado pelo Git, sem corpo da mensagem
ou endereço do destinatário. O carregador existente reutilizou o token;
nenhuma credencial nova foi necessária.

Próxima etapa: analisar os relatórios solicitados para
`contato@sirfisher.com.br`, corrigir eventuais fontes legítimas que falhem e
avaliar `p=reject` e a política de subdomínios conforme a cobertura observada.
O teste atual não garante entrega de fluxos sem amostra. Não foi criada
rotina agendada nem prometida revisão automática. O teste foi enviado pelo
proprietário; no Gmail, o assistente fez somente a leitura.

## Domínio verificado na conta sirfisherfc

A API confirmou que **sirfisherfc é uma conta pessoal (`User`)**, dona dos
três repositórios. O encaminhamento inicial que a chamou de organização
foi corrigido. O `gh` local usa durthvader, colaborador com push, sem admin
no repositório consultado. A verificação Pages acontece no perfil do dono.

A API confirmou `protected_domain_state=verified` nos três Pages após o
proprietário concluir Verify no perfil sirfisherfc. Os três continuaram
`built`, com HTTPS obrigatório e os domínios esperados. A conferência HTTP
posterior retornou 200 em www, admin e reservas, cada um no próprio host.

O navegador ficou indisponível para controle. O proprietário forneceu duas
vezes um desafio com prefixo `_github-pages-challenge-durthvader`. Esse TXT
ficou sem publicação: verificar em outra conta pode desvincular o domínio
dos sites do proprietário atual, conforme a documentação do GitHub.

Depois, o proprietário forneceu o desafio correto de sirfisherfc. O TXT
`_github-pages-challenge-sirfisherfc.sirfisher.com.br` foi criado no Cloudflare
com o valor recebido, TTL 300 e DNS-only. A releitura da API e os resolvedores
públicos Google e Cloudflare confirmaram o valor exato. Os outros 27 registros
permaneceram iguais. Recibos ficam em `tmp/cloudflare-seguranca-2026-11-02/`.

O proprietário concluiu o clique manual e forneceu a tela de sucesso, com a
conta sirfisherfc identificada. A leitura posterior da API confirmou a
conclusão. **Manter o TXT**: o domínio principal verificado também protege
seus subdomínios imediatos, incluindo www, admin e reservas. Para consultar
o estado no painel, usar `https://github.com/settings/pages` em sirfisherfc.

## Ferramenta e validações

`scripts/cloudflare/cf.py` usa `CLOUDFLARE_API_TOKEN` do ambiente ou de
`gestao/.env`, ignorado pelo Git. As leituras de Insights e WAF e as
alterações autorizadas de configuração, DNS e classificação passaram na API.

`cf.py diagnostico` agora lê TLS mínimo, regras WAF e Insights, distinguindo
acesso indisponível de lista vazia. O comando `site` atualiza cada regra
por identificação e preserva as regras dos outros serviços, incluindo
webmail. POST de criação incerto exige releitura do destino antes de repetir.
TLS mínimo 1.2 foi incluído na configuração aplicada pelo comando `site`.

Passaram 17 testes Cloudflare, seis novos, e o check do projeto com 123
contratos e 31 de segurança. A validação real cobriu API, DNS, HTTP/arquivos
e TLS. O login autenticado não foi conferido visualmente: o navegador
estava indisponível. Planos e recibos privados ficam em
`tmp/cloudflare-seguranca-2026-11-02/`, ignorado pelo Git. Esta documentação
não contém credencial ou corpo das mensagens.

## Estado relido na revisão final de 03/11

A API retornou seis ocorrências ativas: dois CNAME de configuração de e-mail,
Skip, Bot Fight Mode, AI Labyrinth e lista de IPs. Os itens antigos de DMARC,
TLS, security.txt e hosts web sem proxy já não apareceram na lista ativa.
As decisões sobre e-mail e sugestões opcionais acima foram preservadas.
Nenhum insight foi arquivado para alterar a contagem.

Full (strict), TLS mínimo 1.2, HTTPS e a política DMARC em quarentena foram
relidos. www, reservas e admin responderam 200; os três recusaram TLS 1.0/1.1
com alerta de versão do servidor e aceitaram TLS 1.2/1.3. security.txt respondeu
200 e tem expiração em 31/10/2027. A revisão de consentimento e SEO também
está registrada em `REVISAO_SEGURANCA_MEDICAO_SEO_2026-11-03.md`.

## Fontes oficiais

- [TLS mínimo](https://developers.cloudflare.com/ssl/edge-certificates/additional-options/minimum-tls/)
- [Full (strict)](https://developers.cloudflare.com/ssl/origin-configuration/ssl-modes/full-strict/)
- [Revisão dos insights](https://developers.cloudflare.com/security/security-insights/review-insights/)
- [Frequência das varreduras](https://developers.cloudflare.com/security/security-insights/how-it-works/)
- [WAF padrão por plano](https://developers.cloudflare.com/waf/get-started/)
- [Classificação de insight](https://developers.cloudflare.com/api/resources/security_center/subresources/insights/subresources/classification/methods/update/)
- [Limites do Bot Fight Mode](https://developers.cloudflare.com/bots/get-started/bot-fight-mode/)
- [Webmail oficial Hostinger](https://www.hostinger.com/support/1583218-how-to-access-webmail-of-hostinger-email/)
- [DMARC Hostinger](https://www.hostinger.com/support/8412851-how-to-add-a-dmarc-record-for-hostinger-email/)
- [DMARC e SES](https://docs.aws.amazon.com/ses/latest/dg/send-email-authentication-dmarc.html)
- [Etapas de DMARC no Resend](https://resend.com/docs/dashboard/domains/dmarc)
- [Política DMARC de subdomínios](https://resend.com/blog/how-dmarc-applies-to-subdomains)
- [Endereços GitHub Pages](https://docs.github.com/en/pages/configuring-a-custom-domain-for-your-github-pages-site/managing-a-custom-domain-for-your-github-pages-site)
- [Verificação do domínio GitHub](https://docs.github.com/en/pages/configuring-a-custom-domain-for-your-github-pages-site/verifying-your-custom-domain-for-github-pages)

## Cabeçalhos de segurança em admin e reservas (06/12/2026)

A auditoria de segurança de 06/12/2026 (regra F3) encontrou `admin` e
`reservas` só com HSTS e `nosniff`. A regra "Apps: cabecalhos de seguranca
em admin e reservas" foi criada pelo comando `python
scripts/cloudflare/cf.py apps --aplicar`, na mesma fase da regra do `www`,
que foi preservada. Ela envia:

- `X-Frame-Options: SAMEORIGIN` e
  `Content-Security-Policy: frame-ancestors 'self'; upgrade-insecure-requests`,
  para que outro site não exiba o painel ou as reservas num quadro;
- `Referrer-Policy: strict-origin-when-cross-origin`.

Ficaram de fora `Cross-Origin-Opener-Policy` e `Permissions-Policy`, para não
afetar o login Google. Os scripts de cada página seguem com a política própria.
Depois da aplicação, `admin/`, `reservas/` e `reservas/admin/` responderam
200 com os três cabeçalhos, e o `www` manteve os seus.

Pendência anotada, sem alteração: a prévia do cardápio em `admin/cardapio.html`
abre `https://www.sirfisher.com.br/cardapio/` num quadro. Como o `www` envia
`frame-ancestors 'self'` desde a regra do site, o navegador bloqueia essa
prévia. Corrigir pede incluir `https://admin.sirfisher.com.br` no
`frame-ancestors` do `www`, numa decisão à parte.
