class RegistrationModel {
  bool? success;
  String? message;
  Data? data;

  RegistrationModel({this.success, this.message, this.data});

  RegistrationModel.fromJson(Map<String, dynamic> json) {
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
  String? email;
  String? contactNo;
  String? nationalId;
  String? updatedAt;
  String? createdAt;
  int? id;

  Data(
      {this.fullname,
      this.email,
      this.contactNo,
      this.nationalId,
      this.updatedAt,
      this.createdAt,
      this.id});

  Data.fromJson(Map<String, dynamic> json) {
    fullname = json['fullname'];
    email = json['email'];
    contactNo = json['contactNo'];
    nationalId = json['nationalId'];
    updatedAt = json['updated_at'];
    createdAt = json['created_at'];
    id = json['id'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['fullname'] = fullname;
    data['email'] = email;
    data['contactNo'] = contactNo;
    data['nationalId'] = nationalId;
    data['updated_at'] = updatedAt;
    data['created_at'] = createdAt;
    data['id'] = id;
    return data;
  }
}
