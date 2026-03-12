import 'package:app/models/order-list.dart';

class EmployeeOrderListModel {
  bool? success;
  List<OrderData>? orders;

  EmployeeOrderListModel({this.success, this.orders});

  EmployeeOrderListModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    if (json['orders'] != null) {
      orders = <OrderData>[];
      json['orders'].forEach((v) {
        orders!.add(OrderData.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['success'] = success;
    if (orders != null) {
      data['orders'] = orders!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}
