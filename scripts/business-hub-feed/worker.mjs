const feedPath = '/sir-fisher-produtos.jsonl.gz';

function unavailable(cause) {
  return new Response(null, {
    status: 503,
    headers: { 'Cache-Control': 'no-store', 'X-Feed-Status': cause },
  });
}

export function buildFeed(approvedCatalog, products, soldOutRows) {
  if (!Array.isArray(products) || !Array.isArray(soldOutRows) || !approvedCatalog.length) {
    throw new Error('source-catalog');
  }
  const prices = new Map(products.map(product => [product.id, product.preco]));
  const soldOut = new Set(soldOutRows.map(row => row.produto_id));
  return approvedCatalog.map(item => {
    const price = prices.get(item.item_id);
    if (price?.tipo !== 'exato' || !Number.isInteger(price.centavos) || price.centavos <= 0) {
      throw new Error('source-price');
    }
    return {
      ...item,
      price: `${(price.centavos / 100).toFixed(2)} BRL`,
      availability: soldOut.has(item.item_id) ? 'out_of_stock' : 'in_stock',
    };
  });
}

export function createHostedFeed({
  apiOrigin, publicKey, approvedCatalog,
  requestData = (url, options) => globalThis.fetch(url.href, options),
}) {
  if (!Array.isArray(approvedCatalog) || approvedCatalog.length !== 6 ||
      new Set(approvedCatalog.map(item => item.item_id)).size !== 6) {
    throw new Error('Catálogo de origem inválido');
  }
  const api = new URL('/rest/v1/', apiOrigin);
  if (api.protocol !== 'https:' || !publicKey) {
    throw new Error('Origem pública do cardápio inválida');
  }
  const headers = { apikey: publicKey };
  if (!publicKey.startsWith('sb_publishable_')) headers.Authorization = `Bearer ${publicKey}`;

  async function getRows(view, select) {
    const url = new URL(view, api);
    url.searchParams.set('select', select);
    const abort = new AbortController();
    const timeout = setTimeout(() => abort.abort(), 6000);
    try {
      const response = await requestData(url, {
        headers,
        redirect: 'manual',
        signal: abort.signal,
      });
      if (!response.ok) throw new Error('upstream-http-' + response.status);
      try {
        return await response.json();
      } catch {
        throw new Error('source-json');
      }
    } catch (error) {
      if (/^(upstream-http-\d{3}|source-json)$/.test(error.message)) throw error;
      const detail = String(error.message).replace(/https?:\/\/\S+|Bearer \S+|eyJ[\w.-]+|sb_[\w-]+/g, '[redacted]');
      console.warn('Public menu request failed', view, error.name, detail.slice(0, 160));
      throw new Error(abort.signal.aborted ? 'source-timeout' : 'source-fetch');
    } finally {
      clearTimeout(timeout);
    }
  }

  return async function handle(request) {
    if (new URL(request.url).pathname !== feedPath) return new Response(null, { status: 404 });
    if (!['GET', 'HEAD'].includes(request.method)) {
      return new Response(null, { status: 405, headers: { Allow: 'GET, HEAD' } });
    }
    try {
      const [publication, soldOut] = await Promise.all([
        getRows('cardapio_publico', 'conteudo'),
        getRows('cardapio_esgotados', 'produto_id'),
      ]);
      const rows = buildFeed(approvedCatalog, publication[0]?.conteudo?.produtos, soldOut);
      const body = request.method === 'HEAD' ? null
        : new Response(rows.map(row => JSON.stringify(row)).join('\n') + '\n')
          .body.pipeThrough(new CompressionStream('gzip'));
      return new Response(body, {
        headers: { 'Content-Type': 'application/gzip', 'Cache-Control': 'public, max-age=120' },
      });
    } catch (error) {
      const state = /^(upstream-http-\d{3}|source-fetch|source-timeout|source-json|source-catalog|source-price)$/.test(error.message)
        ? error.message : 'feed-format';
      return unavailable(state);
    }
  };
}

export default {
  async fetch(request, env, context) {
    const url = new URL(request.url);
    if (url.pathname !== feedPath) return new Response(null, { status: 404 });
    if (!['GET', 'HEAD'].includes(request.method)) {
      return new Response(null, { status: 405, headers: { Allow: 'GET, HEAD' } });
    }

    try {
      const cacheKey = new Request(new URL(feedPath, url));
      const cache = globalThis.caches?.default;
      let response = await cache?.match(cacheKey).catch(() => undefined);
      if (!response) {
        const handle = createHostedFeed({
          apiOrigin: env.MENU_PUBLIC_ORIGIN,
          publicKey: env.MENU_PUBLIC_KEY,
          approvedCatalog: JSON.parse(env.MENU_APPROVED_CATALOG),
        });
        response = await handle(cacheKey);
        if (response.ok && cache) context.waitUntil(cache.put(cacheKey, response.clone()).catch(() => undefined));
      }
      return request.method === 'HEAD'
        ? new Response(null, { status: response.status, headers: response.headers })
        : response;
    } catch {
      return unavailable('runtime-config');
    }
  },
};
