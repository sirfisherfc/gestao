-- Auditoria de segurança de 06/12/2026 (regras B3 e A4 do manual).
--
-- Qualquer conta Google com login (papel authenticated, mesmo sem perfil no
-- painel) podia executar duas funções definer que não conferem papel:
--   recalcular_saldo_fechamento(date, date, integer): reescreve ou apaga as
--     linhas de saldo_fechamento_mensal do período recebido; com datas nulas,
--     apaga todas.
--   refresh_painel(): reprocessa todas as materialized views sem limite de
--     tempo; chamadas seguidas sobrecarregam o banco.
-- 20260921030000 já tinha tirado o anon e registrado esta pendência.
--
-- Quem continua chamando, sem depender deste EXECUTE:
--   - importadores Python e a fila de recálculo: conectam como postgres, o dono;
--   - solicitar_refresh_painel(): definer, confere admin ou a página
--     importar.html e chama refresh_painel() como dono;
--   - scripts com chave de serviço: service_role mantém o EXECUTE.
-- Nenhuma página nem Edge Function chama as duas funções pela API.

revoke all privileges on function public.recalcular_saldo_fechamento(date, date, integer)
  from public, anon, authenticated;
revoke all privileges on function public.refresh_painel()
  from public, anon, authenticated;
grant execute on function public.recalcular_saldo_fechamento(date, date, integer) to service_role;
grant execute on function public.refresh_painel() to service_role;

do $validation$
begin
  if has_function_privilege('authenticated', 'public.recalcular_saldo_fechamento(date,date,integer)', 'EXECUTE')
     or has_function_privilege('anon', 'public.recalcular_saldo_fechamento(date,date,integer)', 'EXECUTE')
     or has_function_privilege('authenticated', 'public.refresh_painel()', 'EXECUTE')
     or has_function_privilege('anon', 'public.refresh_painel()', 'EXECUTE') then
    raise exception 'recalculo e refresh do painel continuam ao alcance da Data API';
  end if;
  if not has_function_privilege('service_role', 'public.refresh_painel()', 'EXECUTE')
     or not has_function_privilege('authenticated', 'public.solicitar_refresh_painel()', 'EXECUTE') then
    raise exception 'caminhos autorizados de atualizacao do painel perderam EXECUTE';
  end if;
end;
$validation$;
