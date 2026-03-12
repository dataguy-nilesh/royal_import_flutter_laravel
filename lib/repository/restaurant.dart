import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:app/constants/strings.dart';
import 'package:app/models/restaurant-create.dart';
import 'package:app/models/restaurant-list.dart';
import 'package:app/models/restaurant-update.dart';
import 'package:app/models/resturant-details.dart';
import 'package:app/models/user-restaurant.dart';
import 'package:app/utils/session_manager.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart';

class RestaurantAPI {
  Future<AddRestaurantModel> add(
      String tradingName,
      String businessType,
      String businessName,
      String abcAcn,
      String estMonthly,
      String businessYear,
      File? image,
      String address,
      String userId,
      String sub,
      String postcode,
      String state) async {
    Uri uri = Uri.parse(APIConst.addRestaurant);

    String? token = await SessionManager().getAPIToken();

    var request = http.MultipartRequest('POST', uri);

    request.headers.addAll({
      'Authorization': 'Bearer $token',
      'Content-Type': 'multipart/form-data',
      'Accept': 'application/json'
    });

    request.fields['trading_name'] = tradingName;
    request.fields['business_type'] = businessType;
    request.fields['business_name'] = businessName;
    request.fields['abn_acn'] = abcAcn;
    request.fields['est_monthly_req'] = estMonthly;
    request.fields['b_year'] = businessYear;
    request.fields['sub'] = sub;
    request.fields['postcode'] = postcode;
    request.fields['state'] = state;

    if (image != null) {
      var stream = http.ByteStream(image.openRead());
      var length = await image.length();
      var multipartFile = http.MultipartFile(
        'b_image',
        stream,
        length,
        filename: basename(image.path),
      );

      request.files.add(multipartFile);
    }

    request.fields['address'] = address;
    request.fields['user_id'] = userId;
    var streamResponse = await request.send();

    final response = await http.Response.fromStream(streamResponse);
    log(response.body);
    return AddRestaurantModel.fromJson(jsonDecode(response.body));
  }

  Future<UserRestaurantModel> restauntDetails(String id) async {
    Uri uri = Uri.parse('${APIConst.getOneRestauntDetails}$id');
    log(uri.toString());
    String? token = await SessionManager().getAPIToken();

    return http.get(uri, headers: {
      'Authorization': 'Bearer $token',
      'Accept': 'application/json'
    }).then((http.Response response) {
      log(response.body);
      return UserRestaurantModel.fromJson(jsonDecode(response.body));
    });
  }

  Future<RestaurantListModel> list() async {
    Uri uri = Uri.parse(APIConst.restaurantList);

    String? token = await SessionManager().getAPIToken();

    return http.get(uri, headers: {
      'Authorization': 'Bearer $token',
      'Accept': 'application/json'
    }).then((http.Response response) {
      return RestaurantListModel.fromJson(jsonDecode(response.body));
    });
  }

  Future<RestaurantUpdateModel> update(
      String id,
      String tradingName,
      String businessType,
      String businessName,
      String abcAcn,
      String estMonthly,
      String businessYear,
      File? image,
      String address,
      String userId,
      String sub,
      String postcode,
      String state) async {
    Uri uri = Uri.parse('${APIConst.updateRestaurant}$id?_method=PUT');

    String? token = await SessionManager().getAPIToken();

    var request = http.MultipartRequest('POST', uri);

    request.headers.addAll({
      'Authorization': 'Bearer $token',
      'Content-Type': 'multipart/form-data',
      'Accept': 'application/json'
    });

    request.fields['trading_name'] = tradingName;
    request.fields['business_type'] = businessType;
    request.fields['business_name'] = businessName;
    request.fields['abn_acn'] = abcAcn;
    request.fields['est_monthly_req'] = estMonthly;
    request.fields['b_year'] = businessYear;
    request.fields['sub'] = sub;
    request.fields['postcode'] = postcode;
    request.fields['state'] = state;

    if (image != null) {
      var stream = http.ByteStream(image.openRead());
      var length = await image.length();
      var multipartFile = http.MultipartFile(
        'b_image',
        stream,
        length,
        filename: basename(image.path),
      );

      request.files.add(multipartFile);
    }

    request.fields['address'] = address;
    request.fields['user_id'] = userId;
    var streamResponse = await request.send();

    final response = await http.Response.fromStream(streamResponse);
    log(response.body);
    return RestaurantUpdateModel.fromJson(jsonDecode(response.body));
  }

  Future<RestaurantUpdateModel> updateContract(
      String id, File? contract) async {
    Uri uri = Uri.parse('${APIConst.updateRestaurant}$id?_method=PUT');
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
    var multipartFile = http.MultipartFile(
      'contracturl',
      stream,
      length,
      filename: basename(contract.path),
    );

    request.files.add(multipartFile);

    var streamResponse = await request.send();

    final response = await http.Response.fromStream(streamResponse);
    log(response.body);
    return RestaurantUpdateModel.fromJson(jsonDecode(response.body));
  }

  Future<RestaurantDetailsModel> details(String id) async {
    Uri uri = Uri.parse('${APIConst.restaurantDetails}$id');

    String? token = await SessionManager().getAPIToken();

    return http.get(uri, headers: {
      'Authorization': 'Bearer $token',
      'Accept': 'application/json'
    }).then((http.Response response) {
      return RestaurantDetailsModel.fromJson(jsonDecode(response.body));
    });
  }
}
