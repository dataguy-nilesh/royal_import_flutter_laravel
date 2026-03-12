import 'package:app/models/email-send.dart';
import 'package:app/models/login.dart';
import 'package:app/models/registration.dart';
import 'package:app/models/reset-password.dart';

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

class ForgetPswLoading extends AuthState {}

class ForgetPswLoaded extends AuthState {
  final EmailSendModel emailSendModel;
  ForgetPswLoaded({required this.emailSendModel});
}

class ForgetPswError extends AuthState {}

class ResetPswLoading extends AuthState {}

class ResetPswLoaded extends AuthState {
  ResetPswModel resetPswModel;
  ResetPswLoaded({required this.resetPswModel});
}

class ResetPswError extends AuthState {}
