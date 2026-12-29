/// Runs one sign-in (or sign-up) attempt that cannot fall back on an earlier
/// session.
///
/// Any stored session is ended first, so a refused attempt leaves nobody
/// signed in, whoever was signed in before. The caller must act on the
/// returned user: null means the attempt was refused.
///
/// Independent of Flutter and Supabase so it can be tested on the VM.
Future<T?> freshSignIn<T extends Object>({
  required bool Function() hasSession,
  required Future<void> Function() signOut,
  required Future<T?> Function() signIn,
}) async {
  if (hasSession()) {
    try {
      await signOut();
    } catch (_) {
      // The local session is removed before the server is told, so a failed
      // server call can be ignored. If the session is still here, stop.
      if (hasSession()) rethrow;
    }
  }
  return signIn();
}
