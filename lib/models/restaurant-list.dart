class RestaurantListModel {
  bool? success;
  List<ResturantDetailsData>? data;

  RestaurantListModel({this.success, this.data});

  RestaurantListModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    if (json['data'] != null) {
      data = <ResturantDetailsData>[];
      json['data'].forEach((v) {
        data!.add(ResturantDetailsData.fromJson(v));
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

class ResturantDetailsData {
  int? id;
  String? businessType;
  int? userId;
  int? estMonthlyReq;
  String? tradingName;
  String? businessName;
  String? bImage;
  int? abnAcn;
  String? address;
  String? sub;
  String? state;
  String? postcode;
  String? bYear;
  String? contractUrl;
  int? status;
  String? createdAt;
  String? updatedAt;
  dynamic deletedAt;
  int? partners;

  ResturantDetailsData(
      {this.id,
      this.businessType,
      this.userId,
      this.estMonthlyReq,
      this.tradingName,
      this.businessName,
      this.bImage,
      this.abnAcn,
      this.address,
      this.sub,
      this.state,
      this.postcode,
      this.bYear,
      this.contractUrl,
      this.status,
      this.createdAt,
      this.updatedAt,
      this.deletedAt,
      this.partners});

  ResturantDetailsData.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    businessType = json['business_type'];
    userId = json['user_id'];
    estMonthlyReq = json['est_monthly_req'];
    tradingName = json['trading_name'];
    businessName = json['business_name'];
    bImage = json['b_image'];
    abnAcn = json['abn_acn'];
    address = json['address'];
    sub = json['sub'];
    state = json['state'];
    postcode = json['postcode'];
    bYear = json['b_year'];
    contractUrl = json['contracturl'];
    status = json['status'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    deletedAt = json['deleted_at'];
    partners = json['with_partners_count'];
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
    data['sub'] = sub;
    data['state'] = state;
    data['postcode'] = postcode;
    data['b_year'] = bYear;
    data['contracturl'] = contractUrl;
    data['status'] = status;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['deleted_at'] = deletedAt;
    data['with_partners_count'] = partners;
    return data;
  }
}
