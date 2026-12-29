import 'app_config.dart';
import 'local_uri.dart';

class DevConfig extends AppConfig {
  DevConfig() : super('dev');

  // --dart-define MYENERGY_SERVICE_URI
  static const String _myenergyServiceURI = String.fromEnvironment(
      'MYENERGY_SERVICE_URI',
      defaultValue: 'http://localhost:9080');

  // --dart-define SUPABASE_URI
  static const String _supabaseURI = String.fromEnvironment('SUPABASE_URI',
      defaultValue: 'http://localhost:8000');

  @override
  String get myenergyServiceURI =>
      requireLocalUri('MYENERGY_SERVICE_URI', _myenergyServiceURI);

  @override
  String get supabaseURI => requireLocalUri('SUPABASE_URI', _supabaseURI);

  @override
  String get supabaseAnonKey => "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZS1kZW1vIiwicm9sZSI6ImFub24iLCJleHAiOjE5ODM4MTI5OTZ9.CRXP1A7WOeoJeXxjNni43kdQwgnWNReilDMblYTn_I0";
}