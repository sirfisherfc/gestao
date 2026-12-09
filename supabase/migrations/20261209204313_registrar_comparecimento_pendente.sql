create or replace view public.app_reservas_comparecimento_pendente
with (security_invoker = true) as
select id, public_code, reservation_date, reservation_time, customer_name_snapshot, party_size
from public.reservations
where status = 'confirmada'
  and reservation_date >= (statement_timestamp() at time zone 'America/Fortaleza')::date - 7
  and reservation_date < (statement_timestamp() at time zone 'America/Fortaleza')::date;

revoke all on public.app_reservas_comparecimento_pendente from public, anon, authenticated, service_role;
grant select on public.app_reservas_comparecimento_pendente to authenticated;

create or replace function private.registrar_comparecimento_pendente(
  p_reservation_id uuid, p_outcome text
)
returns boolean
language plpgsql
security definer
set search_path = ''
as $$
begin
  if public.fn_is_active_staff() is not true then
    raise insufficient_privilege using message = 'Você não tem permissão para registrar comparecimento.';
  end if;

  if p_outcome is null or p_outcome not in ('compareceu', 'no_show') then
    raise invalid_parameter_value using message = 'Selecione Compareceu ou Não compareceu.';
  end if;

  -- A baixa feita em outro dispositivo deve prevalecer sobre uma tela desatualizada.
  perform 1 from public.app_reservas_comparecimento_pendente
  where id = p_reservation_id for update;
  if not found then
    return false;
  end if;

  perform public.fn_update_reservation_status(p_reservation_id, p_outcome, null::text);
  return true;
end;
$$;

create or replace function public.fn_registrar_comparecimento_pendente(
  p_reservation_id uuid, p_outcome text
)
returns boolean
language sql
security invoker
set search_path = ''
as $$
  select private.registrar_comparecimento_pendente(p_reservation_id, p_outcome);
$$;

revoke all on function private.registrar_comparecimento_pendente(uuid, text) from public, anon, authenticated, service_role;
revoke all on function public.fn_registrar_comparecimento_pendente(uuid, text) from public, anon, authenticated, service_role;
grant execute on function private.registrar_comparecimento_pendente(uuid, text) to authenticated;
grant execute on function public.fn_registrar_comparecimento_pendente(uuid, text) to authenticated;

comment on view public.app_reservas_comparecimento_pendente is
  'Reservas confirmadas dos sete dias anteriores, no calendário de Fortaleza, com RLS herdado de reservations.';

notify pgrst, 'reload schema';
