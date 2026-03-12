class CategoryModel {
  bool? success;
  String? message;
  Data? data;

  CategoryModel({this.success, this.message, this.data});

  CategoryModel.fromJson(Map<String, dynamic> json) {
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
  String? mainCategoryId;
  String? categoryName;
  String? categoryType;
  String? updatedAt;
  String? createdAt;
  int? id;

  Data(
      {this.mainCategoryId,
      this.categoryName,
      this.categoryType,
      this.updatedAt,
      this.createdAt,
      this.id});

  Data.fromJson(Map<String, dynamic> json) {
    mainCategoryId = json['main_category_id'];
    categoryName = json['category_name'];
    categoryType = json['category_type'];
    updatedAt = json['updated_at'];
    createdAt = json['created_at'];
    id = json['id'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['main_category_id'] = mainCategoryId;
    data['category_name'] = categoryName;
    data['category_type'] = categoryType;
    data['updated_at'] = updatedAt;
    data['created_at'] = createdAt;
    data['id'] = id;
    return data;
  }
}
