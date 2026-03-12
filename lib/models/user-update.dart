class UpdateUserModel {
  bool? success;
  String? message;
  Data? data;

  UpdateUserModel({this.success, this.message, this.data});

  UpdateUserModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    message = json['message'];
    data = json['data'] != null ? Data.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['success'] = success;
    data['message'] = message;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class Data {
  int? id;
  String? fullname;
  String? type;
  String? email;
  String? contactNo;
  String? pwd;
  String? status;
  dynamic activeJob;
  dynamic sendconfirmation;
  dynamic emailVerifiedAt;
  dynamic deviceToken;
  String? createdAt;
  String? updatedAt;
  dynamic deletedAt;

  Data(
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
      this.deletedAt});

  Data.fromJson(Map<String, dynamic> json) {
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
    return data;
  }
}
