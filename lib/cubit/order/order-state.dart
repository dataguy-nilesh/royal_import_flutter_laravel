import 'package:app/models/change-order-status.dart';
import 'package:app/models/delete-category%20copy.dart';
import 'package:app/models/emp_order_list.dart';
import 'package:app/models/order-add.dart';
import 'package:app/models/order-list.dart';
import 'package:app/models/regular_order_list.dart';
import 'package:app/models/update-order.dart';

abstract class OrderState {}

class OrderInitial extends OrderState {}

class RegularOrderLoading extends OrderState {}

class RegularOrderLoaded extends OrderState {
  final RegularOrderListModel regularOrderListModel;
  RegularOrderLoaded({required this.regularOrderListModel});
}

class RegularOrderError extends OrderState {}

class AddOrderLoading extends OrderState {}

class AddOrderLoaded extends OrderState {
  AddOrderModel addOrderModel;
  AddOrderLoaded({required this.addOrderModel});
}

class AddOrderError extends OrderState {}

class OrderListLoading extends OrderState {}

class OrderListLoaded extends OrderState {
  OrderListModel orderListModel;
  OrderListLoaded({required this.orderListModel});
}

class OrderListError extends OrderState {}

class ChangeOrderStatusLoading extends OrderState {}

class ChangeOrderStatusLoaded extends OrderState {
  ChangeOrderStatusModel orderStatusModel;
  ChangeOrderStatusLoaded({required this.orderStatusModel});
}

class ChangeOrderStatusError extends OrderState {}

class EmployeeOrderListLoading extends OrderState {}

class EmployeeOrderListLoaded extends OrderState {
  EmployeeOrderListModel orderListModel;
  EmployeeOrderListLoaded({required this.orderListModel});
}

class EmployeeOrderListError extends OrderState {}

class AddReceiptLoading extends OrderState {}

class AddReceiptLoaded extends OrderState {
  AddReceiptUrlModel addReceiptUrlModel;
  AddReceiptLoaded({required this.addReceiptUrlModel});
}

class AddReceiptError extends OrderState {}

class CancelOrderStatusLoading extends OrderState {}

class CancelOrderStatusLoaded extends OrderState {
  ChangeOrderStatusModel orderStatusModel;
  CancelOrderStatusLoaded({required this.orderStatusModel});
}

class CanceleOrderStatusError extends OrderState {}

class UpdateOrderLoading extends OrderState {}

class UpdateOrderLoaded extends OrderState {
  final UpdateOrderModel updateOrderModel;
  UpdateOrderLoaded({required this.updateOrderModel});
}

class UpdateOrderError extends OrderState {}
