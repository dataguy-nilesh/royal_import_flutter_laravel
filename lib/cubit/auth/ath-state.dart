import 'package:app/models/login.dart';
import 'package:app/models/registration.dart';

abstract class AuthState {}

class AuthInitiate extends AuthState {}

class LoginLoading extends AuthState {}

class LoginLoaded extends AuthState {
  LoginModel loginModel;
  LoginLoaded({required this.loginModel});
}

class LoginError extends AuthState {}

class SignUpLoading extends AuthState {}

class SignUpLoaded extends AuthState {
  RegistrationModel registrationModel;
  SignUpLoaded({required this.registrationModel});
}

class SignUpError extends AuthState {}
