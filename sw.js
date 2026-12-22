// No caching of personal data or API responses.
self.addEventListener('install',()=>self.skipWaiting());
self.addEventListener('activate',event=>event.waitUntil(self.clients.claim()));
self.addEventListener('fetch',event=>{if(event.request.mode==='navigate' && new URL(event.request.url).origin===self.location.origin){event.respondWith(fetch(event.request).catch(()=>new Response('<html lang="fr"><meta charset="utf-8"><h1>Ma Bulle</h1><p>Connexion Internet nécessaire. Réessaie lorsque tu es en ligne.</p></html>',{headers:{'Content-Type':'text/html; charset=utf-8'}})));}});
