-- Inclui a Cajuína no rascunho e na publicação, sem publicar as outras fichas.
do $migration$
declare
  v_id constant text := 'cajuina-select-gourmet';
  v_nome constant text := 'Cajuína Select Gourmet';
  v_categoria constant text := 'sem-alcool';
  v_volume constant text := '330 mL';
  v_preco constant integer := 1000;
  v_publicacao public.cardapio_publicacao%rowtype;
  v_item jsonb;
  v_faixa jsonb;
  v_conteudo jsonb;
  v_posicao_produto integer;
  v_posicao_categoria integer;
  v_ordem integer;
begin
  lock table public.cardapio_publicacao in share row exclusive mode;
  select * into strict v_publicacao from public.cardapio_publicacao where ativo;

  select item into v_item
  from jsonb_array_elements(v_publicacao.conteudo->'produtos') as p(item)
  where item->>'id' = v_id;
  if found then
    if v_item @> jsonb_build_object(
      'nome', v_nome, 'categoria', v_categoria, 'preco', jsonb_build_object('centavos', v_preco),
      'porcao', jsonb_build_object('texto', v_volume)
    ) then
      return;
    end if;
    raise exception 'A ficha publicada da Cajuína já existe com outros dados.';
  end if;

  if exists (
    select 1 from public.cardapio_produto
    where lower(public.unaccent(nome)) = lower(public.unaccent(v_nome))
  ) then
    raise exception 'Já existe uma ficha da Cajuína no rascunho. Confira o cadastro.';
  end if;

  select max(posicao)::integer - 1, max((item->>'ordem')::integer) + 1
  into v_posicao_produto, v_ordem
  from jsonb_array_elements(v_publicacao.conteudo->'produtos') with ordinality as p(item, posicao)
  where item->>'categoria' = v_categoria;
  if v_posicao_produto is null or v_ordem is null then
    raise exception 'A publicação ativa está sem os itens de Bebidas sem álcool.';
  end if;

  select posicao::integer - 1, item->'faixa' into strict v_posicao_categoria, v_faixa
  from jsonb_array_elements(v_publicacao.conteudo->'categorias') with ordinality as c(item, posicao)
  where item->>'id' = v_categoria;

  insert into public.cardapio_produto (
    id, categoria_id, nome, nome_original, descritor, preco_centavos, ordem, porcao, termos, fontes
  ) values (
    v_id, v_categoria, v_nome, v_nome, 'garrafa', v_preco, v_ordem,
    jsonb_build_object('texto', v_volume, 'estado', 'declarado'),
    array['evelserra', 'caju'], array['Nome no rótulo, volume e preço confirmados pelo proprietário.']
  ) on conflict (id) do nothing;
  if not found then
    raise exception 'O identificador da Cajuína já está em uso no rascunho.';
  end if;

  select item into strict v_item
  from jsonb_array_elements(private.cardapio_montar_publicacao()->'produtos') as p(item)
  where item->>'id' = v_id;

  v_conteudo := jsonb_insert(v_publicacao.conteudo, array['produtos', v_posicao_produto::text], v_item, true);
  v_conteudo := jsonb_set(v_conteudo, array['categorias', v_posicao_categoria::text, 'faixa'],
    jsonb_build_object(
      'itens', coalesce((v_faixa->>'itens')::integer, 0) + 1,
      'min', least((v_faixa->>'min')::integer, v_preco),
      'max', greatest((v_faixa->>'max')::integer, v_preco)
    ));

  update public.cardapio_publicacao set ativo = false where id = v_publicacao.id;
  insert into public.cardapio_publicacao (versao, conteudo, resumo, observacao, ativo)
  values (nextval('public.cardapio_versao_seq')::integer, v_conteudo,
    jsonb_build_object('produtos', jsonb_array_length(v_conteudo->'produtos'),
      'incluidos', jsonb_build_array(v_nome), 'removidos', '[]'::jsonb, 'alterados', '[]'::jsonb),
    'Cajuína Select Gourmet de 330 mL por R$ 10,00', true);
end;
$migration$;
