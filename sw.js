const prefix='quay:'+self.registration.scope+':', cacheName=prefix+'ba56b2eb508845';
const assets=["ASSET_LICENSES.md", "GODOT_NOTICES.txt", "Heebo-OFL.txt", "Heebo.ttf", "city.bin", "coast.css", "coast.jpg", "engine.bin", "fc192.png", "fc512.png", "icon.png", "index.audio.position.worklet.js", "index.audio.worklet.js", "index.html", "index.js", "launch.js", "manifest.webmanifest"];
const urls=assets.map(f=>new URL(f,self.registration.scope).href);
self.addEventListener('install',e=>e.waitUntil((async()=>{
 const cache=await caches.open(cacheName);
 await cache.addAll(assets.filter(f=>!['engine.bin','city.bin','index.js','index.audio.position.worklet.js','index.audio.worklet.js'].includes(f)));
})()));
self.addEventListener('activate',e=>e.waitUntil((async()=>{
 for(const key of await caches.keys())if(key.startsWith(prefix)&&key!==cacheName)await caches.delete(key);
 await clients.claim();
})()));
self.addEventListener('message',e=>{
 if(e.data!=='playable')return;
 e.waitUntil((async()=>{
  const c=await caches.open(cacheName);
  for(const f of assets)if(!await c.match(f))await c.add(f);
 })());
});
self.addEventListener('fetch',e=>{
 if(e.request.method!=='GET')return;
 const url=new URL(e.request.url);
 if(url.href===self.registration.scope)url.pathname+='index.html';
 if(!urls.includes(url.href))return;
 e.respondWith((async()=>{
 const c=await caches.open(cacheName);
 const hit=await c.match(url.href);
 if(hit)return hit;
 const res=await fetch(e.request);
 if(res.ok)await c.put(url.href,res.clone());
 return res;
 })());
});
