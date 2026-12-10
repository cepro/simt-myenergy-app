// Pure-Dart JWT expiry helpers. Kept free of Flutter / web imports so
// they can be unit-tested on the VM (see specs/web-pgk-issue.md).

import 'package:jwt_decode/jwt_decode.dart';

/// Returns the `exp` claim of [jwt] as a UTC [DateTime], or `null` if
/// the token cannot be parsed or has no numeric `exp` claim.
///
/// The signature is NOT verified — this is only for deciding whether a
/// token we already hold is still worth sending.
DateTime? jwtExpiry(String jwt) {
  try {
    final exp = Jwt.parseJwt(jwt)['exp'];
    if (exp is! num) return null;
    return DateTime.fromMillisecondsSinceEpoch(exp.toInt() * 1000,
        isUtc: true);
  } catch (_) {
    return null;
  }
}

/// True if [expiry] is null (unparseable token / no `exp`) or falls
/// within [leeway] of [now]. Fails closed: a token we can't read is
/// treated as expired.
bool isJwtExpiryPassed(
  DateTime? expiry, {
  DateTime? now,
  Duration leeway = const Duration(seconds: 30),
}) {
  if (expiry == null) return true;
  final current = (now ?? DateTime.now()).toUtc();
  return !current.isBefore(expiry.subtract(leeway));
}
