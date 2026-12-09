-- Lista administrativa com busca e ordenação antes da paginação.
-- security_invoker mantém a policy de leitura da tabela reservations.
create or replace view public.app_reservas_lista
with (security_invoker = true) as
select
  r.id,
  r.public_code,
  r.reservation_date,
  r.reservation_time,
  r.party_size,
  r.status,
  r.source,
  r.openai_oppref,
  r.utm_source,
  r.utm_campaign,
  r.chatgpt_campaign_id,
  r.customer_name_snapshot collate pg_catalog."und-x-icu" as customer_name_snapshot,
  r.customer_phone_snapshot,
  r.customer_notes collate pg_catalog."und-x-icu" as customer_notes,
  r.created_at,
  (case
    when nullif(r.openai_oppref, '') is not null then 'ChatGPT Ads'
    when nullif(r.utm_source, '') is not null then r.utm_source
    when r.source = 'admin' then 'Painel'
    else 'Site'
  end) collate pg_catalog."und-x-icu" as origin_label,
  concat_ws(' ', r.customer_name_snapshot, r.customer_phone_snapshot, r.public_code) as search_text
from public.reservations r;

revoke all on public.app_reservas_lista from public, anon, authenticated, service_role;
grant select on public.app_reservas_lista to authenticated;

comment on view public.app_reservas_lista is
  'Lista do painel de reservas. Aplica o RLS de public.reservations e fornece a origem exibida e o texto de busca para paginação.';

notify pgrst, 'reload schema';
