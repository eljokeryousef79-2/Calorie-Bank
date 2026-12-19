const CACHE_NAME = 'cb-pwa-v13';
const STATIC_ASSETS = ['./icon-192.png', './icon-512.png', './manifest.json'];

self.addEventListener('install', event => {
  event.waitUntil(
    caches.open(CACHE_NAME).then(cache => cache.addAll(STATIC_ASSETS)).then(() => self.skipWaiting())
  );
});

self.addEventListener('activate', event => {
  event.waitUntil(
    caches.keys().then(keys =>
      Promise.all(keys.filter(k => k !== CACHE_NAME).map(k => caches.delete(k)))
    ).then(() => self.clients.claim())
  );
});

self.addEventListener('fetch', event => {
  const req = event.request;
  // Never intercept Supabase or non-GET calls
  if (req.method !== 'GET' || req.url.includes('supabase.co')) return;

  // Network-first for HTML pages so new Cloudflare deploys always appear immediately
  if (req.mode === 'navigate' || req.destination === 'document') {
    event.respondWith(
      fetch(req).catch(() => caches.match('./index.html'))
    );
    return;
  }

  // Cache-first for static app icons/manifest
  event.respondWith(
    caches.match(req).then(cached => cached || fetch(req))
  );
});
