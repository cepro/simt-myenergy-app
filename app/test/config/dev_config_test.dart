import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:my_energy/config/dev_config.dart';
import 'package:my_energy/config/local_uri.dart';

// Defines are fixed at compile time, so reading them needs its own run:
//   flutter test test/config/dev_config_test.dart \
//     --dart-define=SUPABASE_ANON_KEY=test-key \
//     --dart-define=SUPABASE_URI=http://localhost:8221 \
//     --dart-define=MYENERGY_SERVICE_URI=http://localhost:8222
const _anonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
const _supabaseURI = String.fromEnvironment('SUPABASE_URI');
const _serviceURI = String.fromEnvironment('MYENERGY_SERVICE_URI');
const _allDefined = _anonKey != '' && _supabaseURI != '' && _serviceURI != '';
const _noneDefined = _anonKey == '' && _supabaseURI == '' && _serviceURI == '';

void main() {
  test('dev config reads its values from --dart-define', () {
    expect(DevConfig().supabaseAnonKey, _anonKey);
    expect(DevConfig().supabaseURI, _supabaseURI);
    expect(DevConfig().myenergyServiceURI, _serviceURI);
  }, skip: _allDefined ? false : 'needs --dart-define, see top of file');

  test('dev config defaults to the standard local ports', () {
    expect(DevConfig().supabaseURI, 'http://localhost:8000');
    expect(DevConfig().myenergyServiceURI, 'http://localhost:9080');
  }, skip: _noneDefined ? false : 'a --dart-define is set');

  test('dev config defaults to the Supabase demo anon key', () {
    final payload = DevConfig().supabaseAnonKey.split('.')[1];
    final claims = jsonDecode(
        utf8.decode(base64Url.decode(base64Url.normalize(payload))));
    expect(claims['iss'], 'supabase-demo');
    expect(claims['role'], 'anon');
  }, skip: _noneDefined ? false : 'a --dart-define is set');

  group('requireLocalUri', () {
    for (final uri in [
      'http://localhost:8221',
      'http://127.0.0.1:8222',
      'http://waterlilies.localhost:8221',
    ]) {
      test('accepts $uri', () => expect(requireLocalUri('X', uri), uri));
    }

    for (final uri in [
      'https://supabase.example.com',
      'http://localhost.example.com',
      'http://localhost@example.com',
      'localhost:8221',
      '',
    ]) {
      test('rejects "$uri"', () {
        expect(() => requireLocalUri('X', uri), throwsArgumentError);
      });
    }
  });
}
