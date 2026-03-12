class RestaurantUpdateModel {
  bool? success;
  String? message;
  Data? data;

  RestaurantUpdateModel({this.success, this.message, this.data});

  RestaurantUpdateModel.fromJson(Map<String, dynamic> json) {
    success = json['status'];
    message = json['message'];
    data = json['data'] != null ? Data.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = success;
    data['message'] = message;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class Data {
  int? id;
  String? businessType;
  dynamic userId;
  int? estMonthlyReq;
  String? tradingName;
  String? businessName;
  String? bImage;
  int? abnAcn;
  String? address;
  String? bYear;
  int? status;
  String? createdAt;
  String? updatedAt;
  dynamic deletedAt;

  Data(
      {this.id,
      this.businessType,
      this.userId,
      this.estMonthlyReq,
      this.tradingName,
      this.businessName,
      this.bImage,
      this.abnAcn,
      this.address,
      this.bYear,
      this.status,
      this.createdAt,
      this.updatedAt,
      this.deletedAt});

  Data.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    businessType = json['business_type'];
    userId = json['user_id'];
    estMonthlyReq = json['est_monthly_req'];
    tradingName = json['trading_name'];
    businessName = json['business_name'];
    bImage = json['b_image'];
    abnAcn = json['abn_acn'];
    address = json['address'];
    bYear = json['b_year'];
    status = json['status'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    deletedAt = json['deleted_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['business_type'] = businessType;
    data['user_id'] = userId;
    data['est_monthly_req'] = estMonthlyReq;
    data['trading_name'] = tradingName;
    data['business_name'] = businessName;
    data['b_image'] = bImage;
    data['abn_acn'] = abnAcn;
    data['address'] = address;
    data['b_year'] = bYear;
    data['status'] = status;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['deleted_at'] = deletedAt;
    return data;
  }
}
