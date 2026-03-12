import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:app/models/delete-partner.dart';
import 'package:app/models/partner-update.dart';
import 'package:path/path.dart';
import 'package:app/constants/strings.dart';
import 'package:app/models/partner-add.dart';
import 'package:app/models/partner-list.dart';
import 'package:app/utils/session_manager.dart';
import 'package:http/http.dart' as http;

class PartnerAPI {
  Future<PartnerListModel> list(String id) async {
    Uri uri = Uri.parse('${APIConst.partnerList}$id');
    log(uri.toString());
    String? token = await SessionManager().getAPIToken();

    return http.get(uri, headers: {
      'Accept': 'application/json',
      'Authorization': 'Bearer $token'
    }).then((http.Response response) {
      log(response.body);
      return PartnerListModel.fromJson(jsonDecode(response.body));
    });
  }

  Future<PartnerAddModel> add(
      String resId,
      String partnerName,
      String contactNo,
      File? idProof,
      File? signature,
      String licenseNo,
      String address,
      String sub,
      String postcode,
      String state) async {
    Uri uri = Uri.parse(APIConst.addPartner);

    String? token = await SessionManager().getAPIToken();

    var request = http.MultipartRequest('POST', uri);

    request.headers.addAll({
      'Authorization': 'Bearer $token',
      'Content-Type': 'multipart/form-data',
      'Accept': 'application/json'
    });

    request.fields['partnerName'] = partnerName;
    request.fields['contactNo'] = contactNo;

    if (idProof != null) {
      var stream = http.ByteStream(idProof.openRead());
      var length = await idProof.length();
      var multipartFile = http.MultipartFile(
        'id_proof',
        stream,
        length,
        filename: basename(idProof.path),
      );

      request.files.add(multipartFile);
    }

    if (signature != null) {
      var stream = http.ByteStream(signature.openRead());
      var length = await signature.length();
      var multipartFile = http.MultipartFile(
        'signature',
        stream,
        length,
        filename: basename(signature.path),
      );

      request.files.add(multipartFile);
    }

    request.fields['restaurant_id'] = resId;
    request.fields['licenseNo'] = licenseNo;
    request.fields['address'] = address;
    request.fields['suburb'] = sub;
    request.fields['postcode'] = postcode;
    request.fields['state'] = state;

    var streamResponse = await request.send();

    final response = await http.Response.fromStream(streamResponse);
    log(response.body);
    return PartnerAddModel.fromJson(jsonDecode(response.body));
  }

  Future<PartnerUpdateModel> update(
      String partnerId,
      String resId,
      String partnerName,
      String contactNo,
      File? idProof,
      File? signature,
      String licenseNo,
      String address,
      String sub,
      String postcode,
      String state) async {
    Uri uri = Uri.parse('${APIConst.updatePartner}$partnerId?_method=PUT');

    String? token = await SessionManager().getAPIToken();

    var request = http.MultipartRequest('POST', uri);

    request.headers.addAll({
      'Authorization': 'Bearer $token',
      'Content-Type': 'multipart/form-data',
      'Accept': 'application/json'
    });

    request.fields['partnerName'] = partnerName;
    request.fields['contactNo'] = contactNo;

    if (idProof != null) {
      var stream = http.ByteStream(idProof.openRead());
      var length = await idProof.length();
      var multipartFile = http.MultipartFile(
        'id_proof',
        stream,
        length,
        filename: basename(idProof.path),
      );

      request.files.add(multipartFile);
    }

    if (signature != null) {
      var stream = http.ByteStream(signature.openRead());
      var length = await signature.length();
      var multipartFile = http.MultipartFile(
        'signature',
        stream,
        length,
        filename: basename(signature.path),
      );

      request.files.add(multipartFile);
    }

    request.fields['restaurant_id'] = resId;
    request.fields['licenseNo'] = licenseNo;
    request.fields['address'] = address;
    request.fields['suburb'] = sub;
    request.fields['postcode'] = postcode;
    request.fields['state'] = state;

    var streamResponse = await request.send();

    final response = await http.Response.fromStream(streamResponse);
    log(response.body);
    return PartnerUpdateModel.fromJson(jsonDecode(response.body));
  }

  Future<DeletePartnerModel> delete(String id) async {
    Uri uri = Uri.parse('${APIConst.deletePartner}$id');

    String? token = await SessionManager().getAPIToken();

    return http.delete(uri, headers: {
      'Accept': 'application/json',
      'Authorization': 'Bearer $token'
    }).then((http.Response response) {
      return DeletePartnerModel.fromJson(jsonDecode(response.body));
    });
  }
}
