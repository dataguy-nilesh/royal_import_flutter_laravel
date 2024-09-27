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
  String? categoryType;
  String? categoryName;
  int? status;
  String? createdAt;
  String? updatedAt;
  dynamic deletedAt;
  List<WithBrands>? withBrands;

  CategoryData(
      {this.id,
      this.categoryType,
      this.categoryName,
      this.status,
      this.createdAt,
      this.updatedAt,
      this.deletedAt,
      this.withBrands});

  CategoryData.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    categoryType = json['category_type'];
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
    if (withBrands != null) {
      data['with_brands'] = withBrands!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class WithBrands {
  int? id;
  int? categoryId;
  String? brand;
  String? createdAt;
  String? updatedAt;
  List<WithProducts>? withProducts;

  WithBrands(
      {this.id,
      this.categoryId,
      this.brand,
      this.createdAt,
      this.updatedAt,
      this.withProducts});

  WithBrands copyWith({int? id, int? categoryId, String? brand}) {
    return WithBrands(
      id: id ?? this.id,
      categoryId: categoryId ?? categoryId,
      brand: brand ?? brand,
    );
  }

  WithBrands.fromJson(Map<String, dynamic> json) {
    id = json['id'];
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
    data['category_id'] = categoryId;
    data['brand'] = brand;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    if (withProducts != null) {
      data['with_products'] = withProducts!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class WithProducts {
  int? id;
  int? categoryId;
  int? brandIDs;
  int? inCart;
  int? qty;
  String? image;
  String? desc;
  String? createdAt;
  String? updatedAt;
  dynamic deletedAt;

  WithProducts(
      {this.id,
      this.categoryId,
      this.brandIDs,
      this.inCart,
      this.qty,
      this.image,
      this.desc,
      this.createdAt,
      this.updatedAt,
      this.deletedAt});

  WithProducts.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    categoryId = json['category_id'];
    brandIDs = json['brandIDs'];
    inCart = json['in_cart'];
    qty = json['qty'];
    image = json['image'];
    desc = json['desc'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    deletedAt = json['deleted_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['category_id'] = categoryId;
    data['brandIDs'] = brandIDs;
    data['in_cart'] = inCart;
    data['qty'] = qty;
    data['image'] = image;
    data['desc'] = desc;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['deleted_at'] = deletedAt;
    return data;
  }
}
