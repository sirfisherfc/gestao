-- O QR é o cardápio em uso. Referências ao impresso ficam no histórico.
update public.cardapio_produto
set pendencias = array_remove(pendencias, 'porcao')
where not arquivado
  and 'porcao' = any(pendencias)
  and porcao->>'estado' = 'declarado'
  and nullif(btrim(porcao->>'texto'), '') is not null
  and nullif(btrim(porcao->>'divergencia'), '') is null;

update public.cardapio_produto
set pendencias = array_remove(pendencias, 'rendimento')
where not arquivado
  and categoria_id = 'para-dividir'
  and 'rendimento' = any(pendencias);

update public.cardapio_produto p
set notas_internas = array(
  select nota
  from unnest(p.notas_internas) with ordinality as notas(nota, posicao)
  where nota !~* '\mimpress(os?|as?)\M'
    and (p.id <> 'sir-fisher-fish-n-chips' or nota not like 'O TXT e o HTML trazem o selo “Mais Pedido!”%')
    and (p.id <> 'pasteizinhos' or (
      nota not like 'Nenhuma fonte informa se é possível misturar sabores%'
      and nota not like 'Os três sabores são opções de um mesmo registro%'
    ))
  order by posicao
)
where not p.arquivado
  and exists (
    select 1 from unnest(p.notas_internas) as n(nota)
    where n.nota ~* '\mimpress(os?|as?)\M'
      or (p.id = 'sir-fisher-fish-n-chips' and n.nota like 'O TXT e o HTML trazem o selo “Mais Pedido!”%')
      or (p.id = 'pasteizinhos' and (
        n.nota like 'Nenhuma fonte informa se é possível misturar sabores%'
        or n.nota like 'Os três sabores são opções de um mesmo registro%'
      ))
  );

-- Os fatos de alergênicos e a revisão permanecem. Retira só a comparação histórica.
update public.cardapio_produto p
set alimentar = jsonb_set(p.alimentar, '{divergencias}', (
  select coalesce(jsonb_agg(texto order by posicao), '[]'::jsonb)
  from jsonb_array_elements_text(p.alimentar->'divergencias') with ordinality as d(texto, posicao)
  where texto !~* '\mimpress(os?|as?)\M'
))
where not p.arquivado and (p.categoria_id = 'para-dividir' or p.id = 'pasteizinhos')
  and jsonb_typeof(p.alimentar->'divergencias') = 'array'
  and exists (select 1 from jsonb_array_elements_text(p.alimentar->'divergencias') as d(texto)
              where texto ~* '\mimpress(os?|as?)\M');

update public.cardapio_produto
set porcao = porcao - 'nota'
where not arquivado
  and porcao->>'nota' ~* '^(O cardápio impresso informa pesos aproximados\.|O impresso não informa quantas pessoas)';

update public.cardapio_produto
set porcao = jsonb_set(porcao, '{principal,alcance}', '"peixe empanado"'::jsonb, false)
where id in ('sir-fisher-fish-n-chips', 'london-fish-n-chips')
  and porcao->>'texto' = '200 g de peixe empanado'
  and porcao#>>'{principal,alcance}' = 'indefinido';

update public.cardapio_produto
set pendencias = array_remove(pendencias, 'opcoes'),
    notas_internas = array_prepend('Cada porção tem um único recheio, escolhido pelo cliente.', notas_internas)
where id = 'pasteizinhos' and not arquivado
  and not ('Cada porção tem um único recheio, escolhido pelo cliente.' = any(notas_internas));

update public.cardapio_produto
set pendencias = array_remove(pendencias, 'alegacao'),
    alimentar = jsonb_set(alimentar, '{alegacoes}', '[]'::jsonb)
where id = 'stella-pure-gold-600' and not arquivado
  and alimentar->'alegacoes' @> '[{"texto":"PURO MALTE, SEM GLÚTEN E COM 17% MENOS CALORIAS"}]'::jsonb
  and jsonb_array_length(alimentar->'alegacoes') = 1;

update public.cardapio_produto
set pendencias = array_remove(pendencias, 'classificacao')
where id = 'sumo-de-limao' and categoria_id = 'sem-alcool'
  and not arquivado and 'classificacao' = any(pendencias);

-- A dúvida de descrição destes coquetéis vinha da comparação com o papel.
update public.cardapio_produto
set pendencias = array_remove(pendencias, 'descricao')
where id in ('sherlock-holmes-gin', 'moscow-mule')
  and not arquivado and 'descricao' = any(pendencias);

-- Opções cadastradas na tabela 001 da Praia, exportada em 10/12/2026.
update public.cardapio_produto
set opcoes = (
      select jsonb_agg(jsonb_build_object('texto', sabor, 'estado', 'declarado') order by ordem)
      from unnest(array['Alho', 'Rosé', 'Tártaro', 'Maionese', 'Chutney de manga',
        'Barbecue', 'Ketchup', 'Ketchup de goiabada']) with ordinality as t(sabor, ordem)
    ),
    notas_internas = array_remove(notas_internas, 'Nenhuma fonte informa qual molho, nem a quantidade.'),
    atualizado_em = statement_timestamp()
where id = 'molho-extra' and not arquivado and opcoes = '[]'::jsonb;

-- A classificação 0,0% é confirmada pela página brasileira do fabricante.
-- Atualiza só a cerveja industrializada na publicação, mantendo os rascunhos.
do $migration$
declare
  v_id constant text := 'corona-zero-longneck';
  v_descricao constant text := 'long neck sem álcool';
  v_publicacao public.cardapio_publicacao%rowtype;
  v_item jsonb;
  v_produtos jsonb;
begin
  lock table public.cardapio_publicacao in share row exclusive mode;
  select * into strict v_publicacao from public.cardapio_publicacao where ativo;
  select item into strict v_item
  from jsonb_array_elements(v_publicacao.conteudo->'produtos') as p(item)
  where item->>'id' = v_id;

  if private.cardapio_exige_revisao(v_item->>'categoria', v_id, v_item->>'subgrupo') then
    raise exception 'A classificação da Corona requer revisão alimentar antes de publicar.';
  end if;
  if v_item->>'descritor' is distinct from 'long neck'
    and v_item->>'descritor' is distinct from v_descricao then
    raise exception 'A descrição pública da Corona mudou; confira antes de corrigir.';
  end if;

  update public.cardapio_produto
  set descritor = v_descricao,
      pendencias = array_remove(pendencias, 'classificacao'),
      etiquetas = array_append(array_remove(etiquetas, 'sem-alcool'), 'sem-alcool')
  where id = v_id and not arquivado and descritor in ('long neck', v_descricao);
  if not found then
    raise exception 'A descrição de rascunho da Corona mudou; confira antes de corrigir.';
  end if;
  if v_item->>'descritor' = v_descricao then return; end if;

  select jsonb_agg(case when item->>'id' = v_id then item || jsonb_build_object(
    'descritor', v_descricao,
    'etiquetas', (coalesce(item->'etiquetas', '[]'::jsonb) - 'sem-alcool') || '"sem-alcool"'::jsonb,
    'busca', concat_ws(' ', item->>'busca', 'sem alcool 0.0 0,0')
  ) else item end order by posicao)
  into v_produtos
  from jsonb_array_elements(v_publicacao.conteudo->'produtos') with ordinality as p(item, posicao);

  update public.cardapio_publicacao set ativo = false where id = v_publicacao.id;
  insert into public.cardapio_publicacao (versao, conteudo, resumo, observacao, ativo)
  values (nextval('public.cardapio_versao_seq')::integer,
    jsonb_set(v_publicacao.conteudo, '{produtos}', v_produtos),
    jsonb_build_object('produtos', jsonb_array_length(v_produtos), 'incluidos', '[]'::jsonb,
      'removidos', '[]'::jsonb, 'alterados', jsonb_build_array(v_item->>'nome')),
    'Corona Zero classificada como cerveja sem álcool', true);
end;
$migration$;
