create or replace view public.app_reservas_comparecimento_pendente
with (security_invoker = true) as
select r.id, r.public_code, r.reservation_date, r.reservation_time, r.customer_name_snapshot, r.party_size
from public.reservations r
cross join (
  select (statement_timestamp() at time zone 'America/Fortaleza')::date as today,
         (statement_timestamp() - interval '1 hour') at time zone 'America/Fortaleza' as cutoff
) local_clock
where r.status = 'confirmada'
  and r.reservation_date >= local_clock.today - 7
  and (r.reservation_date, r.reservation_time) <= (local_clock.cutoff::date, local_clock.cutoff::time);

revoke all on public.app_reservas_comparecimento_pendente from public, anon, authenticated, service_role;
grant select on public.app_reservas_comparecimento_pendente to authenticated;

comment on view public.app_reservas_comparecimento_pendente is
  'Reservas confirmadas com hora marcada há pelo menos uma hora e data a partir de sete dias atrás, no fuso de Fortaleza.';

notify pgrst, 'reload schema';
