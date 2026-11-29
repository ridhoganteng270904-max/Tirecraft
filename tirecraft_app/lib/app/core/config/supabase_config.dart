import 'package:supabase_flutter/supabase_flutter.dart';

/// Konfigurasi terpusat (SSOT) untuk inisialisasi Supabase.
/// Nilai dibaca dari `--dart-define` atau `--dart-define-from-file=.env`.
class SupabaseConfig {
  SupabaseConfig._();

  static const String url = String.fromEnvironment('SUPABASE_URL');
  static const String anonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  static bool get isConfigured => url.isNotEmpty && anonKey.isNotEmpty;

  static Future<void> initialize() async {
    if (!isConfigured) {
      throw StateError(
        'SUPABASE_URL dan SUPABASE_ANON_KEY wajib diisi via '
        '--dart-define-from-file=.env atau --dart-define.',
      );
    }
    await Supabase.initialize(url: url, publishableKey: anonKey);
  }

  static SupabaseClient get client => Supabase.instance.client;
}
