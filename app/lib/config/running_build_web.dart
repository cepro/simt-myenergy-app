import 'dart:js_interop';
import 'dart:js_interop_unsafe';

void publishRunningBuild(String version) {
  globalContext.setProperty('myenergyRunningVersion'.toJS, version.toJS);
}
