create or replace function private.registrar_comparecimento_pendente(
  p_reservation_id uuid, p_outcome text, p_note text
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

  perform public.fn_update_reservation_status(p_reservation_id, p_outcome, nullif(btrim(p_note), ''));
  return true;
end;
$$;

-- Versões anteriores do painel continuam podendo enviar apenas o desfecho.
create or replace function private.registrar_comparecimento_pendente(
  p_reservation_id uuid, p_outcome text
)
returns boolean
language sql
security invoker
set search_path = ''
as $$
  select private.registrar_comparecimento_pendente(p_reservation_id, p_outcome, null::text);
$$;

create or replace function public.fn_registrar_comparecimento_pendente(
  p_reservation_id uuid, p_outcome text, p_note text
)
returns boolean
language sql
security invoker
set search_path = ''
as $$
  select private.registrar_comparecimento_pendente(p_reservation_id, p_outcome, p_note);
$$;

revoke all on function private.registrar_comparecimento_pendente(uuid, text, text) from public, anon, authenticated, service_role;
revoke all on function public.fn_registrar_comparecimento_pendente(uuid, text, text) from public, anon, authenticated, service_role;
grant execute on function private.registrar_comparecimento_pendente(uuid, text, text) to authenticated;
grant execute on function public.fn_registrar_comparecimento_pendente(uuid, text, text) to authenticated;

notify pgrst, 'reload schema';
