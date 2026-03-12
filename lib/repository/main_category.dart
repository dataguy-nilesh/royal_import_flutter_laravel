import 'dart:convert';
import 'dart:developer';

import 'package:app/constants/strings.dart';
import 'package:app/models/add_main_category.dart';
import 'package:app/models/delete_main_category.dart';
import 'package:app/models/main_category_list.dart';
import 'package:app/models/update-main-category.dart';
import 'package:app/utils/session_manager.dart';
import 'package:http/http.dart' as http;

class MainCategoryAPI {
  Future<MainCategoryListModel> list() async {
    String? token = await SessionManager().getAPIToken();

    Uri uri = Uri.parse(APIConst.mainCategoryList);

    return http.get(uri, headers: {
      'Accept': 'application/json',
      'Authorization': "Bearer $token"
    }).then((http.Response response) {
      log(response.body);
      return MainCategoryListModel.fromJson(jsonDecode(response.body));
    });
  }

  Future<AddMainCategoryModel> add(String name) async {
    String? token = await SessionManager().getAPIToken();

    Uri uri = Uri.parse(APIConst.addMainCategory);
    log(name);
    return http.post(uri, headers: {
      'Accept': 'application/json',
      'Authorization': "Bearer $token"
    }, body: {
      'main_category_name': name
    }).then((http.Response response) {
      log(response.body);
      return AddMainCategoryModel.fromJson(jsonDecode(response.body));
    });
  }

  Future<UpdateMainCategoryModel> update(String id, String name) async {
    String? token = await SessionManager().getAPIToken();

    Uri uri = Uri.parse("${APIConst.updateMainCategory}$id");
    log(name);
    return http.put(uri, headers: {
      'Accept': 'application/json',
      'Authorization': "Bearer $token"
    }, body: {
      'main_category_name': name
    }).then((http.Response response) {
      log(response.body);
      return UpdateMainCategoryModel.fromJson(jsonDecode(response.body));
    });
  }

  Future<DeleteMainCategoryModel> delete(String id) async {
    String? token = await SessionManager().getAPIToken();

    Uri uri = Uri.parse("${APIConst.deleteMainCategory}$id");

    return http.delete(
      uri,
      headers: {'Accept': 'application/json', 'Authorization': "Bearer $token"},
    ).then((http.Response response) {
      log(response.body);
      return DeleteMainCategoryModel.fromJson(jsonDecode(response.body));
    });
  }
}
