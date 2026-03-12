import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:app/models/update-order.dart';
import 'package:path/path.dart';
import 'package:app/constants/strings.dart';
import 'package:app/models/add-remove-qty.dart';
import 'package:app/models/change-order-status.dart';
import 'package:app/models/delete-category%20copy.dart';
import 'package:app/models/emp_order_list.dart';
import 'package:app/models/order-add.dart';
import 'package:app/models/order-list.dart';
import 'package:app/models/regular_order_list.dart';
import 'package:app/utils/session_manager.dart';
import 'package:http/http.dart' as http;

class OrderAPI {
  Future<RegularOrderListModel> regularOrderList() async {
    Uri uri = Uri.parse(APIConst.regularOrderList);

    String? token = await SessionManager().getAPIToken();

    return http.post(uri, headers: {
      'Accept': 'application/json',
      'Authorization': 'Bearer $token'
    }).then((http.Response response) {
      return RegularOrderListModel.fromJson(jsonDecode(response.body));
    });
  }

  Future<AddRemoveQtyModel> addRemove(Map<String, dynamic> req) async {
    Uri uri = Uri.parse(APIConst.updateQty);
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
      return AddRemoveQtyModel.fromJson(jsonDecode(response.body));
    });
  }

  Future<AddOrderModel> addOrder(List<Map<String, dynamic>> list) async {
    Uri uri = Uri.parse(APIConst.addOrder);

    String? token = await SessionManager().getAPIToken();
    log(list.toString());
    return http
        .post(uri,
            headers: {
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
              'Content-Type': 'application/json',
            },
            body: jsonEncode(list))
        .then((http.Response response) {
      log(response.body);
      return AddOrderModel.fromJson(jsonDecode(response.body));
    });
  }

  Future<OrderListModel> list() async {
    Uri uri = Uri.parse(APIConst.orderList);

    String? token = await SessionManager().getAPIToken();

    return http.get(uri, headers: {
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json'
    }).then((http.Response response) {
      log(response.body);
      return OrderListModel.fromJson(jsonDecode(response.body));
    });
  }

  Future<ChangeOrderStatusModel> change(Map<String, dynamic> req) async {
    Uri uri = Uri.parse(APIConst.changeOrderStatus);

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
      return ChangeOrderStatusModel.fromJson(jsonDecode(response.body));
    });
  }

  Future<EmployeeOrderListModel> empOrderList() async {
    Uri uri = Uri.parse(APIConst.orderList);
    String? token = await SessionManager().getAPIToken();

    return http.get(uri, headers: {
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json'
    }).then((http.Response response) {
      log(response.body);
      return EmployeeOrderListModel.fromJson(jsonDecode(response.body));
    });
  }

  Future<AddReceiptUrlModel> addReceiptUrl(String id, File? contract) async {
    Uri uri = Uri.parse(APIConst.addReceiptUrl);
    log(uri.toString());
    String? token = await SessionManager().getAPIToken();
    log(contract!.path.toString());
    var request = http.MultipartRequest('POST', uri);

    request.headers.addAll({
      'Authorization': 'Bearer $token',
      'Content-Type': 'multipart/form-data',
      'Accept': 'application/json'
    });

    var stream = http.ByteStream(contract.openRead());
    var length = await contract.length();
    request.fields['receipt_no'] = id;
    var multipartFile = http.MultipartFile(
      'receipt_url',
      stream,
      length,
      filename: basename(contract.path),
    );

    request.files.add(multipartFile);

    var streamResponse = await request.send();

    final response = await http.Response.fromStream(streamResponse);
    log(response.body);
    return AddReceiptUrlModel.fromJson(jsonDecode(response.body));
  }

  Future<UpdateOrderModel> updateOrder(
      String orderId, List<Map<String, dynamic>> list) async {
    Uri uri = Uri.parse('${APIConst.updateOrder}$orderId');

    String? token = await SessionManager().getAPIToken();
    log(list.toString());
    return http
        .put(uri,
            headers: {
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
              'Content-Type': 'application/json',
            },
            body: jsonEncode(list))
        .then((http.Response response) {
      log(response.body);
      return UpdateOrderModel.fromJson(jsonDecode(response.body));
    });
  }
}
