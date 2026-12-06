-- Auditoria de segurança de 06/12/2026 (regra B6 do manual).
--
-- O visitante anônimo podia executar 92 funções definer do schema public. A
-- maioria confere o papel por dentro, mas a proteção dependia só disso.
-- Causa: o Postgres dá EXECUTE a PUBLIC em toda função nova, e o privilégio
-- padrão do schema public ainda incluía anon. As revogações de 20260703160000
-- e 20260703170000 valeram para as funções daquela data; as criadas depois
-- voltaram a nascer abertas.
--
-- Esta migration:
-- 1. Tira PUBLIC e anon de toda função definer do public, exceto a lista
--    pública abaixo: reserva comum, cancelamento pelo link, Réveillon,
--    contador de visitas, revogação de consentimento e unidade da tela de
--    login. Quem recebia EXECUTE só por PUBLIC (authenticated, service_role,
--    supabase_read_only_user) recebe o grant explícito, para nada mudar para
--    eles: as views app_* dependem desse EXECUTE, porque o Postgres confere a
--    permissão de função de quem consulta a view.
-- 2. Nas funções de gatilho sai também o authenticated. O Postgres confere o
--    EXECUTE do gatilho só ao criá-lo, não quando ele dispara (testado numa
--    transação desfeita em 06/12/2026).
-- 3. Funções novas do postgres deixam de dar EXECUTE a PUBLIC. No public elas
--    nascem para authenticated, service_role e o papel de leitura; nos schemas
--    private e instagram_support seguem para PUBLIC, como antes. Função nova
--    que o anônimo precise chamar exige grant explícito na própria migration.
--
-- Antes de fechar, conferi que nenhuma política RLS aplicável ao anon, view
-- legível pelo anon ou função invoker executável pelo anon chama uma função
-- definer do public.

do $migration$
declare
  v record;
  v_auth boolean;
  v_srv boolean;
  v_ro boolean;
  v_tem_ro constant boolean := exists (
    select 1 from pg_roles where rolname = 'supabase_read_only_user'
  );
  v_publicas constant text[] := array[
    'app_configuracao_operacional',
    'fn_cancel_reservation_public',
    'fn_create_reservation',
    'fn_revoke_advertising_consent',
    'get_available_time_slots',
    'register_site_visit',
    'rv_create_prebooking',
    'rv_public_event',
    'rv_simulate'
  ];
begin
  for v in
    select p.oid,
           p.proname,
           format('%I.%I(%s)', n.nspname, p.proname,
                  pg_get_function_identity_arguments(p.oid)) as assinatura,
           p.prorettype in ('trigger'::regtype, 'event_trigger'::regtype) as gatilho
    from pg_proc p
    join pg_namespace n on n.oid = p.pronamespace
    where n.nspname = 'public'
      and p.prosecdef
      and p.prokind in ('f', 'p')
      and not exists (
        select 1 from pg_depend d
        where d.classid = 'pg_proc'::regclass
          and d.objid = p.oid
          and d.deptype = 'e'
      )
  loop
    v_auth := has_function_privilege('authenticated', v.oid, 'EXECUTE') and not v.gatilho;
    v_srv := has_function_privilege('service_role', v.oid, 'EXECUTE');
    v_ro := v_tem_ro and has_function_privilege('supabase_read_only_user', v.oid, 'EXECUTE');

    execute format('revoke execute on routine %s from public, anon', v.assinatura);
    if v.gatilho then
      execute format('revoke execute on routine %s from authenticated', v.assinatura);
    end if;

    if v.proname = any (v_publicas) and not v.gatilho then
      execute format('grant execute on routine %s to anon', v.assinatura);
    end if;
    if v_auth then
      execute format('grant execute on routine %s to authenticated', v.assinatura);
    end if;
    if v_srv then
      execute format('grant execute on routine %s to service_role', v.assinatura);
    end if;
    if v_ro then
      execute format('grant execute on routine %s to supabase_read_only_user', v.assinatura);
    end if;
  end loop;
end;
$migration$;

-- Privilégios padrão das funções futuras criadas pelo postgres.
alter default privileges for role postgres revoke execute on functions from public;
alter default privileges for role postgres in schema public revoke execute on functions from anon;
alter default privileges for role postgres in schema public
  grant execute on functions to authenticated, service_role;

do $migration$
declare
  v_schema text;
begin
  if exists (select 1 from pg_roles where rolname = 'supabase_read_only_user') then
    execute 'alter default privileges for role postgres in schema public '
            'grant execute on functions to supabase_read_only_user';
  end if;
  foreach v_schema in array array['private', 'instagram_support']
  loop
    if exists (select 1 from pg_namespace where nspname = v_schema) then
      execute format(
        'alter default privileges for role postgres in schema %I grant execute on functions to public',
        v_schema
      );
    end if;
  end loop;
end;
$migration$;

do $validation$
declare
  v_abertas text;
  v_publica text;
  v_essencial text;
begin
  select string_agg(p.proname, ', ' order by p.proname)
    into v_abertas
  from pg_proc p
  join pg_namespace n on n.oid = p.pronamespace
  where n.nspname = 'public'
    and p.prosecdef
    and has_function_privilege('anon', p.oid, 'EXECUTE')
    and p.proname <> all (array[
      'app_configuracao_operacional', 'fn_cancel_reservation_public',
      'fn_create_reservation', 'fn_revoke_advertising_consent',
      'get_available_time_slots', 'register_site_visit',
      'rv_create_prebooking', 'rv_public_event', 'rv_simulate'
    ])
    and not exists (
      select 1 from pg_depend d
      where d.classid = 'pg_proc'::regclass and d.objid = p.oid and d.deptype = 'e'
    );
  if v_abertas is not null then
    raise exception 'funcoes definer ainda executaveis pelo anon: %', v_abertas;
  end if;

  foreach v_publica in array array[
    'app_configuracao_operacional', 'fn_cancel_reservation_public',
    'fn_create_reservation', 'fn_revoke_advertising_consent',
    'get_available_time_slots', 'register_site_visit',
    'rv_create_prebooking', 'rv_public_event', 'rv_simulate'
  ]
  loop
    if exists (
      select 1 from pg_proc p join pg_namespace n on n.oid = p.pronamespace
      where n.nspname = 'public' and p.proname = v_publica
        and not has_function_privilege('anon', p.oid, 'EXECUTE')
    ) then
      raise exception 'funcao publica % perdeu o EXECUTE do anon', v_publica;
    end if;
  end loop;

  foreach v_essencial in array array[
    'usuario_tem_papel', 'usuario_pode_acessar_pagina', 'papel_usuario_atual',
    'parametro_valor', 'solicitar_refresh_painel', 'fn_is_admin'
  ]
  loop
    if exists (
      select 1 from pg_proc p join pg_namespace n on n.oid = p.pronamespace
      where n.nspname = 'public' and p.proname = v_essencial
        and not has_function_privilege('authenticated', p.oid, 'EXECUTE')
    ) then
      raise exception 'funcao % perdeu o EXECUTE de authenticated', v_essencial;
    end if;
  end loop;
end;
$validation$;
