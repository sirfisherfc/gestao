-- Ignore installations without the independent Reveillon module.
do $migration$
begin
  if to_regclass('public.rv_tables') is null or to_regclass('public.rv_bookings') is null
     or to_regprocedure('public.rv_require_admin()') is null then
    raise notice 'Reveillon module absent; migration skipped.';
    return;
  end if;
  execute $ddl$
-- Lugares bloqueados contam para o limite; null preserva o padrão das mesas existentes.
alter table public.rv_tables add column if not exists blocked_seats int check (blocked_seats is null or blocked_seats >= 0);

create or replace function public.rv_seats_used(p_event_id uuid, p_exclude_booking uuid default null)
returns int
language sql
stable
security definer
set search_path = public, pg_temp
as $$
  select (coalesce(sum(b.adults + b.children), 0) + (
    select coalesce(sum(coalesce(t2.blocked_seats, tt2.included_people)), 0)
    from public.rv_tables t2 join public.rv_table_types tt2 on tt2.id = t2.table_type_id
    where t2.event_id = p_event_id and t2.active and t2.blocked and tt2.counts_toward_limit
      and not exists (select 1 from public.rv_bookings bx where bx.id = p_exclude_booking
                      and bx.status = 'expirada' and bx.table_id = t2.id)
  ))::int
  from public.rv_bookings b
  join public.rv_tables t on t.id = b.table_id
  join public.rv_table_types tt on tt.id = t.table_type_id
  where b.event_id = p_event_id
    and tt.counts_toward_limit
    and (p_exclude_booking is null or b.id <> p_exclude_booking)
    and (b.status in ('sinal_pago', 'quitada')
         or (b.status = 'pre_reserva'
             and (b.hold_expires_at is null or b.hold_expires_at > now()
                  or exists (select 1 from public.rv_payments p where p.booking_id = b.id and p.voided_at is null))));
$$;

create or replace function public.rv_admin_set_table_block_seats(p_table_id uuid, p_blocked boolean, p_reason text, p_seats int)
returns void
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  t public.rv_tables%rowtype;
  tt public.rv_table_types%rowtype;
  v_seats int;
  v_used int;
  v_limit int;
begin
  perform public.rv_require_admin();
  select * into t from public.rv_tables where id = p_table_id for update;
  if not found then raise exception 'TABLE_NOT_FOUND: Mesa não encontrada.'; end if;
  select * into tt from public.rv_table_types where id = t.table_type_id;
  v_seats := coalesce(p_seats, tt.included_people);
  if p_blocked and (v_seats < 0 or v_seats > tt.max_people) then
    raise exception 'INVALID_INPUT: Informe entre 0 e % lugares.', tt.max_people;
  end if;
  perform 1 from public.rv_events where id = t.event_id for update;
  if p_blocked then
    perform public.rv_expire_due(p_table_id);
    if exists (select 1 from public.rv_bookings b where b.table_id = p_table_id and b.status in ('pre_reserva', 'sinal_pago', 'quitada')) then
      raise exception 'TABLE_HAS_BOOKING: Esta mesa tem reserva ativa. Mova ou cancele antes de bloquear.';
    end if;
    if tt.counts_toward_limit and t.active then
      select seat_limit into v_limit from public.rv_events where id = t.event_id;
      v_used := public.rv_seats_used(t.event_id) - case when t.blocked then coalesce(t.blocked_seats, tt.included_people) else 0 end;
      if v_limit is not null and v_used + v_seats > v_limit then
        raise exception 'SEAT_LIMIT: Restam % lugares para bloquear.', greatest(v_limit - v_used, 0);
      end if;
    end if;
  end if;
  update public.rv_tables set blocked = coalesce(p_blocked, false),
    block_reason = case when p_blocked then nullif(trim(coalesce(p_reason, '')), '') end,
    blocked_seats = case when p_blocked then v_seats else null end,
    negotiating = case when p_blocked then false else negotiating end,
    negotiation_note = case when p_blocked then null else negotiation_note end
  where id = p_table_id;
end;
$$;
revoke all on function public.rv_admin_set_table_block_seats(uuid, boolean, text, int) from public, anon;
grant execute on function public.rv_admin_set_table_block_seats(uuid, boolean, text, int) to authenticated, service_role;

create or replace function public.rv_admin_set_table_block(p_table_id uuid, p_blocked boolean, p_reason text default null)
returns void language plpgsql security definer set search_path = public, pg_temp as $$
begin
  perform public.rv_admin_set_table_block_seats(p_table_id, p_blocked, p_reason, null);
end;
$$;

create or replace function public.rv_staff_board(p_slug text default null)
returns jsonb
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_admin boolean;
  v_event_id uuid;
  v_result jsonb;
begin
  if not public.fn_is_active_staff() then
    raise exception 'FORBIDDEN: Acesso restrito à equipe.';
  end if;
  v_admin := public.fn_is_admin();
  v_event_id := public.rv_resolve_event(p_slug);
  if v_event_id is null then
    raise exception 'EVENT_NOT_FOUND: Evento não encontrado.';
  end if;

  perform public.rv_expire_due(null);

  select jsonb_build_object(
    'role', case when v_admin then 'admin' else 'operator' end,
    'now', now(),
    'event', jsonb_build_object(
      'id', e.id, 'slug', e.slug, 'name', e.name, 'starts_at', e.starts_at, 'ends_at', e.ends_at,
      'timezone', e.timezone, 'map', e.map, 'address', e.address
    ) || case when v_admin then jsonb_build_object(
      'whatsapp_templates', e.whatsapp_templates, 'whatsapp_number', e.whatsapp_number,
      'pix_key', e.pix_key, 'pix_key_type', e.pix_key_type, 'pix_holder', e.pix_holder,
      'balance_due_date', e.balance_due_date, 'hold_hours', e.hold_hours,
      'deposit_pct', e.deposit_pct, 'pix_discount_pct', e.pix_discount_pct
    ) else '{}'::jsonb end,
    'types', coalesce((
      select jsonb_agg(jsonb_build_object(
        'id', tt.id, 'code', tt.code, 'name', tt.name, 'color', tt.color,
        'min_people', tt.min_people, 'included_people', tt.included_people, 'max_people', tt.max_people,
        'max_infants', tt.max_infants
      ) order by tt.sort_order)
      from public.rv_table_types tt where tt.event_id = e.id), '[]'::jsonb),
    'tables', coalesce((
      select jsonb_agg(jsonb_build_object(
        'id', t.id, 'label', t.label, 'type_id', t.table_type_id,
        'x', t.x, 'y', t.y, 'w', t.w, 'h', t.h, 'rotation', t.rotation, 'shape', t.shape,
        'active', t.active, 'blocked', t.blocked, 'block_reason', t.block_reason,
        'blocked_seats', coalesce(t.blocked_seats, (select included_people from public.rv_table_types where id = t.table_type_id)),
        'negotiating', t.negotiating, 'negotiation_note', t.negotiation_note,
        'state', public.rv_table_live_state(t.id),
        'booking', (
          select jsonb_build_object(
            'id', b.id, 'public_code', b.public_code, 'status', b.status,
            'customer_name', b.customer_name, 'adults', b.adults, 'children', b.children,
            'infants', b.infants, 'customer_notes', b.customer_notes, 'internal_notes', b.internal_notes,
            'hold_expires_at', b.hold_expires_at
          ) || case when v_admin then jsonb_build_object(
            'customer_phone', b.customer_phone, 'customer_email', b.customer_email,
            'price', public.rv_price_for_booking(b.id)
          ) else '{}'::jsonb end
          from public.rv_bookings b
          where b.table_id = t.id and b.status in ('pre_reserva', 'sinal_pago', 'quitada')
          limit 1)
      ) order by t.sort_order, t.label)
      from public.rv_tables t where t.event_id = e.id), '[]'::jsonb)
  ) into v_result
  from public.rv_events e where e.id = v_event_id;

  return v_result;
end;
$$;

create or replace function public.rv_admin_summary(p_slug text default null)
returns jsonb
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_event_id uuid;
  v_result jsonb;
begin
  perform public.rv_require_admin();
  v_event_id := public.rv_resolve_event(p_slug);
  perform public.rv_expire_due(null);

  with bk as (
    select b.*, t.table_type_id, public.rv_price_for_booking(b.id) as pr
    from public.rv_bookings b join public.rv_tables t on t.id = b.table_id
    where b.event_id = v_event_id
  ), act as (
    select * from bk where status in ('pre_reserva', 'sinal_pago', 'quitada')
  ), by_type as (
    select tt.id, tt.code, tt.name, tt.color, tt.sort_order,
      (select count(*) from public.rv_tables t where t.table_type_id = tt.id and t.active) as tables_total,
      (select count(*) from public.rv_tables t where t.table_type_id = tt.id and t.active and t.blocked) as tables_blocked,
      tt.included_people * (select count(*) from public.rv_tables t where t.table_type_id = tt.id and t.active) as capacity,
      count(a.id) filter (where a.status in ('sinal_pago', 'quitada')) as sold,
      count(a.id) filter (where a.status = 'pre_reserva') as negotiating,
      coalesce(sum(a.adults + a.children) filter (where a.status in ('sinal_pago', 'quitada')), 0) as people_sold,
      coalesce(sum(a.adults + a.children), 0) as people_all,
      coalesce(sum(a.infants), 0) as infants,
      coalesce(sum(a.total_amount) filter (where a.status in ('sinal_pago', 'quitada')), 0) as total_sold,
      coalesce(sum(a.total_amount) filter (where a.status = 'pre_reserva'), 0) as total_negotiating
    from public.rv_table_types tt
    left join act a on a.table_type_id = tt.id
    where tt.event_id = v_event_id
    group by tt.id
  )
  select jsonb_build_object(
    'by_type', coalesce((select jsonb_agg(to_jsonb(bt) order by bt.sort_order) from by_type bt), '[]'::jsonb),
    'totals', jsonb_build_object(
      'bookings_active', (select count(*) from act),
      'bookings_sold', (select count(*) from act where status in ('sinal_pago', 'quitada')),
      'bookings_paid_in_full', (select count(*) from act where status = 'quitada'),
      'bookings_negotiating', (select count(*) from act where status = 'pre_reserva'),
      'deposit_incomplete', (select count(*) from act where status = 'pre_reserva' and (pr->>'paid_gross')::numeric > 0),
      'people_sold', (select coalesce(sum(adults + children), 0) from act where status in ('sinal_pago', 'quitada')),
      'people_all', (select coalesce(sum(adults + children), 0) from act),
      'children', (select coalesce(sum(children), 0) from act),
      'infants', (select coalesce(sum(infants), 0) from act),
      'capacity', (select coalesce(sum(capacity), 0) from by_type),
      'seat_limit', (select e.seat_limit from public.rv_events e where e.id = v_event_id),
      'seats_used', public.rv_seats_used(v_event_id),
      'seats_blocked', (select coalesce(sum(coalesce(t.blocked_seats, tt.included_people)), 0) from public.rv_tables t join public.rv_table_types tt on tt.id = t.table_type_id where t.event_id = v_event_id and t.active and t.blocked and tt.counts_toward_limit),
      'bistro_capacity', (select coalesce(sum(capacity), 0) from by_type where code in (select tt.code from public.rv_table_types tt where tt.event_id = v_event_id and not tt.counts_toward_limit)),
      'bistro_people', (select coalesce(sum(people_all), 0) from by_type where code in (select tt.code from public.rv_table_types tt where tt.event_id = v_event_id and not tt.counts_toward_limit)),
      'total_sold', (select coalesce(sum(total_amount), 0) from act where status in ('sinal_pago', 'quitada')),
      'total_negotiating', (select coalesce(sum(total_amount), 0) from act where status = 'pre_reserva'),
      'received', (select coalesce(sum((pr->>'paid_net')::numeric), 0) from act),
      'received_on_cancelled', (select coalesce(sum((pr->>'paid_net')::numeric), 0) from bk where status in ('cancelada', 'expirada')),
      'to_receive', (select coalesce(sum((pr->>'balance')::numeric), 0) from act where status in ('sinal_pago', 'quitada')),
      'to_receive_pix', (select coalesce(sum((pr->>'balance_pix')::numeric), 0) from act where status in ('sinal_pago', 'quitada')),
      'consumption_committed', (select coalesce(sum(consumption_total), 0) from act where status in ('sinal_pago', 'quitada')),
      'consumption_negotiating', (select coalesce(sum(consumption_total), 0) from act where status = 'pre_reserva'),
      'children_discounts', (select coalesce(sum((pr->>'children_discount')::numeric), 0) from act),
      'manual_discounts', (select coalesce(sum((pr->>'manual_discount')::numeric), 0) from act),
      'pix_discounts', (select coalesce(sum((pr->>'paid_gross')::numeric - (pr->>'paid_net')::numeric), 0) from act),
      'by_method', coalesce((select jsonb_object_agg(m.method, m.total) from (
          select p.method, sum(p.amount) as total from public.rv_payments p
          join act on act.id = p.booking_id where p.voided_at is null group by p.method) m), '{}'::jsonb)
    )
  ) into v_result;

  return v_result;
end;
$$;

$ddl$;
end;
$migration$;
