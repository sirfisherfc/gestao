begin;

-- O BB pode completar Detalhes depois do primeiro extrato. Reaproveitar
-- a chave gravada preserva o histórico e o ON CONFLICT da importação.
-- Mantemos as duas conferências de saldo e o tratamento dos fundos.
create or replace function private.parse_bb(p_linhas jsonb)
returns table (
  linha integer,
  data date, data_raw text, lancamento text, detalhes text,
  n_documento text, valor numeric, tipo_lancamento text,
  dedup_hash text, data_ref date, motivo text, ignorar boolean
)
language sql
stable
set search_path = pg_catalog, pg_temp
as $function$
  with base as (
    select
      t.ord::integer as linha,
      private.campo_csv(t.linha_json, 'Data') as data_raw,
      private.campo_csv(t.linha_json, 'Lançamento') as lancamento,
      private.campo_csv(t.linha_json, 'Detalhes') as detalhes,
      private.campo_csv(t.linha_json, 'N° documento') as n_documento,
      private.campo_csv(t.linha_json, 'Valor') as valor_raw,
      private.campo_csv(t.linha_json, 'Tipo Lançamento') as tipo_lancamento
    from jsonb_array_elements(p_linhas) with ordinality as t(linha_json, ord)
  ), conv as (
    select
      b.*,
      private.parse_data_br(b.data_raw) as data_conv,
      private.parse_valor_bb(b.valor_raw) as valor_conv,
      coalesce(
        b.lancamento in ('Saldo Anterior', 'Saldo do dia', 'S A L D O'),
        false
      ) as eh_saldo
    from base b
  ), originais as (
    select
      c.*,
      case
        when c.valor_conv < 0
         and c.lancamento in ('Aplicação Fundo BB', 'BB RF LP Selic')
        then md5(
          coalesce(to_char(c.data_conv, 'YYYY-MM-DD'), 'None') ||
          '|FUNDO_BB_RF_LP_SELIC|' ||
          coalesce(to_char(c.valor_conv, 'FM999999999999990.00'), 'None')
        )
        else md5(
          coalesce(c.data_raw, 'None') || '|' ||
          coalesce(c.lancamento, 'None') || '|' ||
          coalesce(c.n_documento, 'None') || '|' ||
          coalesce(to_char(c.valor_conv, 'FM999999999999990.00'), 'None') || '|' ||
          coalesce(c.detalhes, 'None')
        )
      end as hash_original
    from conv c
  ), pares as (
    -- Conte todas as combinações antes de olhar os detalhes. Duas linhas
    -- no arquivo ou no histórico impedem a associação por documento.
    select
      h.linha, b.dedup_hash, b.detalhes as anteriores,
      count(*) over (
        partition by h.data_conv, h.lancamento, h.n_documento, h.valor_conv
      ) as quantidade
    from originais h
    join public.raw_bb b
      on b.data = h.data_conv and b.lancamento = h.lancamento
     and b.n_documento = h.n_documento and b.valor = h.valor_conv
    where not h.eh_saldo
      and h.n_documento ~ '^[0-9]*[1-9][0-9]*$'
      and h.valor_conv <> 0
      and exists (
        select 1 from public.fonte_financeira f
        where f.chave = 'bb' and f.ativa and f.conta_id = b.conta_id
      )
  ), com_hash as (
    -- A mesma chave serve para reconstruir o saldo, contar e inserir.
    -- Uma reexportação pode chegar em qualquer ordem.
    select h.*, coalesce(p.dedup_hash, h.hash_original) as hash_conv
    from originais h
    left join pares p on p.linha = h.linha
      and p.quantidade = 1
      and (p.anteriores is null) <> (h.detalhes is null)
  ), conferencia as (
    select
      count(*) filter (where h.lancamento = 'Saldo Anterior') as qtd_abertura,
      count(*) filter (where h.lancamento = 'S A L D O') as qtd_fechamento,
      max(h.valor_conv) filter (where h.lancamento = 'Saldo Anterior') as saldo_abertura,
      max(h.valor_conv) filter (where h.lancamento = 'S A L D O') as saldo_fechamento,
      max(h.data_conv) filter (where h.lancamento = 'S A L D O') as data_fechamento,
      sum(h.valor_conv) filter (where not h.eh_saldo) as movimentos,
      min(h.linha) as primeira_linha
    from com_hash h
  ), saldo_base as (
    select si.saldo, si.data_base
    from public.saldo_inicial si
    where lower(si.conta) = 'bb'
    order by si.data_base desc nulls last
    limit 1
  ), novos_arquivo as (
    select distinct on (h.hash_conv)
      h.data_conv, h.valor_conv, h.hash_conv, h.linha
    from com_hash h
    where not h.eh_saldo
      and h.data_conv is not null
      and h.valor_conv is not null
    order by h.hash_conv, h.linha
  ), saldo_reconstruido as (
    select
      sb.data_base,
      sb.saldo
        + coalesce((
            select sum(b.valor)
            from public.raw_bb b
            where b.data > sb.data_base
              and b.data <= x.data_fechamento
          ), 0)
        + coalesce((
            select sum(n.valor_conv)
            from novos_arquivo n
            where n.data_conv > sb.data_base
              and n.data_conv <= x.data_fechamento
              and not exists (
                select 1 from public.raw_bb b where b.dedup_hash = n.hash_conv
              )
          ), 0) as saldo
    from saldo_base sb
    cross join conferencia x
    where x.data_fechamento > sb.data_base
  )
  select
    h.linha,
    h.data_conv, h.data_raw, h.lancamento, h.detalhes,
    h.n_documento, h.valor_conv, h.tipo_lancamento,
    h.hash_conv as dedup_hash,
    h.data_conv as data_ref,
    case
         when h.linha = x.primeira_linha and h.lancamento = 'Saldo Anterior'
          and jsonb_array_length(p_linhas) = 1 and h.valor_conv is not null
           then 'o extrato traz apenas o saldo anterior. Baixe outro CSV quando houver movimentações.'
         when h.linha = x.primeira_linha
          and (x.qtd_abertura <> 1 or x.qtd_fechamento <> 1)
           then 'extrato deve conter exatamente um Saldo Anterior e um S A L D O'
         when h.linha = x.primeira_linha
          and (x.saldo_abertura is null or x.saldo_fechamento is null)
           then 'saldo anterior ou saldo final inválido'
         when h.linha = x.primeira_linha
          and abs(x.saldo_abertura + coalesce(x.movimentos, 0) - x.saldo_fechamento) > 0.01
           then 'saldo final não confere com saldo anterior + movimentos'
         when h.linha = x.primeira_linha
          and sr.saldo is not null
          and abs(sr.saldo - x.saldo_fechamento) > 0.01
           then 'saldo final do extrato não confere com o saldo BB reconstruído no painel'
         when h.eh_saldo then ''
         else array_to_string(array_remove(array[
           case when h.data_conv is null then 'data inválida' end,
           case when h.valor_conv is null then 'valor inválido' end,
           case when h.lancamento is null then 'lançamento ausente' end
         ], null), '; ')
    end as motivo,
    h.eh_saldo as ignorar
  from com_hash h
  cross join conferencia x
  left join saldo_reconstruido sr on true;
$function$;

comment on function private.parse_bb(jsonb) is
  'Extrato BB com conferência de saldo. Reconhece detalhes preenchidos depois quando o documento identifica um único movimento equivalente.';

commit;
