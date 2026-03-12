import 'dart:convert';
import 'dart:developer';

import 'package:app/constants/strings.dart';
import 'package:app/models/get_user_data.dart';
import 'package:app/models/user-add.dart';
import 'package:app/models/user-delete.dart';
import 'package:app/models/user-details.dart';
import 'package:app/models/user-list.dart';
import 'package:app/models/user-update.dart';
import 'package:app/utils/session_manager.dart';
import 'package:http/http.dart' as http;

class UserAPI {
  Future<GetUserDataModel> getUser(userId) async {
    // String? userId = await SessionManager().getUserId();
    String? token = await SessionManager().getAPIToken();
    Uri uri = Uri.parse('${APIConst.getUser}$userId');
    log(uri.toString());
    return http.get(uri, headers: {'Authorization': 'Bearer $token'}).then(
        (http.Response response) {
      log(response.body);
      return GetUserDataModel.fromJson(jsonDecode(response.body));
    });
  }

  Future<AddUserModel> add(Map<String, dynamic> req) async {
    Uri uri = Uri.parse(APIConst.addUser);

    String? token = await SessionManager().getAPIToken();

    return http
        .post(uri,
            headers: {
              'Authorization': 'Bearer $token',
              'Accept': 'application/json'
            },
            body: req)
        .then((http.Response response) {
      return AddUserModel.fromJson(jsonDecode(response.body));
    });
  }

  Future<UserListModel> userList() async {
    String? token = await SessionManager().getAPIToken();
    Uri uri = Uri.parse(APIConst.getAllUser);
    log(uri.toString());
    return http.get(uri, headers: {'Authorization': 'Bearer $token'}).then(
        (http.Response response) {
      log(response.body);
      return UserListModel.fromJson(jsonDecode(response.body));
    });
  }

  Future<UpdateUserModel> update(String id, Map<String, dynamic> req) async {
    Uri uri = Uri.parse('${APIConst.updateUser}$id?_method=PUT');

    String? token = await SessionManager().getAPIToken();

    return http
        .post(uri,
            headers: {
              'Authorization': 'Bearer $token',
              'Accept': 'application/json'
            },
            body: req)
        .then((http.Response response) {
      return UpdateUserModel.fromJson(jsonDecode(response.body));
    });
  }

  Future<DeleteUserModel> deleteUser(String id) async {
    Uri uri = Uri.parse('${APIConst.deleteUser}$id');

    String? token = await SessionManager().getAPIToken();

    return http.delete(
      uri,
      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'},
    ).then((http.Response response) {
      log(response.body);
      return DeleteUserModel.fromJson(jsonDecode(response.body));
    });
  }

  Future<UserDetailsModel> details(String id) async {
    String? token = await SessionManager().getAPIToken();
    Uri uri = Uri.parse('${APIConst.userDetails}$id');
    log(uri.toString());
    return http.get(uri, headers: {'Authorization': 'Bearer $token'}).then(
        (http.Response response) {
      log(response.body);
      return UserDetailsModel.fromJson(jsonDecode(response.body));
    });
  }
}
