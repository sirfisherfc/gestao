# Cardápio — arquitetura, manutenção e migração

Atualizado em 11/12/2026. O painel é a fonte editorial do cardápio online.
O site e o QR leem a versão ativa da publicação do painel. Os arquivos do
site guardam uma cópia para a primeira pintura e para falhas de conexão.
O histórico de decisões está em [HANDOFF_CARDAPIO.md](HANDOFF_CARDAPIO.md).

```text
Painel → rascunho → Publicar → versão ativa no Supabase → site e QR
                                   ↓
                        exportação da cópia de contingência
```

O cardápio próprio substituiu o Hubt. O cliente pode abri-lo pela home e pelas
páginas comerciais, em português e inglês. Desde 11/12/2026 o QR é o cardápio
em uso. Referências ao impresso servem à consulta histórica. O QR das mesas leva à
home com origem `qr_code`; o cliente toca em “Cardápio”. O QR novo da entrada
leva ao cardápio com a campanha externa `cardapio_entrada`.

O site aplica a versão ativa de `cardapio_publico` assim que a recebe.
A disponibilidade de cada item vem de `cardapio_esgotados`, inclusive
quando o site usa a cópia estática. Na primeira importação, a migration
`20261211134153_cardapio_base_publicada_do_site.sql` usou exatamente os 80
itens que já estavam no ar. As alterações de sabores do Suco Copo e a ficha
com foto enviada do Sir Fisher Fish & Chips ficaram em rascunho.

As divergências das fontes históricas estão em
[CARDAPIO_CONFERENCIA.md](CARDAPIO_CONFERENCIA.md).

---

## 1. As duas ideias que sustentam a estrutura

### Rascunho e publicação no painel

`cardapio_produto` guarda o que a operação edita no painel. O contrato de
leitura pública do banco usa `cardapio_publicacao`: uma fotografia do catálogo
criada ao apertar *Publicar*, com uma linha por versão. O site consulta
a versão ativa por `cardapio_publico` e mantém a cópia embutida como reserva.

Isso resolve três coisas de uma vez: meia edição não vaza para a mesa;
publicação que falha não derruba o que está no ar; e dá para voltar atrás.

### Disponibilidade fica fora da fotografia

"Acabou a picanha" precisa valer na mesa em segundos, sem publicar nada — e
**não pode** ser desfeito por alguém restaurando uma versão editorial antiga.

O painel registra `disponivel` e `indisponivel_ate` em `cardapio_produto`.
**Por alguns dias** conta o dia da marcação como o primeiro. O item reaparece
à meia-noite após o último dia, no horário de Fortaleza. **Indefinido** permanece
ativo até **Voltou a ter** ou até que alguém use **Alterar prazo**. Marcações
anteriores sem prazo continuam indefinidas.

A migration `20261211132413_cardapio_esgotado_com_prazo.sql` calcula o estado
efetivo na leitura do painel, da prévia e da publicação. A nova assinatura
de `cardapio_alterar_disponibilidade` recebe o total de dias e registra o prazo
no histórico. A assinatura anterior continua registrando marcações
indefinidas. A expiração ocorre pelo relógio do banco, sem tarefa agendada.

O site consulta `cardapio_esgotados`, que expõe somente `produto_id` para
itens publicáveis e esgotados. Oculta esses itens da lista, da busca e do
detalhe em ambos os idiomas. A consulta ocorre na abertura, ao retornar à
aba e a cada 30 segundos enquanto ela estiver visível. Em caso de falha de
rede, a página conserva a última leitura bem-sucedida ou usa a cópia estática.
Restaurar uma edição do cardápio preserva o estoque vigente.

---

## 2. Objetos criados

Migration `20260922000000_cardapio_catalogo.sql`.

| Objeto | Para que serve |
|---|---|
| `cardapio_categoria` | Categorias, com `grupo` (`comer`/`beber`/`extras`) e subgrupos. |
| `cardapio_produto` | Rascunho do catálogo. Guarda também proveniência, pendências e notas internas. |
| `cardapio_variante` | Jeitos de pedir o mesmo produto, com preços próprios. Viram faixa de preço na lista. |
| `cardapio_adicional` | Acréscimo cobrado à parte. **Nunca** é preço do produto. |
| `cardapio_sinonimo` | Variantes de grafia e de região para a busca (macaxeira/mandioca/aipim). |
| `cardapio_aviso` | Avisos gerais. Ficam separados da matriz por prato. |
| `cardapio_estado` | Uma linha: `em_conferencia` ou `vigente`. |
| `cardapio_publicacao` | Fotografias publicadas. Índice parcial único garante uma ativa por vez. |
| `cardapio_disponibilidade_log` | Quem marcou o quê como esgotado, quando e por quê. |

### O campo `porcao`

Medidas separadas, porque não são a mesma coisa:

```json
{ "texto": "6 unidades / 360 g",
  "principal": { "valor": 300, "unidade": "g", "alcance": "proteina" },
  "total":     { "valor": 360, "unidade": "g" },
  "unidades":  { "quantidade": 6, "rotulo": "bolinhos" },
  "rende_pessoas": null,
  "estado": "declarado", "divergencia": null, "nota": "peso in natura…" }
```

`rende_pessoas` só é preenchido se a cozinha confirmar. **Peso nunca vira
número de pessoas**: os seis pratos para compartilhar declaram 300 g de
proteína e nenhuma fonte diz para quantos serve.

`estado` decide o que o cliente lê:

| `estado` | O portal mostra |
|---|---|
| `declarado` / `parcial` | o número |
| `divergente` | “Porção em conferência” |
| `ausente` | nada sobre porção |

### O campo `alimentar`

Camadas separadas por grau de confiança:

```json
{ "declarados": ["GLÚTEN", "LACTOSE"],
  "estado": "declarado_no_impresso",
  "divergencias": ["O nome cita caranguejo, mas não há símbolo de CRUSTÁCEOS."],
  "alegacoes": [],
  "confirmado_cozinha": [],
  "contato_cruzado": [] }
```

**Lista vazia significa “não revisado”, nunca “não contém”.** Enquanto
`confirmado_cozinha` estiver vazio, o portal mostra a ressalva e manda falar
com a equipe — e a busca por “glúten”, “vegano” ou “sem lactose” devolve essa
orientação em vez de uma lista que pareceria uma classificação segura.

Os dez rótulos do impresso são preservados como estão. LACTOSE e LEITE são
rótulos distintos lá e continuam distintos aqui.

---

## 3. Contrato de leitura pública

**Um único objeto do cardápio tem `grant` para `anon`:**

```sql
grant select on public.cardapio_publico to anon, authenticated;
```

`cardapio_publico` devolve só `versao`, `publicado_em` e `conteudo` da
publicação ativa. O `conteudo` é montado por
`private.cardapio_montar_publicacao()`, que é **o único lugar que decide o que
o cliente enxerga**. O que não for montado lá não existe para o portal:
rascunho, nota interna, pendência, fonte, alegação a conferir, custo, margem e
usuário não passam.

Todas as tabelas ficam com RLS ligado e `revoke all` para `anon` e
`authenticated`. O painel lê pelas views `app_cardapio_*`, com o mesmo portão
`usuario_pode_acessar_pagina('cardapio.html')` das outras rotinas, e escreve
pelas RPCs `security definer`. Nenhuma view toca `auth.users`: o nome de quem
editou sai de `private.nome_exibicao_usuario(uuid)`.

O navegador recebe apenas a chave anônima, que já é pública no painel.

### Testes de segurança a rodar depois de aplicar a migration

```sql
-- 1. Leitura anônima do catálogo publicado: DEVE funcionar
set role anon;  select versao from public.cardapio_publico;

-- 2. Leitura anônima do rascunho: DEVE falhar
set role anon;  select * from public.cardapio_produto;              -- permission denied
set role anon;  select * from public.app_cardapio_produtos;         -- permission denied

-- 3. Escrita anônima: DEVE falhar
set role anon;  select public.cardapio_publicar(null);              -- permission denied
set role anon;  update public.cardapio_produto set preco_centavos = 1;

-- 4. Usuário logado sem o papel da página: DEVE ver zero linhas nas views
--    app_cardapio_* e receber "Sem permissão" nas RPCs.
```

---

## 4. Operações do painel

| Situação | O que fazer | Precisa publicar? |
|---|---|---|
| Acabou um item | **Marcar esgotado** → dias ou **Indefinido** | Não. |
| Mudou o prazo | **Alterar prazo** na linha do produto esgotado | Não. |
| Voltou a ter | **Voltou a ter** na lista | Não. |
| Mudou preço | Editar → Salvar rascunho → **Publicar** | Sim. |
| Foto nova | Editar → enviar foto → **Publicar** | Sim. |
| Item novo | Editar/criar em rascunho → **Publicar** | Sim. |
| Errou e quer voltar | **Versões publicadas** → Restaurar | A restauração já publica. |

O botão **Publicar** atualiza a versão que o site e o QR consultam. O selo
**Alterações em rascunho** identifica fichas que o cliente já pode ver em uma
versão anterior. A cópia de contingência dos arquivos do site segue o
procedimento abaixo.

A tela mostra qual versão do banco está ativa, quantos produtos foram
alterados desde a publicação e quantos têm campo a conferir. Antes de publicar,
aparece o resumo do que muda.

**Edição concorrente:** `cardapio_salvar_produto` recebe o `atualizado_em` que
a tela carregou. Se alguém salvou nesse meio-tempo, o salvamento é recusado com
`EDICAO_CONCORRENTE` e a tela manda recarregar, em vez de sobrescrever em
silêncio.

**Publicação que falha:** a transação não confirma e a versão ativa continua
intacta. Catálogo vazio também é recusado.

---

## 5. Publicação usada no site

Edite no painel e clique em **Publicar** depois da revisão alimentar exigida.
Confira o site em português e inglês. A versão publicada chega a quem abre
o cardápio e pode ser oferecida a quem volta para uma aba antiga. Textos
alterados sem tradução atualizada aparecem em português no menu em inglês.

Para renovar a cópia de contingência e o HTML pré-renderizado do próximo
deploy, rode `scripts/cardapio/exportar_snapshot.py --do-banco`. Em seguida,
rode `site/tools/cardapio/prerenderizar.py` e as verificações de assets e
CSP do site. Essa cópia vem da mesma publicação ativa. Se a leitura falhar
no navegador, ela aparece com um aviso para conferir com a equipe.

Pela decisão de 22/10/2026, alterações editoriais também seguem para o Google
pela rotina existente de prévia e publicação de FoodMenus. Use como
`--origem` a exportação da publicação ativa. A importação inicial de 11/12
preservou o catálogo público, sem alteração no Google.

## 6. Percurso do QR e atribuição

O QR das mesas segue este caminho, por decisão do proprietário de 22/09/2026:

```text
QR das mesas → /qr/ → home com origem qr_code → botão Cardápio → /cardapio/
```

A publicação do cardápio próprio mudou o destino do botão. O redirecionamento
continua abrindo a home. Em 25/11/2026, o proprietário esclareceu que os únicos
QRs em uso estão nas mesas. O endereço de QR de entrada preparado anteriormente,
`/cardapio/?utm_source=qr_code&utm_medium=offline&utm_campaign=cardapio_entrada`,
não comprova material instalado ou em uso. Se outro material for utilizado no
futuro, sua campanha deverá ficar separada no Analytics.

Atribuição real de anúncio, Maps e QR precisa ser preservada no percurso.
Usar `sf_origin` como contexto de navegação e `sf_cta` para a posição do botão.
As UTMs artificiais de navegação interna foram removidas em 06/10; não criar
`utm_source=site` e `utm_medium=organic` nos links internos.

O plano antigo de setembro que mantinha o Hubt e previa uma futura virada
fica no histórico Git. O almoço executivo também deve seguir o inventário e
os links atuais do site; o plano antigo não comprova uma dependência atual
do Hubt.

---

## 7. Scripts

Em `scripts/cardapio/`:

| Script | O que faz |
|---|---|
| `catalogo_inicial.py` | A reconciliação das três fontes, com proveniência e estado de revisão por campo. Gera `catalogo_inicial.json`. Valida: 78 publicáveis (81 até 22/10/2026), nenhum adicional mais caro que o produto, porção divergente sem texto, declaração alimentar sem fonte. |
| `gerar_migration.py` | `catalogo_inicial.json` → migration de carga. Com `--realinhar ARQUIVO`, gera uma migration nova que realinha o rascunho do banco, preserva foto enviada pelo painel e arquiva os produtos de `RETIRADOS`, sem mexer no estado nem publicar. |
| `exportar_snapshot.py` | `--do-banco` lê a publicação ativa e regenera a cópia de contingência. O modo de arquivo atende às fontes históricas. Recusa campos internos no resultado. |
| `gerar_conferencia.py` | Gera `docs/CARDAPIO_CONFERENCIA.md`. |

A montagem do SQL define o conteúdo público. A cópia de contingência
acompanha a publicação ativa.

Use as informações confirmadas pelo proprietário e registre o peso da
porção. Os símbolos representam o prato completo. A porção de Pasteizinhos
sai com um único recheio, escolhido pelo cliente.

---

## 8. Teste do portal

`site/tools/cardapio/teste-aceitacao.html` roda 37 verificações no navegador
contra `/cardapio/`:

```bash
cd site && python -m http.server 8777
# abrir http://127.0.0.1:8777/tools/cardapio/teste-aceitacao.html
```

Cobre o que não pode regredir: os 78 registros na página; nome, preço, porção e
descrição na própria listagem; adicional nunca como preço; faixa de preço nas
variantes; porção divergente sem número; nenhuma etiqueta “sem glúten” ou
“vegano” publicada; nenhum “serve N pessoas”; atalhos de categoria; busca sem
acento e por sinônimo; termo de restrição alimentar mandando falar com a
equipe; detalhe com endereço próprio, Voltar do navegador e volta na mesma
posição; ausência de carrinho, seleção, subtotal e finalizar.
