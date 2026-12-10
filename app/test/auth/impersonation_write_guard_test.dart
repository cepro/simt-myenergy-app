import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:my_energy/auth/impersonation_write_guard.dart';

void main() {
  test('allows the real user and blocks active impersonation', () {
    final guard = ImpersonationWriteGuard();
    expect(guard.blocksWrite(() => ''), isFalse);
    expect(guard.blocksWrite(() => 'active-token'), isTrue);
  });

  test('the write that discovers expiry is blocked until recovery finishes',
      () async {
    final guard = ImpersonationWriteGuard();
    final recovery = Completer<void>();
    var token = 'expired-token';
    var writes = 0;

    String readToken() {
      if (token.isNotEmpty) {
        // Match the app-state getter: clear the token synchronously, then
        // dispatch the asynchronous account reload.
        guard.beginRecovery();
        token = '';
        scheduleMicrotask(() async {
          await recovery.future;
          guard.completeRecovery();
        });
      }
      return token;
    }

    void attemptWrite() {
      if (guard.blocksWrite(readToken)) return;
      writes++;
    }

    attemptWrite();
    expect(writes, 0);
    await Future<void>.delayed(Duration.zero);
    attemptWrite();
    expect(writes, 0);

    recovery.complete();
    await Future<void>.delayed(Duration.zero);
    attemptWrite();
    expect(writes, 1);
  });

  test('failed recovery keeps writes blocked until a successful reset',
      () async {
    final guard = ImpersonationWriteGuard()..beginRecovery();
    try {
      await Future<void>.error(StateError('account reload failed'));
      guard.completeRecovery();
    } on StateError {
      // Failed reloads must not release the write guard.
    }
    expect(guard.blocksWrite(() => ''), isTrue);

    guard.completeRecovery();
    expect(guard.blocksWrite(() => ''), isFalse);
  });
}
