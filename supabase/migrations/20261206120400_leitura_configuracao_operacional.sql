-- Complemento de 20261206120100: o revoke de app_configuracao_operacional()
-- tirou o EXECUTE que supabase_read_only_user recebia por PUBLIC. O papel de
-- leitura das auditorias volta a executar a função, como antes; a resposta
-- dele segue a mesma regra dos demais papéis sem JWT (conexão direta).

do $migration$
begin
  if exists (select 1 from pg_roles where rolname = 'supabase_read_only_user') then
    grant execute on function public.app_configuracao_operacional()
      to supabase_read_only_user;
    if not has_function_privilege('supabase_read_only_user',
                                  'public.app_configuracao_operacional()', 'EXECUTE') then
      raise exception 'papel de leitura sem EXECUTE em app_configuracao_operacional';
    end if;
  end if;
end;
$migration$;
