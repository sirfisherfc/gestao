-- O tipo date aceita anos com mais de quatro dígitos. Valida somente novas
-- datas para permitir a correção de reservas antigas sem reescrever dados.
create or replace function private.validar_data_reserva()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if tg_op = 'UPDATE' and new.reservation_date is not distinct from old.reservation_date then
    return new;
  end if;

  if new.reservation_date not between date '0001-01-01' and date '9999-12-31' then
    raise check_violation using message = 'Informe uma data de reserva válida, com ano de quatro dígitos.';
  end if;

  return new;
end;
$$;

revoke all on function private.validar_data_reserva() from public, anon, authenticated, service_role;

create or replace trigger trg_reservations_validate_date
before insert or update of reservation_date on public.reservations
for each row execute function private.validar_data_reserva();
