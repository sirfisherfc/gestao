# Importação de dados

> **Existe um segundo caminho: a página `importar.html`.** As três fontes Stone
> (extrato, vendas e recebíveis) também podem ser carregadas pelo site, sem
> Python nem `.env`, de qualquer computador ou do celular. Ela grava nas mesmas
> tabelas, com as mesmas chaves de dedup, então os dois caminhos convivem e o
> mesmo arquivo não duplica linha.
>
> **Ao mudar regra de parse/validação/dedup destes módulos, mudar também o
> espelho em SQL** (`private.parse_stone_*` e helpers, criados em
> `supabase/migrations/20260751000000_importacao_web_stone.sql`). O ponto mais
> sensível é o `dedup_hash` do extrato: ele é o md5 de uma f-string, e f-string
> de `None` vira o literal `"None"` — o SQL reproduz isso com
> `coalesce(campo, 'None')`. Se as duas pontas divergirem, o mesmo arquivo gera
> hash diferente nos dois caminhos e duplica.
>
> **Exceção do Extrato BB:** `Aplicação Fundo BB` pode reaparecer numa
> reexportação consolidada como `BB RF LP Selic`, inclusive com outro número
> de documento. Para esses dois rótulos de débito, web e Python usam a mesma
> identidade canônica por data e valor. A regra foi criada na migration
> `20260801000000_bb_fundo_nao_duplica_reexportacao.sql`.
> A mesma migration tornou obrigatória a reconciliação interna do arquivo:
> `Saldo Anterior + movimentos = S A L D O`. Se faltar uma das duas linhas ou
> a conta não fechar, nenhuma linha é gravada.
> Desde a migration `20270101174141`, o painel e o Python consultam
> `private.parse_bb` antes de gravar. Se o BB preencher Detalhes depois,
> a função reconhece a chave anterior quando a data, o lançamento, o valor
> e o documento numérico diferente de zero identificam um único par na
> conta ativa. Uma das versões precisa ter Detalhes vazio. O modo
> `--dry-run` do Python continua local e valida apenas o arquivo.
> Na gravação, o saldo final também é comparado ao saldo BB que o painel
> terá após incorporar somente as linhas realmente novas. Essa segunda prova
> vale para períodos posteriores ao saldo-base cadastrado no sistema.

## Saldo BB e aplicação automática Rende Fácil

O CSV de conta corrente do BB pode encerrar com `S A L D O` zerado mesmo
quando o aplicativo mostra dinheiro disponível em **Conta-corrente + Rende
Fácil**. Os lançamentos `BB Rende Fácil` transferem recursos entre a conta
corrente e a aplicação automática; o saldo combinado do aplicativo tem
escopo diferente do saldo final desse CSV.

O adaptador `bb` mantém o saldo da conta corrente. Desde a migration
`20261104180315`, o adaptador `bb_rende_facil` usa os mesmos registros de
`raw_bb` para formar uma conta separada, **BB Rende Fácil**: débito na conta
corrente aumenta a aplicação; crédito de resgate reduz a aplicação. Ambos
participam do total do caixa. Contas zeradas continuam ocultas na lista.
O reconhecimento usa somente o tipo exato `BB Rende Fácil`, o vínculo da
conta BB de origem e a vigência configurada; não inclui outros fundos.

O proprietário confirmou em 04/11/2026 que a aplicação começou em outubro
com saldo anterior zero. A configuração inicial é saldo zero em 30/09/2026
e fonte vigente desde 01/10/2026. Os campos permanecem editáveis nos
parâmetros, inclusive para reconciliar posteriormente outro saldo-base.

O valor é reconstruído por aplicações menos resgates. Rendimentos e tributos
ausentes no CSV não são estimados; o resultado pode diferir do saldo líquido
resgatável do aplicativo. Para conferir essa diferença, usar o extrato da
aplicação. Preservar o CSV e seus movimentos: a contrapartida é derivada,
sem duplicar a importação. A classificação automática reconhece o produto
como transferência entre contas, fora da DRE, preservando ajustes manuais.

Referência: [BB Rende Fácil PJ](https://www.bb.com.br/site/investimentos/rende-facil-pj/).

## Preparação

Na raiz do repositório, instale as versões registradas:

```powershell
python -m pip install -r requirements.txt
```

Para uma importação real, forneça `DATABASE_URL` por variável de ambiente ou
por um arquivo `.env` local e ignorado pelo Git. Nunca registre credenciais no
repositório.

## Ponto de entrada único

`rodar_importacoes.bat` é o clique único para o dia a dia: varre
`%USERPROFILE%\Downloads` pelos padrões de nome de arquivo conhecidos (Stone
extrato/vendas/recebíveis, BB e BS Cash), chama `importar.py` para cada
arquivo encontrado e move o CSV importado para a respectiva pasta
`relatorio-*-old`. Um padrão sem arquivo correspondente é simplesmente
pulado; o processo só para se uma importação falhar. Cada carga roda com
`--sem-refresh-painel` e, ao final, o BAT dispara **um único**
`--somente-refresh-painel` — `refresh_painel()` reprocessa duas materialized
views e é caro, então não faz sentido repeti-lo por arquivo.

`importar.py` é o dispatcher: recebe um único CSV, detecta o tipo comparando
o cabeçalho do arquivo com o `CABECALHOS` de cada módulo (`01_importar_extrato_stone.py`,
`02_importar_vendas_stone.py`, `03_importar_recebiveis_stone.py`,
`04_importar_bb.py`, `05_importar_bs_cash.py`) e delega a leitura/gravação
para o módulo correspondente. Ele não duplica a lógica de parsing e
validação — cada módulo continua com suas próprias regras e pode ser
chamado diretamente também. Para adicionar uma nova origem no futuro, basta
criar um módulo seguindo o mesmo padrão (`CABECALHOS`, `COLUNAS`, `ler_csv`,
`resumo`, `gravar`) e registrá-lo em `REGISTRO`, em `importar.py`.

## Fluxo seguro

Execute primeiro com `--dry-run`. O arquivo inteiro é validado sem conexão com
o banco:

```powershell
python scripts/importacao/importar.py arquivo.csv --dry-run
```

Os importadores conferem:

- extensão, conteúdo e cabeçalhos do CSV;
- tipos de datas, números e chaves obrigatórias;
- período mínimo e máximo observado;
- vínculo canônico da unidade única e das contas mantido na tela de parâmetros;
- rejeições de linhas, com tolerância zero antes da gravação.

Uma gravação real exige que a fonte esteja ativa e vinculada a uma conta em
**Parâmetros → Fontes financeiras**. Não há fallback silencioso para nomes de
conta escritos nos scripts.

Os limites opcionais de período usam o formato `AAAA-MM-DD`:

```powershell
python scripts/importacao/importar.py arquivo.csv `
  --dry-run --periodo-inicio 2026-07-01 --periodo-fim 2026-07-31
```

Em uma carga real, inserção, recálculo de saldo e registro em `log_carga` são
uma única transação. O refresh do painel (`refresh_painel()`) é separado e
ocorre após o commit.

Atualização do painel:

- Uso manual de um arquivo (`python importar.py arquivo.csv`): o painel é
  atualizado ao final da carga, como antes.
- Fluxo em lote (`rodar_importacoes.bat`): cada carga usa
  `--sem-refresh-painel` e o painel é atualizado **uma vez só** no fim, via
  `python importar.py --somente-refresh-painel`. Se esse refresh final
  falhar, os dados já estão gravados (as cargas usam transação e
  deduplicação); basta refazer o refresh, rodando de novo
  `python importar.py --somente-refresh-painel` ou usando o botão de
  atualizar painel na tela de Despesas (admin).

## Códigos de saída

- `0`: concluído;
- `1`: erro inesperado ou de arquivo;
- `2`: validação recusou o CSV (inclui cabeçalho não reconhecido por nenhum
  importador, ou reconhecido por mais de um);
- `3`: falha operacional de dependência, banco ou refresh.

`13_importar_historico.py` permanece uma carga única e não é executado pelo
BAT nem pelo dispatcher.

O extrato da conta BS Cash (`05_importar_bs_cash.py`) é gravado por inteiro em
`raw_bs_cash`. A data inicial que participa do `fato_financeiro` é editável em
**Parâmetros > Fontes financeiras > Considerar desde**. Data vazia inclui todo
o histórico; isso evita levar para outra empresa o corte legado desta base.

## Importação por API

`api_stone_conciliacao.py` (arquivo de conciliação Stone) e
`api_bb_extrato.py` (extrato BB) baixam os arquivos pelas APIs dos bancos para
`scripts/importacao/api-*/`, ignorada pelo Git, sem gravar no banco. Ambos
aceitam `--verificar` para testar as credenciais.

`api_stone_recebiveis.py` lê esses XML e grava `raw_stone_recebiveis` com a
mesma chave, as mesmas convenções e o mesmo `importar_registros` do CSV de
recebíveis; os dois caminhos convivem sem duplicar. `--baixar` busca antes os
dias que faltam e `--dry-run` compara com o painel sem gravar. Não entra no
BAT nem no dispatcher: roda todo dia pelo GitHub Actions
(`.github/workflows/importacao-diaria.yml`). Cada dia processado, com erro ou
não, fica em `integracao_execucao` (`integracao_log.py`) e aparece em
Status > Integrações automáticas.

`api_stone_pix.py` cuida do Pix recebido por `stone-webhook`.
`api_stone_vendas.py` importa cartão XML e Pix do mesmo dia, com identificadores
compatíveis com o CSV. `api_stone_baixas.py` baixa parcelas de vendas antigas
com liquidação comprovada, sem alterar valores/taxas da captura e com auditoria.
Voucher e link de pagamento ficam separados por decisão do proprietário.

`api_stone_rotina.py` orquestra datas pendentes desde21/10/2026, sem repetir
pedidos já reservados. `--somente-cache` recupera arquivos privados sem rede
bancária; `--saude` e `--dry-run` só leem e dispensam chave Stone. O fechamento
fica no Status, com prazo até23h59 deD+1 em Fortaleza e conferência por etapa,
incluindo dias sem movimento. `--recuperar-downloads` permite GET limitado do
endereço Pix já recebido; não equivale a repetir o POST da solicitação.
Aquisição e retomada agendadas usam `--atraso-como-aviso` para registrar os
dias pendentes. A verificação diária `--saude` mantém saída de erro por atraso;
execução manual também retorna erro por atraso por padrão. Erros que interrompem
a rodada continuam falhando no GitHub. HTTP 400 exige revisar o pedido e a
recuperação manual; o controle continua impedindo sua repetição automática.
Agenda, validações, guardas e limitações: `docs/INTEGRACAO_API_BANCOS.md`.

### Extrato Stone pelo Meu Pluggy

`python scripts/importacao/conectar_pluggy.py` abre a autorização local do
Meu Pluggy e salva os IDs no `.env` ignorado. A página local só é necessária
para conectar; a rotina diária roda online no GitHub Actions com o PC desligado.

`api_pluggy.py --verificar --catalogar` confere o acesso e gera catálogo de
contas privado. `api_pluggy_stone.py --dry-run` confere movimentos/saldo sem
gravar. A execução sem esse argumento usa a conta explicitamente mapeada,
deduplica e importa o extrato. Resultado em **Status > Integrações automáticas**.
Após a virada, CSV novo desse período é recusado para impedir duplicidade.
Regras, configuração e limitações em `docs/INTEGRACAO_API_BANCOS.md`.
