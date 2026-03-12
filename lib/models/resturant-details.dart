import 'package:app/models/restaurant-list.dart';

class RestaurantDetailsModel {
  bool? success;
  ResturantDetailsData? data;

  RestaurantDetailsModel({this.success, this.data});

  RestaurantDetailsModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    data = json['data'] != null
        ? ResturantDetailsData.fromJson(json['data'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['success'] = success;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}
