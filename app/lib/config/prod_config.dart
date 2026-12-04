import 'app_config.dart';

class ProdConfig extends AppConfig {
  ProdConfig() : super('prod');

  @override
  String get myenergyServiceURI => "https://simt-j-myenergy-mgf.fly.dev";

  @override
  String get supabaseURI => "https://supabase-kong-mgf.fly.dev";

  @override
  String get supabaseAnonKey => "eyJ0eXAiOiJKV1QiLCJhbGciOiJIUzI1NiJ9.eyJleHAiOjE5NTQwNzc5OTQsImlhdCI6MTc5NjM5Nzk5NCwiaXNzIjoic3VwYWJhc2UiLCJyb2xlIjoiYW5vbiJ9.Bjl5jsmHdh2Ik-H2eN_-pZNLdNPh78rxJz8ORYQVwjQ";
}