class MainCategoryListModel {
  bool? success;
  List<MainCategoryData>? data;

  MainCategoryListModel({this.success, this.data});

  MainCategoryListModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    if (json['data'] != null) {
      data = <MainCategoryData>[];
      json['data'].forEach((v) {
        data!.add(MainCategoryData.fromJson(v));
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

class MainCategoryData {
  int? id;
  String? mainCategoryName;
  int? position;
  int? status;
  String? createdAt;
  String? updatedAt;
  dynamic deletedAt;

  MainCategoryData(
      {this.id,
      this.mainCategoryName,
      this.position,
      this.status,
      this.createdAt,
      this.updatedAt,
      this.deletedAt});

  MainCategoryData.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    mainCategoryName = json['main_category_name'];
    position = json['position'];
    status = json['status'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    deletedAt = json['deleted_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['main_category_name'] = mainCategoryName;
    data['position'] = position;
    data['status'] = status;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['deleted_at'] = deletedAt;
    return data;
  }
}
