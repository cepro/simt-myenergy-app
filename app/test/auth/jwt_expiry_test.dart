import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:my_energy/auth/jwt_expiry.dart';

String _jwt(Map<String, dynamic> claims) {
  String enc(Object o) =>
      base64Url.encode(utf8.encode(jsonEncode(o))).replaceAll('=', '');
  return '${enc({'alg': 'HS256', 'typ': 'JWT'})}.${enc(claims)}.sig';
}

void main() {
  final exp = DateTime.utc(2026, 12, 5, 17, 26, 31);
  final expSeconds = exp.millisecondsSinceEpoch ~/ 1000;

  group('jwtExpiry', () {
    test('reads the exp claim as UTC', () {
      expect(jwtExpiry(_jwt({'sub': 'x', 'exp': expSeconds})), exp);
    });

    test('returns null without an exp claim', () {
      expect(jwtExpiry(_jwt({'sub': 'x'})), isNull);
    });

    test('returns null for a non-numeric exp claim', () {
      expect(jwtExpiry(_jwt({'exp': 'soon'})), isNull);
    });

    test('returns null for malformed tokens', () {
      expect(jwtExpiry(''), isNull);
      expect(jwtExpiry('not-a-jwt'), isNull);
      expect(jwtExpiry('a.%%%.c'), isNull);
    });
  });

  group('isJwtExpiryPassed', () {
    test('false well before expiry', () {
      expect(
          isJwtExpiryPassed(exp,
              now: exp.subtract(const Duration(hours: 1))),
          isFalse);
    });

    test('true after expiry', () {
      expect(isJwtExpiryPassed(exp, now: DateTime.utc(2026, 12, 10)), isTrue);
    });

    test('true within the leeway before expiry', () {
      expect(
          isJwtExpiryPassed(exp,
              now: exp.subtract(const Duration(seconds: 10))),
          isTrue);
    });

    test('compares in UTC regardless of the local now', () {
      final localNow = exp.subtract(const Duration(hours: 1)).toLocal();
      expect(isJwtExpiryPassed(exp, now: localNow), isFalse);
    });

    test('fails closed when expiry is unknown', () {
      expect(isJwtExpiryPassed(null), isTrue);
    });
  });
}
