/// Keeps writes blocked while an expired impersonation is being recovered.
/// Independent of Flutter so the expiry/read ordering can be tested on the VM.
class ImpersonationWriteGuard {
  bool _recoveryRequired = false;

  void beginRecovery() => _recoveryRequired = true;

  /// Call only after the real user's state has been restored or cleared.
  void completeRecovery() => _recoveryRequired = false;

  bool blocksWrite(String Function() readImpersonationToken) {
    // Reading the token can discover expiry and begin recovery. Check the
    // recovery flag afterwards, including when that read returns an empty token.
    final token = readImpersonationToken();
    return token.isNotEmpty || _recoveryRequired;
  }
}
