class OrderListModel {
  bool? success;
  List<OrderData>? data;
  List<OrderData>? confirmedOrders;
  List<OrderData>? pendingOrders;
  List<OrderData>? canceledOrders;

  OrderListModel(
      {this.success,
      this.data,
      this.confirmedOrders,
      this.pendingOrders,
      this.canceledOrders});

  OrderListModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    if (json['data'] != null) {
      data = <OrderData>[];
      json['data'].forEach((v) {
        data!.add(OrderData.fromJson(v));
      });
    }
    if (json['Confirmed_orders'] != null) {
      confirmedOrders = <OrderData>[];
      json['Confirmed_orders'].forEach((v) {
        confirmedOrders!.add(OrderData.fromJson(v));
      });
    }
    if (json['Pending_orders'] != null) {
      pendingOrders = <OrderData>[];
      json['Pending_orders'].forEach((v) {
        pendingOrders!.add(OrderData.fromJson(v));
      });
    }
    if (json['Canceled_orders'] != null) {
      canceledOrders = <OrderData>[];
      json['Canceled_orders'].forEach((v) {
        canceledOrders!.add(OrderData.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['success'] = success;
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    if (confirmedOrders != null) {
      data['Confirmed_orders'] =
          confirmedOrders!.map((v) => v.toJson()).toList();
    }
    if (pendingOrders != null) {
      data['Pending_orders'] = pendingOrders!.map((v) => v.toJson()).toList();
    }
    if (canceledOrders != null) {
      data['Canceled_orders'] = canceledOrders!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class OrderData {
  int? receiptNo;
  List<Orders>? orders;

  OrderData({this.receiptNo, this.orders});

  OrderData.fromJson(Map<String, dynamic> json) {
    receiptNo = json['receipt_no'];
    if (json['orders'] != null) {
      orders = <Orders>[];
      json['orders'].forEach((v) {
        orders!.add(Orders.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['receipt_no'] = receiptNo;
    if (orders != null) {
      data['orders'] = orders!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Orders {
  int? id;
  String? receiptNo;
  dynamic receiptUrl;
  String? userId;
  String? productId;
  String? qty;
  String? status;
  String? createdAt;
  String? updatedAt;
  dynamic acceptedAt;
  WithProducts? withProducts;
  User? user;
  AcceptedByUser? acceptedByUser;

  Orders(
      {this.id,
      this.receiptNo,
      this.receiptUrl,
      this.userId,
      this.productId,
      this.qty,
      this.status,
      this.createdAt,
      this.updatedAt,
      this.acceptedAt,
      this.withProducts,
      this.user,
      this.acceptedByUser});

  Orders.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    receiptNo = json['receipt_no'];
    receiptUrl = json['receipt_url'];
    userId = json['user_id'];
    productId = json['product_id'];
    qty = json['qty'];
    status = json['status'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    acceptedAt = json['accepted_at'];
    withProducts = json['with_products'] != null
        ? WithProducts.fromJson(json['with_products'])
        : null;
    user = json['user'] != null ? User.fromJson(json['user']) : null;
    acceptedByUser = json['accepted_by_user'] != null
        ? AcceptedByUser.fromJson(json['accepted_by_user'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['receipt_no'] = receiptNo;
    data['receipt_url'] = receiptUrl;
    data['user_id'] = userId;
    data['product_id'] = productId;
    data['qty'] = qty;
    data['status'] = status;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['accepted_at'] = acceptedAt;
    if (withProducts != null) {
      data['with_products'] = withProducts!.toJson();
    }
    if (user != null) {
      data['user'] = user!.toJson();
    }
    if (acceptedByUser != null) {
      data['accepted_by_user'] = acceptedByUser!.toJson();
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
  MainCategory? mainCategory;
  Category? category;
  WithCategory? withCategory;

  WithProducts(
      {this.id,
      this.mainCategoryId,
      this.categoryId,
      this.brandIDs,
      this.desc,
      this.createdAt,
      this.updatedAt,
      this.deletedAt,
      this.mainCategory,
      this.category,
      this.withCategory});

  WithProducts.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    mainCategoryId = json['main_category_id'];
    categoryId = json['category_id'];
    brandIDs = json['brandIDs'];
    desc = json['desc'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    deletedAt = json['deleted_at'];
    mainCategory = json['main_category'] != null
        ? MainCategory.fromJson(json['main_category'])
        : null;
    category =
        json['category'] != null ? Category.fromJson(json['category']) : null;
    withCategory = json['with_category'] != null
        ? WithCategory.fromJson(json['with_category'])
        : null;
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
    if (mainCategory != null) {
      data['main_category'] = mainCategory!.toJson();
    }
    if (category != null) {
      data['category'] = category!.toJson();
    }
    if (withCategory != null) {
      data['with_category'] = withCategory!.toJson();
    }
    return data;
  }
}

class MainCategory {
  int? id;
  String? mainCategoryName;

  MainCategory({this.id, this.mainCategoryName});

  MainCategory.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    mainCategoryName = json['main_category_name'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['main_category_name'] = mainCategoryName;
    return data;
  }
}

class Category {
  int? id;
  String? categoryName;

  Category({this.id, this.categoryName});

  Category.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    categoryName = json['category_name'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['category_name'] = categoryName;
    return data;
  }
}

class WithCategory {
  int? id;
  String? brand;

  WithCategory({this.id, this.brand});

  WithCategory.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    brand = json['brand'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['brand'] = brand;
    return data;
  }
}

class User {
  int? id;
  String? fullname;
  String? type;
  String? email;
  String? contactNo;
  String? pwd;
  String? status;
  dynamic activeJob;
  dynamic sendconfirmation;
  dynamic emailVerifiedAt;
  String? deviceToken;
  String? createdAt;
  String? updatedAt;
  dynamic deletedAt;
  List<WithRestaurant>? withRestaurant;

  User(
      {this.id,
      this.fullname,
      this.type,
      this.email,
      this.contactNo,
      this.pwd,
      this.status,
      this.activeJob,
      this.sendconfirmation,
      this.emailVerifiedAt,
      this.deviceToken,
      this.createdAt,
      this.updatedAt,
      this.deletedAt,
      this.withRestaurant});

  User.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    fullname = json['fullname'];
    type = json['type'];
    email = json['email'];
    contactNo = json['contactNo'];
    pwd = json['pwd'];
    status = json['status'];
    activeJob = json['activeJob'];
    sendconfirmation = json['sendconfirmation'];
    emailVerifiedAt = json['email_verified_at'];
    deviceToken = json['device_token'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    deletedAt = json['deleted_at'];
    if (json['with_restaurant'] != null) {
      withRestaurant = <WithRestaurant>[];
      json['with_restaurant'].forEach((v) {
        withRestaurant!.add(WithRestaurant.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['fullname'] = fullname;
    data['type'] = type;
    data['email'] = email;
    data['contactNo'] = contactNo;
    data['pwd'] = pwd;
    data['status'] = status;
    data['activeJob'] = activeJob;
    data['sendconfirmation'] = sendconfirmation;
    data['email_verified_at'] = emailVerifiedAt;
    data['device_token'] = deviceToken;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['deleted_at'] = deletedAt;
    if (withRestaurant != null) {
      data['with_restaurant'] = withRestaurant!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class WithRestaurant {
  int? id;
  String? businessType;
  int? userId;
  int? estMonthlyReq;
  String? tradingName;
  String? businessName;
  String? bImage;
  int? abnAcn;
  String? address;
  String? bYear;
  String? contracturl;
  int? status;
  String? createdAt;
  String? updatedAt;
  dynamic deletedAt;

  WithRestaurant(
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
      this.contracturl,
      this.status,
      this.createdAt,
      this.updatedAt,
      this.deletedAt});

  WithRestaurant.fromJson(Map<String, dynamic> json) {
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
    contracturl = json['contracturl'];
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
    data['contracturl'] = contracturl;
    data['status'] = status;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['deleted_at'] = deletedAt;
    return data;
  }
}

class AcceptedByUser {
  int? id;
  String? fullname;
  String? type;
  String? email;
  String? contactNo;
  String? pwd;
  String? status;
  dynamic activeJob;
  dynamic sendconfirmation;
  dynamic emailVerifiedAt;
  String? deviceToken;
  String? createdAt;
  String? updatedAt;
  dynamic deletedAt;

  AcceptedByUser(
      {this.id,
      this.fullname,
      this.type,
      this.email,
      this.contactNo,
      this.pwd,
      this.status,
      this.activeJob,
      this.sendconfirmation,
      this.emailVerifiedAt,
      this.deviceToken,
      this.createdAt,
      this.updatedAt,
      this.deletedAt});

  AcceptedByUser.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    fullname = json['fullname'];
    type = json['type'];
    email = json['email'];
    contactNo = json['contactNo'];
    pwd = json['pwd'];
    status = json['status'];
    activeJob = json['activeJob'];
    sendconfirmation = json['sendconfirmation'];
    emailVerifiedAt = json['email_verified_at'];
    deviceToken = json['device_token'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    deletedAt = json['deleted_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['fullname'] = fullname;
    data['type'] = type;
    data['email'] = email;
    data['contactNo'] = contactNo;
    data['pwd'] = pwd;
    data['status'] = status;
    data['activeJob'] = activeJob;
    data['sendconfirmation'] = sendconfirmation;
    data['email_verified_at'] = emailVerifiedAt;
    data['device_token'] = deviceToken;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['deleted_at'] = deletedAt;
    return data;
  }
}
