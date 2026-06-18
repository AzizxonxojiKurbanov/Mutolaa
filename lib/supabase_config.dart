import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseConfig {
  static const url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://vzhbzuxvcgxafigzolfv.supabase.co',
  );

  static const publishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
    defaultValue: String.fromEnvironment(
      'SUPABASE_ANON_KEY',
      defaultValue: 'sb_publishable_-S4qSPo8txIE5N4CP_6DhQ_AJsOVojj',
    ),
  );

  static const booksBucket = String.fromEnvironment(
    'SUPABASE_BOOKS_BUCKET',
    defaultValue: 'Books',
  );

  static bool get isConfigured =>
      url.isNotEmpty &&
      publishableKey.isNotEmpty &&
      !publishableKey.startsWith('sbp_');

  static SupabaseClient get client {
    if (!isConfigured) {
      throw StateError(
        'Supabase anon/publishable key is not configured. '
        'Run with --dart-define=SUPABASE_PUBLISHABLE_KEY=your_key.',
      );
    }

    return Supabase.instance.client;
  }
}
