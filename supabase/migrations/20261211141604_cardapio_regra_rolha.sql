-- Regra de 11/12/2026, confirmada pelo proprietário para o cardápio QR.
-- Publicação pontual de um serviço, preservando os demais itens e rascunhos.
do $migration$
declare
  v_antigo constant text := 'taxa para consumir bebida trazida pelo cliente';
  v_descritor constant text := 'Bebidas de fora nas categorias do quiosque, como destilados, cervejas e refrigerantes.';
  v_detalhe constant text := 'Você pode trazer vinho ou espumante sem pagar taxa de rolha. Para essas bebidas, taças, balde e gelo ficam por sua conta.';
  v_publicacao public.cardapio_publicacao%rowtype;
  v_item jsonb;
  v_produtos jsonb;
  v_agora timestamptz := statement_timestamp();
begin
  lock table public.cardapio_publicacao in share row exclusive mode;
  select * into strict v_publicacao from public.cardapio_publicacao where ativo;
  select item into strict v_item
  from jsonb_array_elements(v_publicacao.conteudo->'produtos') as p(item)
  where item->>'id' = 'rolha';

  if v_item->>'categoria' is distinct from 'extras'
    or v_item->>'subgrupo' is distinct from 'cobrancas'
    or v_item#>>'{preco,centavos}' is distinct from '3000'
    or private.cardapio_exige_revisao(v_item->>'categoria', 'rolha', v_item->>'subgrupo') then
    raise exception 'A cobrança de rolha mudou; confira a ficha antes de publicar.';
  end if;
  if v_item->>'descritor' = v_descritor and v_item->>'detalhe' = v_detalhe then return; end if;
  if v_item->>'descritor' is distinct from v_antigo or v_item->>'detalhe' is not null then
    raise exception 'O texto público da rolha mudou; confira antes de corrigir.';
  end if;

  update public.cardapio_produto
  set descritor = v_descritor,
      detalhe = v_detalhe,
      atualizado_em = v_agora
  where id = 'rolha' and not arquivado and categoria_id = 'extras' and subgrupo = 'cobrancas'
    and preco_centavos = 3000 and descritor = v_antigo and detalhe is null;
  if not found then
    raise exception 'O rascunho da rolha mudou; confira antes de corrigir.';
  end if;

  select jsonb_agg(case when item->>'id' = 'rolha' then item || jsonb_build_object(
    'descritor', v_descritor,
    'detalhe', v_detalhe,
    'busca', concat_ws(' ', item->>'busca', 'destilados cervejas refrigerantes vinho espumante tacas balde gelo')
  ) else item end order by posicao)
  into v_produtos
  from jsonb_array_elements(v_publicacao.conteudo->'produtos') with ordinality as p(item, posicao);

  update public.cardapio_publicacao set ativo = false where id = v_publicacao.id;
  insert into public.cardapio_publicacao (versao, conteudo, resumo, observacao, publicado_em, ativo)
  values (nextval('public.cardapio_versao_seq')::integer,
    jsonb_set(v_publicacao.conteudo, '{produtos}', v_produtos),
    jsonb_build_object('produtos', jsonb_array_length(v_produtos), 'incluidos', '[]'::jsonb,
      'removidos', '[]'::jsonb, 'alterados', jsonb_build_array(v_item->>'nome')),
    'Regra de rolha e serviço de vinho no quiosque', v_agora, true);
end;
$migration$;
