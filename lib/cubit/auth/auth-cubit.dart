import 'package:app/cubit/auth/ath-state.dart';
import 'package:app/models/email-send.dart';
import 'package:app/models/login.dart';
import 'package:app/models/registration.dart';
import 'package:app/models/reset-password.dart';
import 'package:app/repository/auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthAPI authAPI;
  AuthCubit(this.authAPI) : super(AuthInitiate());

  signUp(Map<String, dynamic> req) async {
    // try {
    emit(SignUpLoading());
    RegistrationModel registrationModel = await authAPI.signUp(req);
    emit(SignUpLoaded(registrationModel: registrationModel));
    // } catch (e) {
    //   emit(SignUpError());
    // }
  }

  login(Map<String, dynamic> req) async {
    try {
      emit(LoginLoading());
      LoginModel loginModel = await authAPI.login(req);
      emit(LoginLoaded(loginModel: loginModel));
    } catch (e) {
      emit(LoginError());
    }
  }

  send(String email) async {
    try {
      emit(ForgetPswLoading());
      EmailSendModel emailSendModel = await authAPI.send(email);
      emit(ForgetPswLoaded(emailSendModel: emailSendModel));
    } catch (e) {
      emit(ForgetPswError());
    }
  }

  reset(String code, String psw, String confirmPsw) async {
    try {
      emit(ResetPswLoading());
      ResetPswModel resetPswModel =
          await authAPI.resetPsw(code, psw, confirmPsw);
      emit(ResetPswLoaded(resetPswModel: resetPswModel));
    } catch (e) {
      emit(ResetPswError());
    }
  }
}
