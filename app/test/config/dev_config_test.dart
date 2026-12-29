import 'package:flutter_test/flutter_test.dart';
import 'package:my_energy/config/dev_config.dart';
import 'package:my_energy/config/local_uri.dart';

void main() {
  test('dev config defaults to the standard local ports', () {
    expect(DevConfig().supabaseURI, 'http://localhost:8000');
    expect(DevConfig().myenergyServiceURI, 'http://localhost:9080');
  });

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
