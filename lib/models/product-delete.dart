class ProductDeleteModel {
  bool? success;
  String? message;
  String? id;

  ProductDeleteModel({this.success, this.message, this.id});

  ProductDeleteModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    message = json['message'];
    id = json['id'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['success'] = success;
    data['message'] = message;
    data['id'] = id;
    return data;
  }
}
