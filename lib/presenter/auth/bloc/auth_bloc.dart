import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mutolaa/presenter/auth/AuthRepository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

part 'auth_event.dart';

part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository repository;

  AuthBloc(this.repository) : super(AuthInitial()) {
    on<LoginPress>(_login);
    on<RegisterPress>(_register);
    on<LogoutPress>(_logout);
  }

  Future<void> _login(LoginPress event, Emitter<AuthState> emit) async {
    emit(AuthLoading());

    try {
      final response = await repository.login(event.email, event.password);
      if (response.session == null) {
        emit(
          AuthFailure(
            message:
                'Login amalga oshmadi. Email tasdiqlanmagan bo\'lishi mumkin.',
          ),
        );
        return;
      }

      emit(AuthSuccess());
    } on AuthException catch (e) {
      emit(AuthFailure(message: _authMessage(e)));
    } catch (e) {
      emit(AuthFailure(message: "Login xato: ${e.toString()}"));
    }
  }

  Future<void> _register(RegisterPress event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final response = await repository.register(
        event.name,
        event.email,
        event.password,
      );
      final needsEmailConfirmation = response.session == null;
      emit(
        AuthSuccess(
          needsEmailConfirmation: needsEmailConfirmation,
          message: needsEmailConfirmation
              ? 'Emailingizga tasdiqlash linki yuborildi. Emailni tasdiqlab login qiling.'
              : 'Account yaratildi.',
        ),
      );
    } on AuthException catch (e) {
      emit(AuthFailure(message: _authMessage(e)));
    } catch (e) {
      emit(AuthFailure(message: "Register xato: ${e.toString()}"));
    }
  }

  Future<void> _logout(LogoutPress event, Emitter<AuthState> emit) async {
    emit(AuthSuccess());

    try {
      await repository.logout();
      emit(AuthSuccess());
    } catch (e) {
      emit(AuthFailure(message: "AuthFailure"));
    }
  }

  String _authMessage(AuthException error) {
    final message = error.message.toLowerCase();

    if (message.contains('email not confirmed')) {
      return 'Email tasdiqlanmagan. Supabase emailidagi linkni bosing yoki test uchun Confirm email ni o\'chiring.';
    }

    if (message.contains('invalid login credentials')) {
      return 'Email yoki parol noto\'g\'ri.';
    }

    if (message.contains('signup disabled') ||
        message.contains('email logins are disabled')) {
      return 'Supabase’da Email auth yoqilmagan. Authentication > Providers > Email ni yoqing.';
    }

    if (message.contains('user already registered')) {
      return 'Bu email bilan account bor. Login qilib ko\'ring.';
    }

    return error.message;
  }
}
