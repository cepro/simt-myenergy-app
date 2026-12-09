// Retired service worker ("kill switch").
//
// The previous sw.js served the app cache-first from Cache Storage, and nginx
// marked every *.js as `immutable` for a year, so some browsers kept running
// an old main.dart.js indefinitely (e.g. one holding a rotated Supabase anon
// key, which then failed every auth call with a 401).
//
// The app no longer uses a service worker. This file must stay deployed so
// that browsers which still have the old worker registered pick it up: on
// navigation the browser re-fetches sw.js (skipping the HTTP cache), sees new
// bytes, and installs this version, which then:
//   1. deletes every Cache Storage cache the old worker created,
//   2. re-downloads the unhashed app files with `cache: 'reload'`, replacing
//      any stale `immutable` copies in the browser's HTTP cache,
//   3. unregisters itself, and
//   4. tells open tabs an update is available (the old app-updater.js
//      listens for UPDATE_AVAILABLE and shows its Refresh prompt).
//
// No fetch handler: from now on every request goes straight to the network.

const UNHASHED_APP_FILES = [
  '/',
  '/index.html',
  '/main.dart.js',
  '/flutter.js',
  '/flutter_bootstrap.js',
  '/manifest.json',
  '/version.json',
  '/assets/AssetManifest.bin',
  '/assets/AssetManifest.bin.json',
  '/assets/FontManifest.json',
];

self.addEventListener('install', () => {
  self.skipWaiting();
});

self.addEventListener('activate', (event) => {
  event.waitUntil(
    (async () => {
      const cacheNames = await caches.keys();
      await Promise.all(cacheNames.map((name) => caches.delete(name)));

      // Keep activation alive until the full downloads have reached the cache.
      await Promise.all(
        UNHASHED_APP_FILES.map((url) =>
          fetch(url, { cache: 'reload' })
            .then((response) => response.arrayBuffer())
            .catch(() => {}),
        ),
      );

      await self.registration.unregister();

      const clients = await self.clients.matchAll({ type: 'window' });
      for (const client of clients) {
        client.postMessage({ type: 'UPDATE_AVAILABLE' });
      }
    })(),
  );
});
