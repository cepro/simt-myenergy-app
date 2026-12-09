// Publishes the build compiled into this bundle (APP_VERSION, e.g.
// "3.6.2+1203") to JavaScript as `window.myenergyRunningVersion`, so
// web/app-updater.js can compare the code that is actually running against
// /version.json on the server. No-op on mobile.
export 'running_build_stub.dart'
    if (dart.library.js_interop) 'running_build_web.dart';
