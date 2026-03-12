import 'dart:convert';
import 'dart:developer';

import 'package:app/constants/strings.dart';
import 'package:app/models/brand-add.dart';
import 'package:app/models/brand-delete.dart';
import 'package:app/models/brand-update.dart';
import 'package:app/models/category-list.dart';
import 'package:app/models/category.dart';
import 'package:app/models/delete-category.dart';
import 'package:app/models/update-category.dart';
import 'package:app/utils/session_manager.dart';
import 'package:http/http.dart' as http;

class CategoryAPI {
  Future<CategoryModel> add(Map<String, dynamic> req) async {
    Uri uri = Uri.parse(APIConst.addCategory);

    String? token = await SessionManager().getAPIToken();
    log(req.toString());
    return http
        .post(uri,
            headers: {
              'Accept': 'application/json',
              'Authorization': 'Bearer $token'
            },
            body: req)
        .then((http.Response response) {
      log(response.body);
      return CategoryModel.fromJson(jsonDecode(response.body));
    });
  }

  Future<CategoryListModel> list(String type) async {
    Uri uri = Uri.parse('${APIConst.categoryList}$type');
    log(uri.toString());
    String? token = await SessionManager().getAPIToken();
    return http.get(uri, headers: {
      'Accept': 'application/json',
      'Authorization': 'Bearer $token'
    }).then((http.Response response) {
      log(response.body);
      return CategoryListModel.fromJson(jsonDecode(response.body));
    });
  }

  Future<UpdateCategoryModel> update(
      String id, Map<String, dynamic> req) async {
    Uri uri = Uri.parse('${APIConst.updateCategory}$id');
    log(uri.toString());
    String? token = await SessionManager().getAPIToken();

    return http
        .put(uri,
            headers: {
              'Accept': 'application/json',
              'Authorization': 'Bearer $token'
            },
            body: req)
        .then((http.Response response) {
      log(response.body);
      return UpdateCategoryModel.fromJson(jsonDecode(response.body));
    });
  }

  Future<DeleteCategoryModel> delete(String id) async {
    Uri uri = Uri.parse('${APIConst.deleteCategory}$id');
    log(uri.toString());
    String? token = await SessionManager().getAPIToken();

    return http.delete(
      uri,
      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'},
    ).then((http.Response response) {
      log(response.body);
      return DeleteCategoryModel.fromJson(jsonDecode(response.body));
    });
  }

  Future<AddBrandModel> addBrand(Map<String, dynamic> req) async {
    Uri uri = Uri.parse(APIConst.addBrand);
    log(req.toString());
    String? token = await SessionManager().getAPIToken();

    return http
        .post(uri,
            headers: {
              'Accept': 'application/json',
              'Authorization': 'Bearer $token'
            },
            body: req)
        .then((http.Response response) {
      log(response.body);
      return AddBrandModel.fromJson(jsonDecode(response.body));
    });
  }

  Future<UpdateBrandModel> updateBrand(
      String id, Map<String, dynamic> req) async {
    Uri uri = Uri.parse('${APIConst.updateBrand}$id');
    log(req.toString());
    String? token = await SessionManager().getAPIToken();

    return http
        .put(uri,
            headers: {
              'Accept': 'application/json',
              'Authorization': 'Bearer $token'
            },
            body: req)
        .then((http.Response response) {
      log(response.body);
      return UpdateBrandModel.fromJson(jsonDecode(response.body));
    });
  }

  Future<DeleteBrandModel> deleteBrand(String id) async {
    Uri uri = Uri.parse('${APIConst.deleteBrand}$id');

    String? token = await SessionManager().getAPIToken();

    return http.delete(
      uri,
      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'},
    ).then((http.Response response) {
      log(response.body);
      return DeleteBrandModel.fromJson(jsonDecode(response.body));
    });
  }
}
