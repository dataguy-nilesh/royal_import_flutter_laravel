class AddUserModel {
  bool? success;
  String? message;
  Data? data;

  AddUserModel({this.success, this.message, this.data});

  AddUserModel.fromJson(Map<String, dynamic> json) {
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
  String? fullname;
  String? type;
  String? email;
  String? contactNo;
  String? status;
  String? pwd;
  String? updatedAt;
  String? createdAt;
  int? id;

  Data(
      {this.fullname,
      this.type,
      this.email,
      this.contactNo,
      this.status,
      this.pwd,
      this.updatedAt,
      this.createdAt,
      this.id});

  Data.fromJson(Map<String, dynamic> json) {
    fullname = json['fullname'];
    type = json['type'];
    email = json['email'];
    contactNo = json['contactNo'];
    status = json['status'];
    pwd = json['pwd'];
    updatedAt = json['updated_at'];
    createdAt = json['created_at'];
    id = json['id'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['fullname'] = fullname;
    data['type'] = type;
    data['email'] = email;
    data['contactNo'] = contactNo;
    data['status'] = status;
    data['pwd'] = pwd;
    data['updated_at'] = updatedAt;
    data['created_at'] = createdAt;
    data['id'] = id;
    return data;
  }
}
