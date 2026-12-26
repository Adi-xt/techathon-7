const name='jal-v4'
self.oninstall=e=>e.waitUntil((async()=>{const c=await caches.open(name);const a=await (await fetch('/assets.json')).json();await c.addAll(['/',...a]);await self.skipWaiting()})())
self.onactivate=e=>e.waitUntil((async()=>{for(const k of await caches.keys())if(k.startsWith('jal-')&&k!==name)await caches.delete(k);await self.clients.claim()})())
self.onfetch=e=>{if(e.request.method==='GET'&&e.request.url.startsWith(location.origin+'/'))e.respondWith(caches.match(e.request,{ignoreSearch:true}).then(r=>r||fetch(e.request)))}
