// Atlas – APP Señalización: funciona sin internet. Con red siempre toma la versión nueva; sin red usa la guardada.
const CACHE = 'atlas-202612052241';
const ARCHIVOS = ['./', './index.html', './manifest.webmanifest', './icono-192.png', './icono-512.png'];
self.addEventListener('install', ev => { ev.waitUntil(caches.open(CACHE).then(c => c.addAll(ARCHIVOS)).then(() => self.skipWaiting())); });
self.addEventListener('activate', ev => {
  ev.waitUntil(caches.keys().then(ks => Promise.all(ks.filter(k => k !== CACHE).map(k => caches.delete(k)))).then(() => self.clients.claim()));
});
self.addEventListener('fetch', ev => {
  const url = new URL(ev.request.url);
  if (ev.request.method !== 'GET' || url.origin !== location.origin || url.pathname.endsWith('.zip')) return;
  // cache: 'no-cache' obliga a preguntar al servidor si hay versión nueva (GitHub guarda las páginas hasta 10 min)
  ev.respondWith(fetch(ev.request.url, { cache: 'no-cache', credentials: 'same-origin' })
    .then(r => { if (r.ok) { const copia = r.clone(); caches.open(CACHE).then(c => c.put(ev.request, copia)); } return r; })
    .catch(() => caches.match(ev.request, { ignoreSearch: true }).then(r => r || caches.match('./index.html'))));
});
