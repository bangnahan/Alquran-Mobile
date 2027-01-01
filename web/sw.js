// Menyimpan aplikasi di HP supaya bisa dibaca offline. VERSI diisi otomatis oleh alat/perbarui.py
const VERSI='5d1bdd5c17',SIMPAN='alquran-'+VERSI;
const ISI=['./','quran.json','mushaf.json','konten.json','adhan.js','hafs.ttf','jakarta.woff2','manifest.webmanifest','ikon-180.png','ikon-192.png','ikon-512.png'];
self.addEventListener('install',e=>e.waitUntil(caches.open(SIMPAN).then(c=>c.addAll(ISI.map(u=>new Request(u,{cache:'reload'})))).then(()=>self.skipWaiting())));
self.addEventListener('activate',e=>e.waitUntil(caches.keys().then(k=>Promise.all(k.filter(x=>x.startsWith('alquran-')&&x!=SIMPAN).map(x=>caches.delete(x)))).then(()=>self.clients.claim())));
self.addEventListener('fetch',e=>{
  const r=e.request;if(r.method!='GET'||new URL(r.url).origin!=location.origin)return;
  // halaman: utamakan versi terbaru dari server, pakai simpanan bila offline
  if(r.mode=='navigate')return e.respondWith(fetch(r).then(x=>x.ok?x:Promise.reject()).catch(()=>caches.match('./')));
  // event dan donasi: utamakan isi terbaru
  if(r.url.endsWith('/konten.json'))return e.respondWith(fetch(r).then(x=>x.ok?x:Promise.reject()).catch(()=>caches.match(r)));
  e.respondWith(caches.open(SIMPAN).then(c=>c.match(r)).then(x=>x||fetch(r)));
});
