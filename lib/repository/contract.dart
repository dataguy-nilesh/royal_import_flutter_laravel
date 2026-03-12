import 'dart:convert';
import 'dart:developer';

import 'package:app/constants/strings.dart';
import 'package:app/models/contract-add.dart';
import 'package:app/models/contract-update.dart';
import 'package:app/models/contract_details.dart';
import 'package:app/utils/session_manager.dart';
import 'package:http/http.dart' as http;

class ContractAPI {
  Future<ContractAddModel> add(String text) async {
    Uri uri = Uri.parse(APIConst.addContract);

    String? token = await SessionManager().getAPIToken();

    return http.post(uri, headers: {
      'Accept': 'application/json',
      'Authorization': 'Bearer $token'
    }, body: {
      'contract': text
    }).then((http.Response response) {
      return ContractAddModel.fromJson(jsonDecode(response.body));
    });
  }

  Future<ContractUpdateModel> update(String id, String text) async {
    Uri uri = Uri.parse('${APIConst.updateContract}$id');
    log(uri.toString());
    String? token = await SessionManager().getAPIToken();

    return http.put(uri, headers: {
      'Accept': 'application/json',
      'Authorization': 'Bearer $token'
    }, body: {
      'contract': text
    }).then((http.Response response) {
      log(response.body);
      return ContractUpdateModel.fromJson(jsonDecode(response.body));
    });
  }

  Future<ContractModel> details() async {
    Uri uri = Uri.parse(APIConst.contractDetails);

    String? token = await SessionManager().getAPIToken();

    return http.get(
      uri,
      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'},
    ).then((http.Response response) {
      return ContractModel.fromJson(jsonDecode(response.body));
    });
  }
}
