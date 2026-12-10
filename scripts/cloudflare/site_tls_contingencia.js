const PUBLIC_HOST = 'www.sirfisher.com.br';
const BACKUP_ORIGIN = 'https://contingencia-tls.sirfisher-site.pages.dev';
const ACME_PREFIX = '/.well-known/acme-challenge/';

addEventListener('fetch', event => {
  event.respondWith(serveSite(event.request));
});

async function serveSite(request) {
  const url = new URL(request.url);
  if (url.hostname !== PUBLIC_HOST) return new Response(null, { status: 404 });
  if (!['GET', 'HEAD'].includes(request.method) || url.pathname.startsWith(ACME_PREFIX)) {
    return fetch(request);
  }

  const upstream = await fetch(request, { redirect: 'manual' }).catch(() => null);
  if (upstream && ![525, 526].includes(upstream.status)) return upstream;

  const target = new URL(BACKUP_ORIGIN);
  target.pathname = url.pathname;
  target.search = url.search;

  // Only send headers relevant to public static content to the backup.
  const headers = new Headers({ 'User-Agent': 'Mozilla/5.0 (Sir Fisher HTTPS continuity)' });
  for (const name of ['Accept', 'Accept-Language', 'Range', 'If-Range']) {
    if (request.headers.has(name)) headers.set(name, request.headers.get(name));
  }
  const backup = await fetch(target, { method: request.method, headers, redirect: 'manual' }).catch(() => null);
  if (!backup || backup.status >= 500) return upstream ?? new Response(null, { status: 502 });

  const result = new Headers(backup.headers);
  result.delete('Set-Cookie');
  result.delete('X-Robots-Tag');
  result.set('X-SirFisher-Origem', 'contingencia-tls');
  result.set('Cache-Control', 'public, max-age=60');

  const location = result.get('Location');
  if (location) {
    const next = new URL(location, target);
    if (next.origin === target.origin) {
      next.hostname = PUBLIC_HOST;
      result.set('Location', next.href);
    }
  }
  return new Response(backup.body, { status: backup.status, headers: result });
}
