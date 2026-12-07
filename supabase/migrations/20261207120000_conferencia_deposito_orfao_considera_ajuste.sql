-- Depositos sem sangria marcada passam a considerar as justificativas da
-- mesma data, como os lotes ja faziam. O resumo acumulado ja as somava; so a
-- linha do deposito continuava exibindo a diferenca cheia. Nenhum dado e
-- escrito; a view mantem colunas, tipos e grants.

begin;

create or replace view public.app_conferencia_deposito_especie
with (security_barrier = true, security_invoker = false) as
with cfg as (
  select
    c.conferencia_deposito_desde as inicio,
    c.conta_deposito_id,
    c.deposito_descricao_padrao,
    c.fuso_horario,
    public.unidade_principal_nome() as unidade,
    greatest(1, public.parametro_valor('deposito_lote_intervalo_minutos', 10)::integer) as lote_minutos,
    greatest(0, public.parametro_valor('deposito_janela_anterior_dias', 1)::integer) as janela_anterior,
    greatest(0, public.parametro_valor('deposito_janela_posterior_dias', 2)::integer) as janela_posterior,
    greatest(0, public.parametro_valor('deposito_tolerancia_valor', 0.01)) as tolerancia
  from public.configuracao_operacional c
  where c.singleton
), marcadas as (
  select v.valor, v.depositada_em, v.depositada_por,
    case
      when lag(v.depositada_em) over (order by v.depositada_em) is null then 1
      when v.depositada_em - lag(v.depositada_em) over (order by v.depositada_em)
           > make_interval(mins => cfg.lote_minutos) then 1
      else 0
    end as abre_lote
  from public.venda_especie v
  cross join cfg
  where v.unidade = cfg.unidade
    and v.depositada_em is not null
    and v.valor > 0
    and (v.depositada_em at time zone cfg.fuso_horario)::date >= cfg.inicio
), numeradas as (
  select m.*,
    sum(m.abre_lote) over (
      order by m.depositada_em rows between unbounded preceding and current row
    ) as lote
  from marcadas m
), lotes as (
  select n.lote,
    (min(n.depositada_em) at time zone cfg.fuso_horario)::date as data_lote,
    min(n.depositada_em) as marcado_em,
    count(*)::int as qtd_sangrias,
    sum(n.valor)::numeric(14, 2) as marcado,
    private.nome_exibicao_usuario(
      (array_agg(n.depositada_por order by n.depositada_em))[1]
    ) as marcado_por_nome
  from numeradas n cross join cfg
  group by n.lote, cfg.fuso_horario
), depositos as (
  select e.id, e.data, e.valor
  from private.extrato_bancario_configuravel e
  cross join cfg
  where e.descricao ilike cfg.deposito_descricao_padrao
    and e.data >= cfg.inicio - cfg.janela_anterior
    and (cfg.conta_deposito_id is null or e.conta_id = cfg.conta_deposito_id)
), deposito_do_lote as (
  select distinct on (d.id) d.id, d.data, d.valor, l.lote
  from depositos d
  cross join cfg
  left join lotes l
    on d.data between l.data_lote - cfg.janela_anterior
                  and l.data_lote + cfg.janela_posterior
  order by d.id, abs(d.data - l.data_lote) nulls last, l.data_lote
), extrato as (
  select lote, count(*)::int as qtd_lancamentos,
         sum(valor)::numeric(14, 2) as extrato
  from deposito_do_lote where lote is not null group by lote
), orfaos as (
  select d.data, count(*)::int as qtd_lancamentos,
         sum(d.valor)::numeric(14, 2) as extrato
  from deposito_do_lote d where d.lote is null group by d.data
), ajustes as (
  select a.data, sum(a.valor)::numeric(14, 2) as ajuste
  from public.conferencia_deposito_ajuste a
  where a.desfeito_em is null group by a.data
)
select
  l.data_lote as data, l.marcado_em, l.marcado_por_nome, l.qtd_sangrias,
  l.marcado, coalesce(e.extrato, 0)::numeric(14, 2) as extrato,
  coalesce(e.qtd_lancamentos, 0) as qtd_lancamentos,
  coalesce(aj.ajuste, 0)::numeric(14, 2) as ajuste,
  (l.marcado - coalesce(e.extrato, 0) - coalesce(aj.ajuste, 0))::numeric(14, 2) as diferenca,
  case
    when abs(l.marcado - coalesce(e.extrato, 0) - coalesce(aj.ajuste, 0)) <= cfg.tolerancia
      then 'conferido'
    when coalesce(e.extrato, 0) = 0 then 'sem_extrato'
    when l.marcado - coalesce(e.extrato, 0) - coalesce(aj.ajuste, 0) > 0
      then 'falta_no_banco'
    else 'sobra_no_banco'
  end as status
from lotes l
cross join cfg
left join extrato e on e.lote = l.lote
left join ajustes aj on aj.data = l.data_lote
where public.usuario_pode_acessar_alguma_pagina(array['venda_especie.html'])

union all

select o.data, null::timestamptz, null::text, 0, 0::numeric(14, 2),
       o.extrato, o.qtd_lancamentos,
       coalesce(aj.ajuste, 0)::numeric(14, 2),
       (0 - o.extrato - coalesce(aj.ajuste, 0))::numeric(14, 2),
       case
         when abs(0 - o.extrato - coalesce(aj.ajuste, 0)) <= cfg.tolerancia
           then 'conferido'
         else 'sem_lote'
       end
from orfaos o
cross join cfg
left join ajustes aj on aj.data = o.data
where public.usuario_pode_acessar_alguma_pagina(array['venda_especie.html']);

revoke all privileges on public.app_conferencia_deposito_especie from public, anon;
grant select on public.app_conferencia_deposito_especie to authenticated;

commit;
