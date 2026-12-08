// MyEnergy App Update Manager
//
// Shows a "new version available" prompt when the code running in this tab
// is older than the build deployed on the server, and reloads into the new
// build when the user clicks Refresh.
//
// - Running build: published by the Dart app at startup as
//   window.myenergyRunningVersion (lib/config/running_build.dart), taken from
//   the APP_VERSION compiled into main.dart.js. This is the version of the
//   code actually executing, not whatever /version.json said at page load.
// - Deployed build: /version.json, fetched with cache: 'no-store'.
// - Refresh: re-downloads the unhashed app files with cache: 'reload' (so a
//   stale copy in the browser's HTTP cache cannot be served again), then
//   reloads the page.
//
// The app no longer uses a service worker. Any old registration is removed
// on load; web/sw.js is a kill switch for browsers that still have it.

(function () {
  const CHECK_INTERVAL_MS = 5 * 60 * 1000;
  const FIRST_CHECK_DELAY_MS = 10 * 1000;

  // Flutter web output is not content-hashed, so these keep the same URL on
  // every deploy and are the files a browser may hold stale copies of.
  const UNHASHED_APP_FILES = [
    '/index.html',
    '/main.dart.js',
    '/flutter_bootstrap.js',
    '/manifest.json',
    '/assets/AssetManifest.bin',
    '/assets/AssetManifest.bin.json',
    '/assets/FontManifest.json',
  ];

  let dismissedVersion = null;

  // "3.6.2+1203" -> 1203; null when unknown (local/dev builds).
  function buildNumber(version) {
    const match = /\+(\d+)$/.exec(version || '');
    return match ? parseInt(match[1], 10) : null;
  }

  async function fetchDeployedVersion() {
    const response = await fetch('/version.json', { cache: 'no-store' });
    if (!response.ok) throw new Error('version.json HTTP ' + response.status);
    const data = await response.json();
    return `${data.version}+${data.build_number}`;
  }

  async function checkForUpdates() {
    const running = window.myenergyRunningVersion;
    const runningBuild = buildNumber(running);
    if (runningBuild === null) return; // app not started yet, or a dev build

    let deployed;
    try {
      deployed = await fetchDeployedVersion();
    } catch (error) {
      console.warn('[AppUpdater] Version check failed:', error);
      return;
    }

    const deployedBuild = buildNumber(deployed);
    // Only prompt when the server is ahead. During a rolling deploy a request
    // can briefly hit an older machine; never offer a "downgrade".
    if (deployedBuild === null || deployedBuild <= runningBuild) return;
    if (deployed === dismissedVersion) return;

    console.log('[AppUpdater] Update available:', running, '->', deployed);
    showUpdateNotification(deployed);
  }

  async function removeLegacyServiceWorker() {
    if (!('serviceWorker' in navigator)) return;
    try {
      const registrations = await navigator.serviceWorker.getRegistrations();
      await Promise.all(registrations.map((r) => r.unregister()));
      if ('caches' in window) {
        const names = await caches.keys();
        await Promise.all(
          names
            .filter((name) => name.startsWith('myenergy-'))
            .map((name) => caches.delete(name)),
        );
      }
    } catch (error) {
      console.warn('[AppUpdater] Service worker cleanup failed:', error);
    }
  }

  async function applyUpdate() {
    removeUpdateNotification();
    showLoadingIndicator();
    try {
      await removeLegacyServiceWorker();
      // Overwrite any stale HTTP-cache entries before reloading.
      await Promise.all(
        UNHASHED_APP_FILES.map((url) =>
          fetch(url, { cache: 'reload' }).catch(() => {}),
        ),
      );
    } finally {
      window.location.reload();
    }
  }

  function dismissUpdate(version) {
    dismissedVersion = version;
    removeUpdateNotification();
  }

  function removeUpdateNotification() {
    const existing = document.getElementById('app-update-notification');
    if (existing) existing.remove();
  }

  function showUpdateNotification(version) {
    removeUpdateNotification();

    const notification = document.createElement('div');
    notification.id = 'app-update-notification';
    notification.setAttribute('role', 'alert');
    notification.style.cssText = [
      'position: fixed',
      'top: 20px',
      'right: 20px',
      'z-index: 10000',
      'background: #2196F3',
      'color: white',
      'padding: 16px 20px',
      'border-radius: 8px',
      'box-shadow: 0 4px 12px rgba(0,0,0,0.3)',
      'max-width: min(400px, calc(100vw - 40px))',
      "font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif",
      'font-size: 14px',
      'line-height: 1.4',
      'display: flex',
      'align-items: center',
      'gap: 12px',
    ].join(';');

    const text = document.createElement('div');
    text.style.flex = '1';
    text.innerHTML =
      '<div style="font-weight: 600; margin-bottom: 4px;">Update available</div>' +
      '<div style="opacity: 0.9; font-size: 13px;">A new version of the app is ready. Refresh to load it.</div>';

    const refresh = document.createElement('button');
    refresh.textContent = 'Refresh';
    refresh.style.cssText =
      'background: rgba(255,255,255,0.2); border: 1px solid rgba(255,255,255,0.3);' +
      'color: white; padding: 8px 16px; border-radius: 6px; cursor: pointer;' +
      'font-size: 13px; font-weight: 500;';
    refresh.addEventListener('click', applyUpdate);

    const dismiss = document.createElement('button');
    dismiss.textContent = '×';
    dismiss.title = 'Dismiss';
    dismiss.setAttribute('aria-label', 'Dismiss');
    dismiss.style.cssText =
      'background: none; border: none; color: rgba(255,255,255,0.8);' +
      'cursor: pointer; font-size: 18px; padding: 4px; line-height: 1;';
    dismiss.addEventListener('click', () => dismissUpdate(version));

    notification.append(text, refresh, dismiss);
    document.body.appendChild(notification);
    // No auto-dismiss: running an outdated build can break auth calls.
  }

  function showLoadingIndicator() {
    const loader = document.createElement('div');
    loader.id = 'app-update-loader';
    loader.style.cssText =
      'position: fixed; inset: 0; background: rgba(255,255,255,0.9);' +
      'z-index: 20000; display: flex; align-items: center; justify-content: center;' +
      "font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;" +
      'color: #666; font-size: 16px;';
    loader.textContent = 'Updating app...';
    document.body.appendChild(loader);
  }

  function start() {
    removeLegacyServiceWorker();

    // The old service worker (now a kill switch) may still message this tab.
    if ('serviceWorker' in navigator) {
      navigator.serviceWorker.addEventListener('message', (event) => {
        if (event.data && event.data.type === 'UPDATE_AVAILABLE') {
          checkForUpdates();
        }
      });
    }

    setTimeout(checkForUpdates, FIRST_CHECK_DELAY_MS);
    setInterval(checkForUpdates, CHECK_INTERVAL_MS);
    document.addEventListener('visibilitychange', () => {
      if (document.visibilityState === 'visible') checkForUpdates();
    });
  }

  // Kept for console debugging: appUpdater.check(), appUpdater.apply().
  window.appUpdater = { check: checkForUpdates, apply: applyUpdate };

  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', start);
  } else {
    start();
  }
})();
