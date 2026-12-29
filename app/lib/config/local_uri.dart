/// Returns [uri] if it points at this machine, otherwise throws.
///
/// Dev builds take their backend addresses from --dart-define. This stops a
/// dev build from being pointed at a deployed backend by mistake.
String requireLocalUri(String name, String uri) {
  final parsed = Uri.tryParse(uri);
  final host = parsed?.host ?? '';
  final isHttp = parsed?.scheme == 'http' || parsed?.scheme == 'https';
  final isLocal =
      host == 'localhost' || host == '127.0.0.1' || host.endsWith('.localhost');
  if (!isHttp || !isLocal) {
    throw ArgumentError.value(
        uri, name, 'dev builds may only use a localhost address');
  }
  return uri;
}
