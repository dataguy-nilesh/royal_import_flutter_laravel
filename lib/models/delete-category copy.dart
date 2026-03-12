class AddReceiptUrlModel {
  bool? success;
  String? message;

  AddReceiptUrlModel({this.success, this.message});

  AddReceiptUrlModel.fromJson(Map<String, dynamic> json) {
    success = json['status'];
    message = json['message'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = success;
    data['message'] = message;
    return data;
  }
}
