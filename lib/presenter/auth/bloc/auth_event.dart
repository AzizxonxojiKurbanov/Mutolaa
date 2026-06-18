part of 'auth_bloc.dart';

abstract class AuthEvent {}

class LoginPress extends AuthEvent {
  final String email;
  final String password;

  LoginPress({required this.email, required this.password});
}

class RegisterPress extends AuthEvent {
  final String name;
  final String email;
  final String password;

  RegisterPress({
    required this.name,
    required this.email,
    required this.password,
  });
}

class LogoutPress extends AuthEvent {}
