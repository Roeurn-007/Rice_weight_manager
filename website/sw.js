const CACHE_NAME = 'rwm-shell-__BUILD_VERSION__';

// Populated by tool/build_site.dart with the landing shell and Flutter Web app shell.
const PRECACHE_URLS = __PRECACHE_URLS__;

self.addEventListener('install', (event) => {
  event.waitUntil(
    caches.open(CACHE_NAME).then(async (cache) => {
      for (const url of PRECACHE_URLS) {
        try {
          await cache.add(new Request(url, { cache: 'reload' }));
        } catch (_) {
          // Skip optional files that may not exist in dev-only preview.
        }
      }
      if (!self.registration.active) {
        await self.skipWaiting();
      }
    })
  );
});

self.addEventListener('activate', (event) => {
  event.waitUntil(
    caches.keys().then(async (keys) => {
      await Promise.all(
        keys
          .filter((key) => key.startsWith('rwm-shell-') && key !== CACHE_NAME)
          .map((key) => caches.delete(key))
      );
      await self.clients.claim();
      const clients = await self.clients.matchAll({ includeUncontrolled: true });
      for (const client of clients) {
        client.postMessage({ type: 'SW_ACTIVATED', cacheName: CACHE_NAME });
      }
    })
  );
});

self.addEventListener('message', (event) => {
  const data = event.data || {};
  if (data.type === 'SKIP_WAITING') {
    self.skipWaiting();
    return;
  }

  if (data.type === 'CHECK_OFFLINE_READY') {
    event.waitUntil(
      (async () => {
        const cache = await caches.open(CACHE_NAME);
        const keys = await cache.keys();
        const paths = keys.map((req) => new URL(req.url).pathname);
        const hasLanding = paths.some((p) => p.endsWith('/index.html') || p.endsWith('/'));
        const hasAppIndex = paths.some((p) => p.endsWith('/app/index.html') || p.endsWith('/app/'));
        const hasAppDart = paths.some((p) => p.endsWith('/app/main.dart.js'));
        const hasCanvasKit = paths.some((p) => p.includes('/app/canvaskit/'));
        const reply = {
          type: 'OFFLINE_STATUS',
          landingCached: hasLanding,
          appShellCached: hasAppIndex && hasAppDart,
          canvasKitCached: hasCanvasKit,
        };
        if (event.source) {
          event.source.postMessage(reply);
        }
      })()
    );
  }
});

function isStaticCacheablePath(pathname) {
  if (pathname.endsWith('.js') ||
      pathname.endsWith('.css') ||
      pathname.endsWith('.wasm') ||
      pathname.endsWith('.png') ||
      pathname.endsWith('.jpg') ||
      pathname.endsWith('.svg') ||
      pathname.endsWith('.otf') ||
      pathname.endsWith('.ttf') ||
      pathname.endsWith('.frag') ||
      pathname.endsWith('.json') ||
      pathname.endsWith('.html')) {
    return true;
  }
  return false;
}

self.addEventListener('fetch', (event) => {
  const request = event.request;
  if (request.method !== 'GET') return;

  const url = new URL(request.url);
  if (url.origin !== self.location.origin) return;

  // Navigation requests: network-first, fall back to cached shell offline.
  if (request.mode === 'navigate') {
    event.respondWith(
      (async () => {
        const cache = await caches.open(CACHE_NAME);
        try {
          const networkResponse = await fetch(request);
          if (networkResponse && networkResponse.ok) {
            cache.put(request, networkResponse.clone());
          }
          return networkResponse;
        } catch (_) {
          const cachedExact = await cache.match(request);
          if (cachedExact) return cachedExact;
          if (url.pathname === '/app' || url.pathname.includes('/app/')) {
            const appFallback = await cache.match('./app/index.html');
            if (appFallback) return appFallback;
          }
          const rootFallback = await cache.match('./index.html');
          return rootFallback || Response.error();
        }
      })()
    );
    return;
  }

  if (!isStaticCacheablePath(url.pathname)) return;

  // Static app shell & assets: cache-first, populate runtime cache on first load.
  event.respondWith(
    (async () => {
      const cache = await caches.open(CACHE_NAME);
      const cached = await cache.match(request);
      if (cached) {
        return cached;
      }
      try {
        const response = await fetch(request);
        if (response && response.ok) {
          cache.put(request, response.clone());
        }
        return response;
      } catch (_) {
        return cached || Response.error();
      }
    })()
  );
});
