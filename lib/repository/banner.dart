import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:app/models/banner-add.dart';
import 'package:app/models/banner-delete.dart';
import 'package:app/models/banner-list.dart';
import 'package:http/http.dart' as http;
import 'package:app/constants/strings.dart';
import 'package:app/utils/session_manager.dart';
import 'package:path/path.dart';

class BannerAPI {
  Future<AddBannerModel> addBanner(File? image) async {
    Uri uri = Uri.parse(APIConst.addBanner);

    String? token = await SessionManager().getAPIToken();

    var request = http.MultipartRequest('POST', uri);

    request.headers.addAll({
      'Authorization': 'Bearer $token',
      'Content-Type': 'multipart/form-data',
      'Accept': 'application/json'
    });

    if (image != null) {
      var stream = http.ByteStream(image.openRead());
      var length = await image.length();
      var multipartFile = http.MultipartFile(
        'images',
        stream,
        length,
        filename: basename(image.path),
      );

      request.files.add(multipartFile);
    }

    var streamResponse = await request.send();

    final response = await http.Response.fromStream(streamResponse);
    log(response.body);
    return AddBannerModel.fromJson(jsonDecode(response.body));
  }

  Future<BannerListModel> list() async {
    Uri uri = Uri.parse(APIConst.bannerList);

    String? token = await SessionManager().getAPIToken();

    return http.get(uri, headers: {
      'Accept': 'application/json',
      'Authorization': 'Bearer $token'
    }).then((http.Response response) {
      return BannerListModel.fromJson(jsonDecode(response.body));
    });
  }

  Future<DeleteBannerModel> delete(String id) async {
    Uri uri = Uri.parse('${APIConst.deleteBanner}$id');

    String? token = await SessionManager().getAPIToken();

    return http.delete(uri, headers: {
      'Accept': 'application/json',
      'Authorization': 'Bearer $token'
    }).then((http.Response response) {
      return DeleteBannerModel.fromJson(jsonDecode(response.body));
    });
  }
}
