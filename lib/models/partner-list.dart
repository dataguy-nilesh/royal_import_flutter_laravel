class PartnerListModel {
  bool? success;
  List<PartnerData>? data;

  PartnerListModel({this.success, this.data});

  PartnerListModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    if (json['data'] != null) {
      data = <PartnerData>[];
      json['data'].forEach((v) {
        data!.add(PartnerData.fromJson(v));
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

class PartnerData {
  int? id;
  int? restaurantId;
  String? partnerName;
  String? contactNo;
  String? idProof;
  dynamic idProofUrl;
  String? signature;
  dynamic signatureUrl;
  String? licenseNo;
  String? address;
  String? suburb;
  String? postcode;
  String? state;
  String? createdAt;
  String? updatedAt;
  dynamic deletedAt;

  PartnerData(
      {this.id,
      this.restaurantId,
      this.partnerName,
      this.contactNo,
      this.idProof,
      this.idProofUrl,
      this.signature,
      this.signatureUrl,
      this.licenseNo,
      this.address,
      this.suburb,
      this.postcode,
      this.state,
      this.createdAt,
      this.updatedAt,
      this.deletedAt});

  PartnerData.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    restaurantId = json['restaurant_id'];
    partnerName = json['partnerName'];
    contactNo = json['contactNo'];
    idProof = json['id_proof'];
    idProofUrl = json['id_proofUrl'];
    signature = json['signature'];
    signatureUrl = json['signatureUrl'];
    licenseNo = json['licenseNo'];
    address = json['address'];
    suburb = json['suburb'];
    postcode = json['postcode'];
    state = json['state'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    deletedAt = json['deleted_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['restaurant_id'] = restaurantId;
    data['partnerName'] = partnerName;
    data['contactNo'] = contactNo;
    data['id_proof'] = idProof;
    data['id_proofUrl'] = idProofUrl;
    data['signature'] = signature;
    data['signatureUrl'] = signatureUrl;
    data['licenseNo'] = licenseNo;
    data['address'] = address;
    data['suburb'] = suburb;
    data['postcode'] = postcode;
    data['state'] = state;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['deleted_at'] = deletedAt;
    return data;
  }
}
