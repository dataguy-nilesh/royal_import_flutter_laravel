import 'package:app/models/user.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:app/models/product.dart';
import 'package:app/models/resturant.dart';

class Order {
  String? orderDate;
  int? receiptNo;
  String? recieptUrl;
  String? status;
  RestaurantData? restaurant;
  List<CartItem>? cart;
  DateTime? acceptedTime;
  User? acceptedBy;

  Order({
    this.orderDate,
    this.receiptNo,
    this.status,
    this.cart,
    this.restaurant,
  });

  Order.fromJson(Map<String, dynamic> json) {
    orderDate = json['orderDate'];
    receiptNo = json['receiptNo'];
    acceptedTime = json['acceptedTime'] != null
        ? DateTime.fromMillisecondsSinceEpoch(json['acceptedTime'])
        : null;
    recieptUrl = json['reciept_url'];

    status = json['status'];
    acceptedBy = json['accepted'] != null
        ? User.fromJson(json['accepted'] as Map<String, dynamic>)
        : null;
    restaurant = json['restaurant'] != null
        ? RestaurantData.fromJson(json['restaurant'] as Map<String, dynamic>)
        : null;
    if (json['cart'] != null) {
      cart = <CartItem>[];
      json['cart'].forEach((v) {
        cart?.add(CartItem.fromMap(v));
      });
    }
  }

  Order.fromDoc(DocumentSnapshot snapshot) {
    Order.fromJson(snapshot.data() as Map<String, dynamic>? ?? {});
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['orderDate'] = orderDate;
    data['receiptNo'] = receiptNo;
    data['reciept_url'] = recieptUrl;
    data['status'] = status;
    data['restaurant'] = restaurant?.toJson();
    if (cart != null) {
      data['cart'] = cart!.map((v) => v.toMap()).toList();
    }
    return data;
  }

  Order copyWith({
    String? orderDate,
    int? receiptNo,
    String? status,
    RestaurantData? restaurant,
    List<CartItem>? cart,
  }) {
    return Order(
      orderDate: orderDate ?? this.orderDate,
      receiptNo: receiptNo ?? this.receiptNo,
      status: status ?? this.status,
      restaurant: restaurant ?? this.restaurant,
      cart: cart ?? this.cart,
    );
  }
}
