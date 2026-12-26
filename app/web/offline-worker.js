const scope = new URL(self.registration.scope);
const revision = new URL(self.location.href).searchParams.get('revision');
const cachePrefix = `jalsaakshi-flutter:${scope.pathname}:`;
const cacheName = cachePrefix + revision;
const indexUrl = new URL('index.html', scope).href;

self.addEventListener('install', event => {
  event.waitUntil(prepareOffline());
});

async function prepareOffline() {
  try {
    const response = await fetch(new URL('precache_manifest.json', scope), { cache: 'no-store' });
    if (!response.ok) throw new Error('Offline build manifest unavailable');

    const bytes = await response.arrayBuffer();
    const hash = await crypto.subtle.digest('SHA-256', bytes);
    const actual = Array.from(new Uint8Array(hash), b => b.toString(16).padStart(2, '0')).join('');
    if (actual !== revision) throw new Error('Build changed during offline setup');

    const { version, entries } = JSON.parse(new TextDecoder().decode(bytes));
    if (version !== 1 || !Array.isArray(entries)) throw new Error('Invalid offline build manifest');

    const urls = entries.map(({ url }) => new URL(url, scope));
    if (!urls.some(url => url.href === indexUrl) ||
        urls.some(url => url.origin !== scope.origin || !url.pathname.startsWith(scope.pathname))) {
      throw new Error('Invalid path in offline build manifest');
    }

    const cache = await caches.open(cacheName);
    // Bound parallel downloads so a first visit can prepare the speech models on a phone.
    for (let start = 0; start < urls.length; start += 4) {
      const requests = urls.slice(start, start + 4)
        .map(url => new Request(url, { cache: 'reload', redirect: 'error' }));
      await cache.addAll(requests);
    }
  } catch (error) {
    await caches.delete(cacheName);
    throw error;
  }
}

self.addEventListener('activate', event => {
  event.waitUntil((async () => {
    const keys = await caches.keys();
    await Promise.all(keys.filter(key => key.startsWith(cachePrefix) && key !== cacheName)
      .map(key => caches.delete(key)));
    await self.clients.claim();
  })());
});

self.addEventListener('fetch', event => {
  const { request } = event;
  const url = new URL(request.url);
  if (request.method !== 'GET' || url.origin !== scope.origin ||
      !url.pathname.startsWith(scope.pathname)) return;

  event.respondWith((async () => {
    const cache = await caches.open(cacheName);
    const key = request.mode === 'navigate' && url.pathname === scope.pathname ? indexUrl : request;
    return await cache.match(key, { ignoreSearch: true }) ?? fetch(request);
  })());
});
