// A gestão da WR já foi um app Flutter. Este arquivo só desliga o antigo
// service worker nos navegadores que abriram aquela versão.
self.addEventListener('install',()=>self.skipWaiting());
self.addEventListener('activate',e=>e.waitUntil(self.registration.unregister()));
