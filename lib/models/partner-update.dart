class PartnerUpdateModel {
  bool? success;
  String? message;
  Data? data;

  PartnerUpdateModel({this.success, this.message, this.data});

  PartnerUpdateModel.fromJson(Map<String, dynamic> json) {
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
  String? partnerName;
  String? contactNo;
  String? restaurantId;
  String? idProof;
  String? signature;
  String? updatedAt;
  String? createdAt;
  int? id;

  Data(
      {this.partnerName,
      this.contactNo,
      this.restaurantId,
      this.idProof,
      this.signature,
      this.updatedAt,
      this.createdAt,
      this.id});

  Data.fromJson(Map<String, dynamic> json) {
    partnerName = json['partnerName'];
    contactNo = json['contactNo'];
    restaurantId = json['restaurant_id'];
    idProof = json['id_proof'];
    signature = json['signature'];
    updatedAt = json['updated_at'];
    createdAt = json['created_at'];
    id = json['id'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['partnerName'] = partnerName;
    data['contactNo'] = contactNo;
    data['restaurant_id'] = restaurantId;
    data['id_proof'] = idProof;
    data['signature'] = signature;
    data['updated_at'] = updatedAt;
    data['created_at'] = createdAt;
    data['id'] = id;
    return data;
  }
}
