import 'dart:convert';
import 'dart:developer';

import 'package:app/constants/strings.dart';
import 'package:app/models/check_login_status.dart';
import 'package:app/models/email-send.dart';
import 'package:app/models/login.dart';
import 'package:app/models/logout.dart';
import 'package:app/models/registration.dart';
import 'package:app/models/reset-password.dart';
import 'package:app/utils/session_manager.dart';
import 'package:http/http.dart' as http;

class AuthAPI {
  Future<RegistrationModel> signUp(Map<String, dynamic> req) async {
    Uri uri = Uri.parse(APIConst.registration);

    return http.post(uri, body: req).then((http.Response response) {
      log("Response : ${response.body}");
      return RegistrationModel.fromJson(jsonDecode(response.body));
    });
  }

  Future<LoginModel> login(Map<String, dynamic> request) async {
    Uri uri = Uri.parse(APIConst.login);
    log(uri.toString());
    return http.post(uri, body: request).then((http.Response response) {
      log(response.body);
      return LoginModel.fromJson(jsonDecode(response.body));
    });
  }

  Future<LogoutModel> logout() async {
    Uri uri = Uri.parse(APIConst.logout);
    log(uri.toString());
    String? token = await SessionManager().getAPIToken();

    return http.get(uri, headers: {
      'Authorization': 'Bearer ${token.toString()}'
    }).then((http.Response response) {
      log(response.body);
      return LogoutModel.fromJson(jsonDecode(response.body));
    });
  }

  Future<CheckLoginStatusModel> checkStatus() async {
    String? token = await SessionManager().getAPIToken();

    Uri uri = Uri.parse(APIConst.checkLoginStatus);
    log(uri.toString());

    return http.post(uri, headers: {
      'Authorization': 'Bearer $token',
      'Accept': 'application/json'
    }, body: {
      'device_token': token
    }).then((http.Response response) {
      log("Response : ${response.body}");
      return CheckLoginStatusModel.fromJson(jsonDecode(response.body));
    });
  }

  Future<EmailSendModel> send(String email) async {
    Uri uri = Uri.parse(APIConst.sendEmail);

    String? token = await SessionManager().getAPIToken();

    return http
        .post(uri, body: {'email': email}).then((http.Response response) {
      log(response.body);
      return EmailSendModel.fromJson(jsonDecode(response.body));
    });
  }

  Future<ResetPswModel> resetPsw(
      String otp, String psw, String confirmPsw) async {
    Uri uri = Uri.parse(APIConst.resetOTP);

    return http.post(uri, body: {
      'code': otp,
      'password': psw,
      'password_confirmation': confirmPsw
    }).then((http.Response response) {
      log(response.body);
      return ResetPswModel.fromJson(jsonDecode(response.body));
    });
  }
}
