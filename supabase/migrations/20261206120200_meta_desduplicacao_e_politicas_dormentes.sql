-- Auditoria de segurança de 06/12/2026 (regras B2, B4, B8 e A4 do manual).
--
-- 1. public.app_meta_desduplicacao (criada pelo SQL avulso
--    reservas/supabase/meta-desduplicacao.sql) executava como dono, não
--    conferia papel e tinha SELECT para authenticated: qualquer conta com
--    login lia reservas por dia e o estado da fila de eventos da Meta. Ela
--    não tem consumidor na API; a conferência é feita no SQL Editor. Passa a
--    security_invoker e perde o SELECT dos papéis da Data API. O SQL Editor
--    (postgres) e o papel de leitura continuam lendo.
-- 2. Seis políticas "to public using (true)" em tabelas financeiras estavam
--    inativas só porque nenhum papel da API tem SELECT nelas; um grant por
--    engano exporia as tabelas inteiras. O painel lê esses dados pelas funções
--    admin_listar_*, que conferem o papel. As políticas saem; as tabelas
--    continuam com RLS ligado, o que nega tudo à API por padrão.
-- 3. As tabelas de backup de 29/06/2026 saem do schema exposto public para
--    o private, com os dados intactos.

do $migration$
begin
  if to_regclass('public.app_meta_desduplicacao') is not null then
    execute 'alter view public.app_meta_desduplicacao set (security_invoker = true)';
    execute 'revoke all privileges on public.app_meta_desduplicacao '
            'from public, anon, authenticated, service_role';
  end if;
end;
$migration$;

do $migration$
declare
  v record;
begin
  for v in
    select * from (values
      ('feriado', 'prem_sel_fer'),
      ('meta_mensal', 'prem_sel_meta'),
      ('parametros', 'prem_sel_param'),
      ('peso_dia_semana', 'prem_sel_peso'),
      ('recebimento_regra', 'receb_sel'),
      ('saldo_inicial', 'saldo_sel')
    ) as t(tabela, politica)
  loop
    if to_regclass(format('public.%I', v.tabela)) is not null then
      execute format('drop policy if exists %I on public.%I', v.politica, v.tabela);
    end if;
  end loop;
end;
$migration$;

do $migration$
declare
  v_tabela text;
begin
  foreach v_tabela in array array['backup_grants_20260629', 'backup_policies_20260629']
  loop
    if to_regclass(format('public.%I', v_tabela)) is not null
       and to_regclass(format('private.%I', v_tabela)) is null then
      execute format('alter table public.%I set schema private', v_tabela);
    end if;
    if to_regclass(format('private.%I', v_tabela)) is not null then
      execute format('revoke all privileges on private.%I from public, anon, authenticated', v_tabela);
    end if;
  end loop;
end;
$migration$;

do $validation$
begin
  if to_regclass('public.app_meta_desduplicacao') is not null
     and (has_table_privilege('authenticated', 'public.app_meta_desduplicacao', 'SELECT')
          or has_table_privilege('anon', 'public.app_meta_desduplicacao', 'SELECT')) then
    raise exception 'app_meta_desduplicacao continua legivel pela Data API';
  end if;
  if exists (
    select 1
    from pg_policy pol
    join pg_class c on c.oid = pol.polrelid
    join pg_namespace n on n.oid = c.relnamespace
    where n.nspname = 'public'
      and c.relname in ('feriado', 'meta_mensal', 'parametros', 'peso_dia_semana',
                        'recebimento_regra', 'saldo_inicial')
      and 0 = any (pol.polroles)
      and pg_get_expr(pol.polqual, pol.polrelid) = 'true'
  ) then
    raise exception 'politica using (true) para public continua nas tabelas financeiras';
  end if;
end;
$validation$;
