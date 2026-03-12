import 'package:app/models/restaurant-list.dart';

class UserListModel {
  bool? success;
  List<UserData>? data;

  UserListModel({this.success, this.data});

  UserListModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    if (json['data'] != null) {
      data = <UserData>[];
      json['data'].forEach((v) {
        data!.add(UserData.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['success'] = success;
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class UserData {
  int? id;
  String? fullname;
  String? type;
  String? email;
  String? contactNo;
  String? pwd;
  String? status;
  String? activeJob;
  dynamic sendconfirmation;
  dynamic emailVerifiedAt;
  String? deviceToken;
  String? createdAt;
  String? updatedAt;
  dynamic deletedAt;
  List<ResturantDetailsData>? withRestaurant;

  UserData(
      {this.id,
      this.fullname,
      this.type,
      this.email,
      this.contactNo,
      this.pwd,
      this.status,
      this.activeJob,
      this.sendconfirmation,
      this.emailVerifiedAt,
      this.deviceToken,
      this.createdAt,
      this.updatedAt,
      this.deletedAt,
      this.withRestaurant});

  UserData.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    fullname = json['fullname'];
    type = json['type'];
    email = json['email'];
    contactNo = json['contactNo'];
    pwd = json['pwd'];
    status = json['status'];
    activeJob = json['activeJob'];
    sendconfirmation = json['sendconfirmation'];
    emailVerifiedAt = json['email_verified_at'];
    deviceToken = json['device_token'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    deletedAt = json['deleted_at'];
    if (json['with_restaurant'] != null) {
      withRestaurant = <ResturantDetailsData>[];
      json['with_restaurant'].forEach((v) {
        withRestaurant!.add(ResturantDetailsData.fromJson(v));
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
    data['status'] = status;
    data['activeJob'] = activeJob;
    data['sendconfirmation'] = sendconfirmation;
    data['email_verified_at'] = emailVerifiedAt;
    data['device_token'] = deviceToken;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['deleted_at'] = deletedAt;
    if (withRestaurant != null) {
      data['with_restaurant'] = withRestaurant!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}
