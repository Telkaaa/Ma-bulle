// Ma Bulle V6.6 — navigation actualisée, notifications conservées.
// No caching of personal data or API responses.
self.addEventListener('install',()=>self.skipWaiting());
self.addEventListener('activate',event=>event.waitUntil(self.clients.claim()));
self.addEventListener('fetch',event=>{if(event.request.mode==='navigate' && new URL(event.request.url).origin===self.location.origin){event.respondWith(fetch(event.request,{cache:'no-store'}).catch(()=>new Response('<html lang="fr"><meta charset="utf-8"><h1>Ma Bulle</h1><p>Connexion Internet nécessaire. Réessaie lorsque tu es en ligne.</p></html>',{headers:{'Content-Type':'text/html; charset=utf-8'}})));}});
self.addEventListener('push',event=>{let p={};try{p=event.data.json()}catch{}event.waitUntil(self.registration.showNotification(p.title||'Ma Bulle 🩷',{body:p.body||'Tu as un nouveau rappel.',icon:new URL('icon-192.png',self.registration.scope).href,data:{url:self.registration.scope}}));});
self.addEventListener('notificationclick',event=>{event.notification.close();event.waitUntil((async()=>{const windows=await self.clients.matchAll({type:'window',includeUncontrolled:true});const w=windows.find(c=>c.url.startsWith(self.registration.scope));if(w)return w.focus();return self.clients.openWindow(self.registration.scope)})());});
