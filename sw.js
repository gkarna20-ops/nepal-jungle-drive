'use strict';

const CACHE = 'njd-static-v3';

const FILES = [
 './',
 './index.html',
 './city.html',
 './style.css',
 './game.js',
 './city.js',
 './fx.js',
 './three.min.js',
 './manifest.json',
 './icon-192.png',
 './icon-512.png'
];

self.addEventListener('install', event => {
 event.waitUntil(
  caches.open(CACHE)
   .then(cache => cache.addAll(FILES))
   .then(() => self.skipWaiting())
 );
});

self.addEventListener('activate', event => {
 event.waitUntil(
  caches.keys()
   .then(keys => Promise.all(
    keys.filter(k => k !== CACHE)
     .map(k => caches.delete(k))
   ))
   .then(() => self.clients.claim())
 );
});

self.addEventListener('fetch', event => {
 const req = event.request;
 const url = new URL(req.url);

 if (req.method !== 'GET' ||
     url.origin !== self.location.origin) return;

 if (req.mode === 'navigate') {
  event.respondWith(
   fetch(req).then(response => {
    if (response.ok) {
     const copy = response.clone();
     caches.open(CACHE).then(c => c.put(req, copy));
    }
    return response;
   }).catch(async () =>
    await caches.match(req, {ignoreSearch:true}) ||
    await caches.match('./index.html')
   )
  );
  return;
 }

 event.respondWith(
  caches.match(req).then(async cached => {
   if (cached) return cached;

   const response = await fetch(req);

   if (response.ok) {
    const copy = response.clone();
    caches.open(CACHE).then(c => c.put(req, copy));
   }
   return response;
  })
 );
});
