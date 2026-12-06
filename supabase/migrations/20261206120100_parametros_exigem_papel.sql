-- Auditoria de segurança de 06/12/2026 (regra B6 do manual).
--
-- app_configuracao_operacional() e parametro_valor() são definer e não
-- conferiam papel. O visitante anônimo lia pela API os parâmetros de negócio
-- com valores (bônus do gerente, saldo mínimo de caixa, limites de alerta).
--
-- Depois desta migration:
--   app_configuracao_operacional(): nome e código da unidade continuam
--     públicos, porque a tela de login os exibe. O campo parametros só vem
--     preenchido para quem tem papel ativo no painel, para service_role e para
--     conexões diretas ao banco; os demais recebem '{}'. O app-config.js
--     usa os valores padrão nesse caso e não guarda a resposta no cache.
--   parametro_valor(): a chamada direta pela API (/rpc/parametro_valor, ou
--     pelo GraphQL) exige papel ativo. Dentro das views app_* e das funções,
--     que já conferem o papel, nada muda. Restringir a checagem a esse caminho
--     evita chamar papel_usuario_atual() linha a linha nos relatórios.
-- O EXECUTE do anon sai também de parametro_valor; o de
-- app_configuracao_operacional continua (lista pública em 20261206120300).

create or replace function public.parametro_valor(p_chave text, p_padrao numeric)
returns numeric
language sql
stable
security definer
set search_path = pg_catalog, pg_temp
as $$
  select case
    when coalesce(current_setting('request.path', true), '')
           not in ('/rpc/parametro_valor', '/rpc/graphql')
      then v.valor
    when coalesce(auth.role(), '') not in ('anon', 'authenticated')
      then v.valor
    when public.papel_usuario_atual() is not null
      then v.valor
    else null::numeric
  end
  from (
    select coalesce(
      (select p.valor from public.parametros p where p.chave = p_chave),
      p_padrao
    ) as valor
  ) v;
$$;

revoke all privileges on table public.parametros from public, anon, authenticated;
revoke all privileges on function public.parametro_valor(text, numeric)
  from public, anon, authenticated;
grant execute on function public.parametro_valor(text, numeric) to authenticated, service_role;

do $migration$
begin
  if exists (select 1 from pg_roles where rolname = 'supabase_read_only_user') then
    grant execute on function public.parametro_valor(text, numeric)
      to supabase_read_only_user;
  end if;
end;
$migration$;

comment on function public.parametro_valor(text, numeric) is
  'Le um parametro numerico sem expor o catalogo public.parametros. '
  'Chamada direta pela API exige papel ativo no painel (20261206120100).';

create or replace function public.app_configuracao_operacional()
returns table (unidade_codigo text, unidade_nome text, parametros jsonb)
language sql
stable
security definer
set search_path = pg_catalog, pg_temp
as $$
  select
    public.unidade_principal_nome(),
    (select c.unidade_exibicao from public.configuracao_operacional c where c.singleton),
    case
      when coalesce(auth.role(), '') not in ('anon', 'authenticated')
        or public.papel_usuario_atual() is not null
        then coalesce((select jsonb_object_agg(p.chave, p.valor) from public.parametros p), '{}'::jsonb)
      else '{}'::jsonb
    end;
$$;

revoke all privileges on function public.app_configuracao_operacional()
  from public, anon, authenticated;
grant execute on function public.app_configuracao_operacional()
  to anon, authenticated, service_role;

comment on function public.app_configuracao_operacional() is
  'Unidade publica para a tela de login; parametros so para papel ativo, '
  'service_role ou conexao direta (20261206120100).';

do $validation$
begin
  if not (select p.prosecdef from pg_proc p
          where p.oid = 'public.parametro_valor(text,numeric)'::regprocedure)
     or not (select p.prosecdef from pg_proc p
             where p.oid = 'public.app_configuracao_operacional()'::regprocedure) then
    raise exception 'parametro_valor e app_configuracao_operacional devem permanecer SECURITY DEFINER';
  end if;
  if has_function_privilege('anon', 'public.parametro_valor(text,numeric)', 'EXECUTE') then
    raise exception 'anon nao pode executar parametro_valor';
  end if;
  if not has_function_privilege('authenticated', 'public.parametro_valor(text,numeric)', 'EXECUTE') then
    raise exception 'as views app_* dependem do EXECUTE de authenticated em parametro_valor';
  end if;
  if not has_function_privilege('anon', 'public.app_configuracao_operacional()', 'EXECUTE') then
    raise exception 'a tela de login perdeu a configuracao publica da unidade';
  end if;
  if has_column_privilege('anon', 'public.parametros', 'valor', 'SELECT')
     or has_column_privilege('authenticated', 'public.parametros', 'valor', 'SELECT') then
    raise exception 'parametros nao pode ter leitura direta pela Data API';
  end if;
end;
$validation$;
