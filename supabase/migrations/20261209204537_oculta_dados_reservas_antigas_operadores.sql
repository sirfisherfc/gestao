-- As policies restritivas mantêm os requisitos de acesso já existentes.
drop policy if exists reservations_operator_recent on public.reservations;
create policy reservations_operator_recent on public.reservations
as restrictive for select to authenticated
using (
  (select public.fn_is_admin())
  or reservation_date >= (statement_timestamp() at time zone 'America/Fortaleza')::date - 7
);

drop policy if exists customers_operator_recent on public.customers;
create policy customers_operator_recent on public.customers
as restrictive for select to authenticated
using (
  (select public.fn_is_admin())
  or exists (select 1 from public.reservations r where r.customer_id = customers.id)
);

drop policy if exists history_operator_recent on public.reservation_status_history;
create policy history_operator_recent on public.reservation_status_history
as restrictive for select to authenticated
using (
  (select public.fn_is_admin())
  or exists (select 1 from public.reservations r where r.id = reservation_status_history.reservation_id)
);

-- A view privada lê todo o histórico para montar a lista. A checagem de equipe
-- ativa e a projeção abaixo controlam as linhas e os campos devolvidos.
create or replace view private.reservas_lista_painel
with (security_barrier = true) as
select
  r.id, r.public_code, r.reservation_date, r.reservation_time,
  r.party_size, r.status, r.source,
  case when not access.hide_details then r.openai_oppref end as openai_oppref,
  case when not access.hide_details then r.utm_source end as utm_source,
  case when not access.hide_details then r.utm_campaign end as utm_campaign,
  case when not access.hide_details then r.chatgpt_campaign_id end as chatgpt_campaign_id,
  (case when not access.hide_details then r.customer_name_snapshot end)
    collate pg_catalog."und-x-icu" as customer_name_snapshot,
  case when not access.hide_details then r.customer_phone_snapshot end as customer_phone_snapshot,
  (case when not access.hide_details then r.customer_notes end)
    collate pg_catalog."und-x-icu" as customer_notes,
  r.created_at,
  (case
    when nullif(r.openai_oppref, '') is not null then 'ChatGPT Ads'
    when nullif(r.utm_source, '') is not null then r.utm_source
    when r.source = 'admin' then 'Painel'
    else 'Site'
  end) collate pg_catalog."und-x-icu" as origin_label,
  case when access.hide_details then r.public_code
    else concat_ws(' ', r.customer_name_snapshot, r.customer_phone_snapshot, r.public_code)
  end as search_text
from public.reservations r
cross join lateral (
  select r.reservation_date < (statement_timestamp() at time zone 'America/Fortaleza')::date - 7
    and not (select public.fn_is_admin()) as hide_details
) access
where (select public.fn_is_active_staff());

revoke all on private.reservas_lista_painel from public, anon, authenticated, service_role;
grant select on private.reservas_lista_painel to authenticated;

create or replace view public.app_reservas_lista
with (security_invoker = true) as
select
  id, public_code, reservation_date, reservation_time, party_size, status, source,
  openai_oppref, utm_source, utm_campaign, chatgpt_campaign_id, customer_name_snapshot,
  customer_phone_snapshot, customer_notes, created_at, origin_label, search_text
from private.reservas_lista_painel;

revoke all on public.app_reservas_lista from public, anon, authenticated, service_role;
grant select on public.app_reservas_lista to authenticated;

comment on view public.app_reservas_lista is
  'Lista da equipe ativa, com dados do cliente e texto livre ocultos ao operador para reservas com mais de sete dias.';

notify pgrst, 'reload schema';
