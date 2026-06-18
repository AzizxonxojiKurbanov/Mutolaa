part of 'auth_bloc.dart';

abstract class AuthState {}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class AuthSuccess extends AuthState {
  final bool needsEmailConfirmation;
  final String message;

  AuthSuccess({this.needsEmailConfirmation = false, this.message = ''});
}

class AuthFailure extends AuthState {
  final String message;

  AuthFailure({required this.message});
}
