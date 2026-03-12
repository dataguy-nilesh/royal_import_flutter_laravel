import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:app/models/cart-add.dart';
import 'package:app/models/product-delete.dart';
import 'package:app/models/updae-product.dart';
import 'package:http/http.dart' as http;
import 'package:app/constants/strings.dart';
import 'package:app/models/add_product.dart';
import 'package:app/utils/session_manager.dart';

class ProductAPI {
  Future<AddProductModel> add(String catId, String brandId, File? image,
      String desc, String mainCatId) async {
    Uri uri = Uri.parse(APIConst.addProduct);

    String? token = await SessionManager().getAPIToken();

    var request = http.MultipartRequest('POST', uri);

    request.headers.addAll({
      'Authorization': 'Bearer $token',
      'Content-Type': 'multipart/form-data',
      'Accept': 'application/json'
    });

    request.fields['category_id'] = catId;
    request.fields['brandIDs'] = brandId;
    request.fields['main_category_id'] = mainCatId;
    // if (image != null) {
    //   var stream = http.ByteStream(image.openRead());
    //   var length = await image.length();
    //   var multipartFile = http.MultipartFile(
    //     'image',
    //     stream,
    //     length,
    //     filename: basename(image.path),
    //   );

    //   request.files.add(multipartFile);
    // }

    request.fields['desc'] = desc;

    var streamResponse = await request.send();

    final response = await http.Response.fromStream(streamResponse);
    log(response.body);
    return AddProductModel.fromJson(jsonDecode(response.body));
  }

  Future<ProductDeleteModel> delete(String id) async {
    Uri uri = Uri.parse('${APIConst.deleteProduct}$id');
    log(uri.toString());
    String? token = await SessionManager().getAPIToken();

    return http.delete(
      uri,
      headers: {'Accept': 'application/json', 'Authorization': 'Bearer $token'},
    ).then((http.Response response) {
      log(response.body);
      return ProductDeleteModel.fromJson(jsonDecode(response.body));
    });
  }

  Future<UpdateProductModel> update(String id, String catId, String brandId,
      File? image, String desc, String mainCatId) async {
    Uri uri = Uri.parse('${APIConst.updateProduct}$id?_method=PUT');

    String? token = await SessionManager().getAPIToken();

    var request = http.MultipartRequest('POST', uri);

    request.headers.addAll({
      'Authorization': 'Bearer $token',
      'Content-Type': 'multipart/form-data',
      'Accept': 'application/json'
    });

    request.fields['category_id'] = catId;
    request.fields['brandIDs'] = brandId;
    request.fields['main_category_id'] = mainCatId;
    // if (image != null) {
    //   var stream = http.ByteStream(image.openRead());
    //   var length = await image.length();
    //   var multipartFile = http.MultipartFile(
    //     'image',
    //     stream,
    //     length,
    //     filename: basename(image.path),
    //   );

    //   request.files.add(multipartFile);
    // }

    request.fields['desc'] = desc;

    var streamResponse = await request.send();

    final response = await http.Response.fromStream(streamResponse);
    log(response.body);
    return UpdateProductModel.fromJson(jsonDecode(response.body));
  }

  Future<AddCartModel> addToCart(String productId, String inCart) async {
    Uri uri = Uri.parse(APIConst.addCartItem);

    String? token = await SessionManager().getAPIToken();

    return http.post(uri, headers: {
      'Authorization': 'Bearer $token',
      'Accept': 'application/json'
    }, body: {
      'product_id': productId,
      'in_cart': inCart
    }).then((http.Response response) {
      log(response.body);
      return AddCartModel.fromJson(jsonDecode(response.body));
    });
  }
}
