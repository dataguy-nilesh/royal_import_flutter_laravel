import 'package:app/cubit/auth/ath-state.dart';
import 'package:app/models/login.dart';
import 'package:app/models/registration.dart';
import 'package:app/repository/auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthAPI authAPI;
  AuthCubit(this.authAPI) : super(AuthInitiate());

  signUp(Map<String, dynamic> req) async {
    try {
      emit(SignUpLoading());
      RegistrationModel registrationModel = await authAPI.signUp(req);
      emit(SignUpLoaded(registrationModel: registrationModel));
    } catch (e) {
      emit(SignUpError());
    }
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
}
