import 'package:mutolaa/supabase_config.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthRepository {
  final SupabaseClient? supabaseClient;

  AuthRepository({this.supabaseClient});

  SupabaseClient get client => supabaseClient ?? SupabaseConfig.client;

  Future<AuthResponse> login(String email, String password) async {
    return client.auth.signInWithPassword(email: email, password: password);
  }

  Future<AuthResponse> register(
    String name,
    String email,
    String password,
  ) async {
    return client.auth.signUp(
      email: email,
      password: password,
      data: {'full_name': name},
    );
  }

  Future<void> logout() async {
    await client.auth.signOut();
  }

  User? get currentUser => client.auth.currentUser;
}
