class BannerListModel {
  bool? success;
  List<ListData>? data;

  BannerListModel({this.success, this.data});

  BannerListModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    if (json['data'] != null) {
      data = <ListData>[];
      json['data'].forEach((v) {
        data!.add(ListData.fromJson(v));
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

class ListData {
  int? id;
  String? images;
  dynamic imagesUrl;
  int? status;
  String? createdAt;
  String? updatedAt;
  dynamic deletedAt;

  ListData(
      {this.id,
      this.images,
      this.imagesUrl,
      this.status,
      this.createdAt,
      this.updatedAt,
      this.deletedAt});

  ListData.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    images = json['images'];
    imagesUrl = json['imagesUrl'];
    status = json['status'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    deletedAt = json['deleted_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['images'] = images;
    data['imagesUrl'] = imagesUrl;
    data['status'] = status;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['deleted_at'] = deletedAt;
    return data;
  }
}
