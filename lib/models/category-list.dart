class CategoryListModel {
  bool? success;
  List<CategoryData>? data;

  CategoryListModel({this.success, this.data});

  CategoryListModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    if (json['data'] != null) {
      data = <CategoryData>[];
      json['data'].forEach((v) {
        data!.add(CategoryData.fromJson(v));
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

class CategoryData {
  int? id;
  String? mainCategoryId;
  String? categoryName;
  int? status;
  String? createdAt;
  String? updatedAt;
  dynamic deletedAt;
  List<WithBrands>? withBrands;
  MainCategory? mainCategory;

  CategoryData(
      {this.id,
      this.mainCategoryId,
      this.categoryName,
      this.status,
      this.createdAt,
      this.updatedAt,
      this.deletedAt,
      this.withBrands,
      this.mainCategory});

  CategoryData.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    mainCategoryId = json['main_category_id'];
    categoryName = json['category_name'];
    status = json['status'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    deletedAt = json['deleted_at'];
    if (json['with_brands'] != null) {
      withBrands = <WithBrands>[];
      json['with_brands'].forEach((v) {
        withBrands!.add(WithBrands.fromJson(v));
      });
    }
    mainCategory = json['main_category'] != null
        ? MainCategory.fromJson(json['main_category'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['main_category_id'] = mainCategoryId;
    data['category_name'] = categoryName;
    data['status'] = status;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['deleted_at'] = deletedAt;
    if (withBrands != null) {
      data['with_brands'] = withBrands!.map((v) => v.toJson()).toList();
    }
    if (mainCategory != null) {
      data['main_category'] = mainCategory!.toJson();
    }
    return data;
  }
}

class WithBrands {
  int? id;
  int? mainCategoryId;
  int? categoryId;
  String? brand;
  String? createdAt;
  String? updatedAt;
  List<WithProducts>? withProducts;

  WithBrands(
      {this.id,
      this.mainCategoryId,
      this.categoryId,
      this.brand,
      this.createdAt,
      this.updatedAt,
      this.withProducts});

  WithBrands.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    mainCategoryId = json['main_category_id'];
    categoryId = json['category_id'];
    brand = json['brand'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    if (json['with_products'] != null) {
      withProducts = <WithProducts>[];
      json['with_products'].forEach((v) {
        withProducts!.add(WithProducts.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['main_category_id'] = mainCategoryId;
    data['category_id'] = categoryId;
    data['brand'] = brand;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    if (withProducts != null) {
      data['with_products'] =
          withProducts!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class WithProducts {
  int? id;
  int? mainCategoryId;
  int? categoryId;
  int? brandIDs;
  String? desc;
  String? createdAt;
  String? updatedAt;
  dynamic deletedAt;

  WithProducts(
      {this.id,
      this.mainCategoryId,
      this.categoryId,
      this.brandIDs,
      this.desc,
      this.createdAt,
      this.updatedAt,
      this.deletedAt});

  WithProducts.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    mainCategoryId = json['main_category_id'];
    categoryId = json['category_id'];
    brandIDs = json['brandIDs'];
    desc = json['desc'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    deletedAt = json['deleted_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['main_category_id'] = mainCategoryId;
    data['category_id'] = categoryId;
    data['brandIDs'] = brandIDs;
    data['desc'] = desc;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['deleted_at'] = deletedAt;
    return data;
  }
}

class MainCategory {
  int? id;
  String? mainCategoryName;
  int? status;
  String? createdAt;
  String? updatedAt;
  dynamic deletedAt;

  MainCategory(
      {this.id,
      this.mainCategoryName,
      this.status,
      this.createdAt,
      this.updatedAt,
      this.deletedAt});

  MainCategory.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    mainCategoryName = json['main_category_name'];
    status = json['status'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    deletedAt = json['deleted_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['main_category_name'] = mainCategoryName;
    data['status'] = status;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['deleted_at'] = deletedAt;
    return data;
  }
}
