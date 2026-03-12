import 'package:app/models/restaurant-list.dart';

class GetUserDataModel {
  bool? success;
  UserDetails? data;

  GetUserDataModel({this.success, this.data});

  GetUserDataModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    data = json['data'] != null ? UserDetails.fromJson(json['data']) : null;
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

class UserDetails {
  int? id;
  String? fullname;
  String? type;
  String? email;
  String? contactNo;
  String? pwd;
  String? profile;
  String? nationalId;
  String? status;
  String? activeJob;
  dynamic sendconfirmation;
  String? emailVerifiedAt;
  dynamic deviceToken;
  String? createdAt;
  String? updatedAt;
  dynamic deletedAt;
  List<ResturantDetailsData>? restaurant;
  UserDetails(
      {this.id,
      this.fullname,
      this.type,
      this.email,
      this.contactNo,
      this.pwd,
      this.profile,
      this.nationalId,
      this.status,
      this.activeJob,
      this.sendconfirmation,
      this.emailVerifiedAt,
      this.deviceToken,
      this.createdAt,
      this.updatedAt,
      this.deletedAt,
      this.restaurant});

  UserDetails.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    fullname = json['fullname'];
    type = json['type'];
    email = json['email'];
    contactNo = json['contactNo'];
    pwd = json['pwd'];
    profile = json['profile'];
    nationalId = json['nationalId'];
    status = json['status'];
    activeJob = json['activeJob'];
    sendconfirmation = json['sendconfirmation'];
    emailVerifiedAt = json['email_verified_at'];
    deviceToken = json['device_token'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    deletedAt = json['deleted_at'];
    if (json['with_restaurant'] != null) {
      restaurant = <ResturantDetailsData>[];
      json['with_restaurant'].forEach((v) {
        restaurant!.add(ResturantDetailsData.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['fullname'] = fullname;
    data['type'] = type;
    data['email'] = email;
    data['contactNo'] = contactNo;
    data['pwd'] = pwd;
    data['profile'] = profile;
    data['nationalId'] = nationalId;
    data['status'] = status;
    data['activeJob'] = activeJob;
    data['sendconfirmation'] = sendconfirmation;
    data['email_verified_at'] = emailVerifiedAt;
    data['device_token'] = deviceToken;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['deleted_at'] = deletedAt;
    if (restaurant != null) {
      data['with_restaurant'] = restaurant!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}
