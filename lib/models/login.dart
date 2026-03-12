class LoginModel {
  bool? success;
  String? message;
  Data? data;

  LoginModel({this.success, this.message, this.data});

  LoginModel.fromJson(Map<String, dynamic> json) {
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
  String? token;
  int? id;
  String? fullname;
  String? type;
  String? profile;

  Data({this.token, this.id, this.fullname, this.type, this.profile});

  Data.fromJson(Map<String, dynamic> json) {
    token = json['token'];
    id = json['id'];
    fullname = json['fullname'];
    type = json['type'];
    profile = json['profile'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['token'] = token;
    data['id'] = id;
    data['fullname'] = fullname;
    data['type'] = type;
    data['profile'] = profile;
    return data;
  }
}
