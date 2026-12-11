-- Prazo de estoque em dias corridos, com retorno a meia-noite em Fortaleza.
-- Registros anteriores com estoque indisponivel ficam sem prazo.
alter table public.cardapio_produto
  add column if not exists indisponivel_ate timestamptz;

alter table public.cardapio_disponibilidade_log
  add column if not exists indisponivel_ate timestamptz;

comment on column public.cardapio_produto.indisponivel_ate is
  'Instante de retorno automatico do produto indisponivel. NULL significa prazo indefinido.';

comment on column public.cardapio_disponibilidade_log.indisponivel_ate is
  'Instante de retorno previsto quando a mudanca de disponibilidade foi registrada.';

create or replace function private.cardapio_montar_publicacao()
returns jsonb
language plpgsql
stable
security definer
set search_path = pg_catalog, public
as $function$
declare
  v_produtos jsonb;
  v_categorias jsonb;
  v_avisos jsonb;
begin
  select coalesce(jsonb_agg(item order by ordem_cat, ordem_prod), '[]'::jsonb)
    into v_produtos
  from (
    select c.ordem as ordem_cat, p.ordem as ordem_prod,
      jsonb_strip_nulls(jsonb_build_object(
        'id', p.id,
        'categoria', p.categoria_id,
        'subgrupo', p.subgrupo,
        'ordem', p.ordem,
        'nome', p.nome,
        'descritor', p.descritor,
        'descricao', p.descricao,
        'detalhe', p.detalhe
      )) || jsonb_build_object(
        'preco', case
          when v.menor is not null and v.menor <> v.maior
            then jsonb_build_object('tipo', 'faixa', 'min', v.menor,
                                    'max', v.maior, 'centavos', v.menor)
          when v.menor is not null
            then jsonb_build_object('tipo', 'exato', 'centavos', v.menor)
          when p.preco_centavos is not null
            then jsonb_build_object('tipo', 'exato', 'centavos', p.preco_centavos)
          else jsonb_build_object('tipo', 'ausente', 'centavos', null)
        end,
        'variantes', coalesce(v.lista, '[]'::jsonb),
        'adicionais', coalesce(a.lista, '[]'::jsonb),
        'inclui', to_jsonb(p.inclui),
        'opcoes', coalesce((
          select jsonb_agg(jsonb_build_object('texto', o->>'texto'))
          from jsonb_array_elements(p.opcoes) o
          where nullif(o->>'texto', '') is not null), '[]'::jsonb),
        'porcao', private.cardapio_porcao_publica(p.porcao),
        'alimentar', private.cardapio_alimentar_publica(p.alimentar),
        'foto', p.foto,
        'etiquetas', to_jsonb(p.etiquetas),
        'busca', private.cardapio_indice_busca(p.id),
        'disponivel', p.disponivel or coalesce(p.indisponivel_ate <= now(), false)
      ) as item
    from public.cardapio_produto p
    join public.cardapio_categoria c on c.id = p.categoria_id
    left join lateral (
      select jsonb_agg(jsonb_build_object('nome', x.nome,
                                          'preco_centavos', x.preco_centavos)
                       order by x.ordem, x.nome) as lista,
             min(x.preco_centavos) as menor, max(x.preco_centavos) as maior
      from public.cardapio_variante x where x.produto_id = p.id
    ) v on true
    left join lateral (
      select jsonb_agg(jsonb_build_object('nome', x.nome,
                                          'preco_centavos', x.preco_centavos)
                       order by x.ordem, x.nome) as lista
      from public.cardapio_adicional x where x.produto_id = p.id
    ) a on true
    where p.publicar and not p.arquivado and c.ativo
  ) t;

  select coalesce(jsonb_agg(
    jsonb_build_object(
      'id', c.id, 'nome', c.nome, 'resumo', c.resumo,
      'grupo', c.grupo, 'subgrupos', c.subgrupos,
      'faixa', f.faixa
    ) order by c.ordem), '[]'::jsonb)
    into v_categorias
  from public.cardapio_categoria c
  left join lateral (
    -- Faixa de preco da categoria: ajuda quem chega com um orcamento em
    -- mente. Sai inteira dos precos cadastrados e nao classifica nada como
    -- barato, caro ou vantajoso.
    select case when count(*) = 0 then null else jsonb_build_object(
             'itens', count(*)::int,
             'min', min(valor)::int, 'max', max(valor)::int) end as faixa
    from (
      select p.id,
             coalesce((select min(preco_centavos) from public.cardapio_variante x
                       where x.produto_id = p.id), p.preco_centavos) as valor
      from public.cardapio_produto p
      where p.categoria_id = c.id and p.publicar and not p.arquivado
        and coalesce(p.preco_centavos,
              (select min(preco_centavos) from public.cardapio_variante x
               where x.produto_id = p.id)) is not null
      union all
      select p.id, (select max(preco_centavos) from public.cardapio_variante x
                    where x.produto_id = p.id)
      from public.cardapio_produto p
      where p.categoria_id = c.id and p.publicar and not p.arquivado
        and exists (select 1 from public.cardapio_variante x where x.produto_id = p.id)
    ) q where valor is not null
  ) f on true
  where c.ativo;

  select coalesce(jsonb_agg(jsonb_build_object(
           'id', id, 'titulo', titulo, 'texto', texto) order by ordem), '[]'::jsonb)
    into v_avisos
  from public.cardapio_aviso where publicar;

  return jsonb_build_object(
    'estado', coalesce((select valor from public.cardapio_estado limit 1), 'em_conferencia'),
    'aviso_estado', case
      when coalesce((select valor from public.cardapio_estado limit 1), 'em_conferencia') <> 'vigente'
      then 'Cardápio em conferência. Confirme preços e porções com a equipe.'
    end,
    'moeda', 'BRL',
    'avisos', v_avisos,
    'categorias', v_categorias,
    'produtos', v_produtos
  );
end;
$function$;

create or replace view public.cardapio_publico
with (security_barrier = true, security_invoker = false) as
select
  p.versao,
  p.publicado_em,
  jsonb_set(p.conteudo, '{produtos}', coalesce((
    select jsonb_agg(
      case
        when d.id is null then item
        else jsonb_set(item, '{disponivel}', to_jsonb(d.disponivel or coalesce(d.indisponivel_ate <= now(), false)))
      end
      order by ord)
    from jsonb_array_elements(p.conteudo->'produtos') with ordinality as t(item, ord)
    left join public.cardapio_produto d
      on d.id = item->>'id' and not d.arquivado
  ), '[]'::jsonb)) as conteudo
from public.cardapio_publicacao p
where p.ativo;

create or replace view public.app_cardapio_produtos
with (security_barrier = true, security_invoker = false) as
select
  p.id, p.categoria_id, p.subgrupo, p.nome, p.nome_original, p.descritor,
  p.descricao, p.detalhe, p.preco_centavos, p.ordem, p.inclui, p.opcoes,
  p.porcao, p.alimentar, p.foto, p.termos, p.etiquetas, p.publicar,
  p.pendencias, p.fontes, p.notas_internas,
  (p.disponivel or coalesce(p.indisponivel_ate <= now(), false)) as disponivel,
  p.indisponivel_motivo, p.disponibilidade_em, p.arquivado,
  p.criado_em, p.atualizado_em,
  private.nome_exibicao_usuario(p.atualizado_por) as atualizado_por_nome,
  c.nome as categoria_nome, c.grupo as categoria_grupo,
  coalesce((select jsonb_agg(jsonb_build_object('id', v.id, 'nome', v.nome,
             'preco_centavos', v.preco_centavos, 'ordem', v.ordem)
             order by v.ordem, v.nome)
            from public.cardapio_variante v where v.produto_id = p.id),
           '[]'::jsonb) as variantes,
  coalesce((select jsonb_agg(jsonb_build_object('id', a.id, 'nome', a.nome,
             'preco_centavos', a.preco_centavos, 'ordem', a.ordem)
             order by a.ordem, a.nome)
            from public.cardapio_adicional a where a.produto_id = p.id),
           '[]'::jsonb) as adicionais,
  -- Diferenca entre o rascunho e o que esta no ar agora. E o que permite a
  -- pagina mostrar "o que muda se eu publicar".
  (p.atualizado_em > coalesce((select publicado_em from public.cardapio_publicacao
                               where ativo), '-infinity'::timestamptz)) as alterado_apos_publicacao,
  p.indisponivel_ate
from public.cardapio_produto p
join public.cardapio_categoria c on c.id = p.categoria_id
where public.usuario_pode_acessar_pagina('cardapio.html');

create or replace view public.app_cardapio_disponibilidade
with (security_barrier = true, security_invoker = false) as
select l.id, l.produto_id, p.nome as produto_nome, l.disponivel, l.motivo,
       l.criado_em, private.nome_exibicao_usuario(l.usuario_id) as usuario_nome,
       l.indisponivel_ate
from public.cardapio_disponibilidade_log l
join public.cardapio_produto p on p.id = l.produto_id
where public.usuario_pode_acessar_pagina('cardapio.html');

create or replace view public.app_cardapio_estado
with (security_barrier = true, security_invoker = false) as
select e.valor, e.atualizado_em,
       private.nome_exibicao_usuario(e.atualizado_por) as atualizado_por_nome,
       (select count(*) from public.cardapio_produto p
         where cardinality(p.pendencias) > 0 and not p.arquivado) as produtos_com_pendencia,
       (select count(*) from public.cardapio_produto p
         where not p.disponivel and not p.arquivado
           and (p.indisponivel_ate is null or p.indisponivel_ate > now())) as produtos_indisponiveis,
       (select versao from public.cardapio_publicacao where ativo) as versao_publicada,
       (select publicado_em from public.cardapio_publicacao where ativo) as publicado_em
from public.cardapio_estado e
where public.usuario_pode_acessar_pagina('cardapio.html');

-- O site estatico usa apenas os identificadores dos itens esgotados.
create or replace view public.cardapio_esgotados
with (security_barrier = true, security_invoker = false) as
select p.id as produto_id
from public.cardapio_produto p
join public.cardapio_categoria c on c.id = p.categoria_id
where p.publicar and not p.arquivado and c.ativo
  and not p.disponivel
  and (p.indisponivel_ate is null or p.indisponivel_ate > now());

revoke all on public.cardapio_esgotados from public, anon, authenticated;
grant select on public.cardapio_esgotados to anon, authenticated;

comment on view public.cardapio_esgotados is
  'Identificadores dos produtos publicaveis temporariamente fora do cardapio. Sem motivos, prazos ou dados internos.';

comment on view public.cardapio_publico is
  'Publicacao ativa com a disponibilidade efetiva no momento da leitura, inclusive apos expirar um prazo.';

create or replace function public.cardapio_alterar_disponibilidade(
  p_id text,
  p_disponivel boolean,
  p_motivo text,
  p_dias integer
)
returns void
language plpgsql
security definer
set search_path = pg_catalog, public
as $function$
declare
  v_agora timestamptz := statement_timestamp();
  v_ate timestamptz;
  v_motivo text := nullif(btrim(p_motivo), '');
begin
  if not public.usuario_pode_acessar_pagina('cardapio.html') then
    raise exception 'Sem permissão para alterar a disponibilidade.';
  end if;

  if p_disponivel is null or (p_dias is not null and (p_disponivel or p_dias < 1)) then
    raise exception 'Informe um prazo em dias inteiros positivos ou deixe indefinido.' using errcode = '22023';
  end if;

  if p_dias is not null then
    v_ate := (((v_agora at time zone 'America/Fortaleza')::date + p_dias)::timestamp
              at time zone 'America/Fortaleza');
  end if;

  update public.cardapio_produto set
    disponivel = p_disponivel,
    indisponivel_motivo = case when p_disponivel then null else v_motivo end,
    disponibilidade_em = v_agora,
    indisponivel_ate = v_ate
  where id = p_id and not arquivado;

  if not found then
    raise exception 'Produto % não encontrado.', p_id;
  end if;

  insert into public.cardapio_disponibilidade_log
    (produto_id, disponivel, motivo, usuario_id, indisponivel_ate)
  values (p_id, p_disponivel, v_motivo, auth.uid(), v_ate);
end;
$function$;

-- Clientes antigos continuam registrando disponibilidade sem prazo.
create or replace function public.cardapio_alterar_disponibilidade(
  p_id text,
  p_disponivel boolean,
  p_motivo text default null
)
returns void
language sql
security invoker
set search_path = pg_catalog, public
as $function$
  select public.cardapio_alterar_disponibilidade(p_id, p_disponivel, p_motivo, null::integer);
$function$;

revoke all on function public.cardapio_alterar_disponibilidade(text, boolean, text, integer)
  from public, anon, authenticated, service_role;
grant execute on function public.cardapio_alterar_disponibilidade(text, boolean, text, integer)
  to authenticated;

do $migration$
begin
  if exists (select 1 from pg_roles where rolname = 'supabase_read_only_user') then
    revoke execute on function public.cardapio_alterar_disponibilidade(text, boolean, text, integer)
      from supabase_read_only_user;
  end if;
end;
$migration$;
