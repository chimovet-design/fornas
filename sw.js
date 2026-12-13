// Fornas Return's: permite instalar la app. No guarda nada en caché: siempre muestra lo último.
self.addEventListener('install', e => self.skipWaiting());
self.addEventListener('activate', e => e.waitUntil(self.clients.claim()));
self.addEventListener('fetch', () => {});
