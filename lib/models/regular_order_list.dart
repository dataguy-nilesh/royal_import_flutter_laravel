class RegularOrderListModel {
  bool? success;
  List<RegularOrderData>? data;

  RegularOrderListModel({this.success, this.data});

  RegularOrderListModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    if (json['data'] != null) {
      data = <RegularOrderData>[];
      json['data'].forEach((v) {
        data!.add(RegularOrderData.fromJson(v));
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

class RegularOrderData {
  int? id;
  int? productId;
  int? userId;
  dynamic qty;
  String? createdAt;
  String? updatedAt;
  WithProducts? withProducts;

  RegularOrderData(
      {this.id,
      this.productId,
      this.userId,
      this.qty,
      this.createdAt,
      this.updatedAt,
      this.withProducts});

  RegularOrderData.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    productId = json['product_id'];
    userId = json['user_id'];
    qty = json['qty'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    withProducts = json['with_products'] != null
        ? WithProducts.fromJson(json['with_products'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['product_id'] = productId;
    data['user_id'] = userId;
    data['qty'] = qty;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    if (withProducts != null) {
      data['with_products'] = withProducts!.toJson();
    }
    return data;
  }
}

class WithProducts {
  int? id;
  int? categoryId;
  int? brandIDs;
  String? image;
  String? desc;
  String? createdAt;
  String? updatedAt;
  dynamic deletedAt;
  Category? category;
  WithCategory? withCategory;

  WithProducts(
      {this.id,
      this.categoryId,
      this.brandIDs,
      this.image,
      this.desc,
      this.createdAt,
      this.updatedAt,
      this.deletedAt,
      this.category,
      this.withCategory});

  WithProducts.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    categoryId = json['category_id'];
    brandIDs = json['brandIDs'];
    image = json['image'];
    desc = json['desc'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    deletedAt = json['deleted_at'];
    category =
        json['category'] != null ? Category.fromJson(json['category']) : null;
    withCategory = json['with_category'] != null
        ? WithCategory.fromJson(json['with_category'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['category_id'] = categoryId;
    data['brandIDs'] = brandIDs;
    data['image'] = image;
    data['desc'] = desc;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['deleted_at'] = deletedAt;
    if (category != null) {
      data['category'] = category!.toJson();
    }
    if (withCategory != null) {
      data['with_category'] = withCategory!.toJson();
    }
    return data;
  }
}

class Category {
  int? id;
  String? categoryType;
  String? categoryName;
  int? status;
  String? createdAt;
  String? updatedAt;
  dynamic deletedAt;

  Category(
      {this.id,
      this.categoryType,
      this.categoryName,
      this.status,
      this.createdAt,
      this.updatedAt,
      this.deletedAt});

  Category.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    categoryType = json['category_type'];
    categoryName = json['category_name'];
    status = json['status'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    deletedAt = json['deleted_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['category_type'] = categoryType;
    data['category_name'] = categoryName;
    data['status'] = status;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['deleted_at'] = deletedAt;
    return data;
  }
}

class WithCategory {
  int? id;
  int? categoryId;
  String? brand;
  String? createdAt;
  String? updatedAt;

  WithCategory(
      {this.id, this.categoryId, this.brand, this.createdAt, this.updatedAt});

  WithCategory.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    categoryId = json['category_id'];
    brand = json['brand'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['category_id'] = categoryId;
    data['brand'] = brand;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    return data;
  }
}
