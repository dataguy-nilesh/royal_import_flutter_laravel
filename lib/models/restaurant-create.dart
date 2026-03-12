class AddRestaurantModel {
  bool? success;
  String? message;
  Data? data;

  AddRestaurantModel({this.success, this.message, this.data});

  AddRestaurantModel.fromJson(Map<String, dynamic> json) {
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
  String? tradingName;
  String? businessType;
  String? businessName;
  int? abnAcn;
  int? estMonthlyReq;
  String? bYear;
  String? address;
  String? updatedAt;
  String? createdAt;
  int? id;

  Data(
      {this.tradingName,
      this.businessType,
      this.businessName,
      this.abnAcn,
      this.estMonthlyReq,
      this.bYear,
      this.address,
      this.updatedAt,
      this.createdAt,
      this.id});

  Data.fromJson(Map<String, dynamic> json) {
    tradingName = json['trading_name'];
    businessType = json['business_type'];
    businessName = json['business_name'];
    abnAcn = json['abn_acn'];
    estMonthlyReq = json['est_monthly_req'];
    bYear = json['b_year'];
    address = json['address'];
    updatedAt = json['updated_at'];
    createdAt = json['created_at'];
    id = json['id'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['trading_name'] = tradingName;
    data['business_type'] = businessType;
    data['business_name'] = businessName;
    data['abn_acn'] = abnAcn;
    data['est_monthly_req'] = estMonthlyReq;
    data['b_year'] = bYear;
    data['address'] = address;
    data['updated_at'] = updatedAt;
    data['created_at'] = createdAt;
    data['id'] = id;
    return data;
  }
}
