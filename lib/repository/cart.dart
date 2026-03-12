import 'dart:convert';
import 'dart:developer';

import 'package:app/constants/strings.dart';
import 'package:app/models/cart-add.dart';
import 'package:app/models/cart-delete.dart';
import 'package:app/models/cart-list.dart';
import 'package:app/models/cart-remove.dart';
import 'package:app/utils/session_manager.dart';
import 'package:http/http.dart' as http;

class CartAPI {
  Future<CartListModel> list() async {
    Uri uri = Uri.parse(APIConst.cartlistItem);

    String? token = await SessionManager().getAPIToken();

    return http.get(uri, headers: {
      'Accept': ' application/json',
      'Authorization': 'Bearer $token'
    }).then((http.Response response) {
      return CartListModel.fromJson(jsonDecode(response.body));
    });
  }

  Future<AddCartModel> add(
      String userId, String productId, String mainCategoryId) async {
    Uri uri = Uri.parse(APIConst.addCart);
    log(userId.toString());
    String? token = await SessionManager().getAPIToken();

    return http.post(uri, headers: {
      'Accept': ' application/json',
      'Authorization': 'Bearer $token'
    }, body: {
      'user_id': userId,
      'product_id': productId,
      'main_category_id': mainCategoryId
    }).then((http.Response response) {
      log(response.body);
      return AddCartModel.fromJson(jsonDecode(response.body));
    });
  }

  Future<RemoveCartModel> remove(String productId) async {
    Uri uri = Uri.parse('${APIConst.removeCart}$productId');
    log(uri.toString());
    String? token = await SessionManager().getAPIToken();

    return http.delete(uri, headers: {
      'Accept': ' application/json',
      'Authorization': 'Bearer $token'
    }).then((http.Response response) {
      log(response.body);
      return RemoveCartModel.fromJson(jsonDecode(response.body));
    });
  }

  Future<DeleteCartModel> delete(String cartId) async {
    Uri uri = Uri.parse('${APIConst.removeCartItem}$cartId');
    log(uri.toString());
    String? token = await SessionManager().getAPIToken();

    return http.delete(uri, headers: {
      'Accept': ' application/json',
      'Authorization': 'Bearer $token'
    }).then((http.Response response) {
      log(response.body);
      return DeleteCartModel.fromJson(jsonDecode(response.body));
    });
  }
}
