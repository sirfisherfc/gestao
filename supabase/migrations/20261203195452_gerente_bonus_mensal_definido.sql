-- Valores definidos pelo proprietário ficam privados e são cadastrados fora
-- do código. Meses sem decisão continuam usando a previsão calculada.
create table if not exists private.gerente_bonus_mensal_definido (
  mes date primary key check (mes = date_trunc('month', mes)::date),
  valor numeric(12,2) not null check (valor >= 0)
);
revoke all on private.gerente_bonus_mensal_definido from public, anon, authenticated;

create or replace view public.app_gerente_saldo_variacao
with (security_barrier = true, security_invoker = false) as
select b.ano_mes,
  round(100.0 * b.variacao_caixa / nullif(abs(b.saldo_anterior_liquido), 0::numeric), 1) as variacao_perc,
  coalesce((select a.valor from private.gerente_bonus_mensal_definido a where a.mes = b.mes),
    case when b.saldo_anterior_liquido is null then null::numeric
    else least(round(greatest(b.base_bonificacao, 0::numeric)
      * public.parametro_valor('bonus_gerente_percentual', 2::numeric) / 100::numeric, 2),
      public.parametro_valor('bonus_gerente_teto', 600::numeric)) end) as previsao_bonificacao,
  b.ajuste_nao_operacional, b.base_bonificacao
from public.bonificacao_base_mes b
where public.usuario_tem_papel(array['admin', 'socio', 'gerente']);

grant select on public.app_gerente_saldo_variacao to authenticated;
