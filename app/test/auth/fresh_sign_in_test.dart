import 'package:flutter_test/flutter_test.dart';
import 'package:my_energy/auth/fresh_sign_in.dart';

/// Stands in for the auth client: one stored session, one right password.
class FakeAuth {
  FakeAuth({this.session});

  String? session;
  Object? signOutError;
  bool keepSessionOnSignOut = false;
  final calls = <String>[];

  Future<void> signOut() async {
    calls.add('signOut');
    if (!keepSessionOnSignOut) session = null;
    if (signOutError != null) throw signOutError!;
  }

  Future<String?> signIn(String email, String password) async {
    calls.add('signIn');
    if (password != 'right') return null;
    return session = email;
  }

  Future<String?> attempt(String email, String password) => freshSignIn<String>(
        hasSession: () => session != null,
        signOut: signOut,
        signIn: () => signIn(email, password),
      );
}

void main() {
  test('stored session, wrong password: refused and nobody is signed in',
      () async {
    final auth = FakeAuth(session: 'previous@example.com');
    expect(await auth.attempt('new@example.com', 'wrong'), isNull);
    expect(auth.session, isNull);
  });

  test('stored session, right password: signed in as the typed person',
      () async {
    final auth = FakeAuth(session: 'previous@example.com');
    expect(await auth.attempt('new@example.com', 'right'), 'new@example.com');
    expect(auth.session, 'new@example.com');
    expect(auth.calls, ['signOut', 'signIn']);
  });

  test('no session, wrong password: refused', () async {
    final auth = FakeAuth();
    expect(await auth.attempt('new@example.com', 'wrong'), isNull);
    expect(auth.session, isNull);
    expect(auth.calls, ['signIn']);
  });

  test('no session, right password: signed in', () async {
    final auth = FakeAuth();
    expect(await auth.attempt('new@example.com', 'right'), 'new@example.com');
  });

  test('a failed server sign out does not block the attempt', () async {
    final auth = FakeAuth(session: 'previous@example.com')
      ..signOutError = Exception('offline');
    expect(await auth.attempt('new@example.com', 'wrong'), isNull);
    expect(auth.session, isNull);
  });

  test('stops if the earlier session could not be removed', () async {
    final auth = FakeAuth(session: 'previous@example.com')
      ..signOutError = Exception('storage')
      ..keepSessionOnSignOut = true;
    await expectLater(auth.attempt('new@example.com', 'right'), throwsException);
    expect(auth.calls, ['signOut']);
  });
}
