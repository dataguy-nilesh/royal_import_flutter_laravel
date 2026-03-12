import 'dart:io';

import 'package:app/cubit/order/order-state.dart';
import 'package:app/models/change-order-status.dart';
import 'package:app/models/delete-category%20copy.dart';
import 'package:app/models/emp_order_list.dart';
import 'package:app/models/order-add.dart';
import 'package:app/models/order-list.dart';
import 'package:app/models/regular_order_list.dart';
import 'package:app/models/update-order.dart';
import 'package:app/repository/order.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class OrderCubit extends Cubit<OrderState> {
  OrderAPI orderAPI;
  OrderCubit(this.orderAPI) : super(OrderInitial());

  regularOrder() async {
    try {
      emit(RegularOrderLoading());
      RegularOrderListModel regularOrderListModel =
          await orderAPI.regularOrderList();
      emit(RegularOrderLoaded(regularOrderListModel: regularOrderListModel));
    } catch (e) {
      emit(RegularOrderError());
    }
  }

  updateRegularOrderList() async {
    try {
      emit(OrderInitial());
      RegularOrderListModel regularOrderListModel =
          await orderAPI.regularOrderList();
      emit(RegularOrderLoaded(regularOrderListModel: regularOrderListModel));
    } catch (e) {
      emit(RegularOrderError());
    }
  }

  addOrder(List<Map<String, dynamic>> list) async {
    try {
      emit(AddOrderLoading());
      AddOrderModel addOrderModel = await orderAPI.addOrder(list);
      emit(AddOrderLoaded(addOrderModel: addOrderModel));
    } catch (e) {
      emit(AddOrderError());
    }
  }

  orderList() async {
     try {
    emit(OrderListLoading());
    OrderListModel orderListModel = await orderAPI.list();
    emit(OrderListLoaded(orderListModel: orderListModel));
    } catch (e) {
      emit(OrderListError());
    }
  }

  changeStatus(Map<String, dynamic> req) async {
    try {
      emit(ChangeOrderStatusLoading());
      ChangeOrderStatusModel orderStatusModel = await orderAPI.change(req);
      emit(ChangeOrderStatusLoaded(orderStatusModel: orderStatusModel));
    } catch (e) {
      emit(ChangeOrderStatusError());
    }
  }

  updateOrderList() async {
    try {
      emit(OrderInitial());
      OrderListModel orderListModel = await orderAPI.list();
      emit(OrderListLoaded(orderListModel: orderListModel));
    } catch (e) {
      emit(OrderListError());
    }
  }

  empOrderList() async {
    try {
      emit(EmployeeOrderListLoading());
      EmployeeOrderListModel orderListModel = await orderAPI.empOrderList();
      emit(EmployeeOrderListLoaded(orderListModel: orderListModel));
    } catch (e) {
      emit(EmployeeOrderListError());
    }
  }

  updateEmpOrderList() async {
    try {
      emit(OrderInitial());
      EmployeeOrderListModel orderListModel = await orderAPI.empOrderList();
      emit(EmployeeOrderListLoaded(orderListModel: orderListModel));
    } catch (e) {
      emit(EmployeeOrderListError());
    }
  }

  addReceipt(String recepitNo, File? receipt) async {
    try {
      emit(AddReceiptLoading());
      AddReceiptUrlModel addReceiptUrlModel =
          await orderAPI.addReceiptUrl(recepitNo, receipt);
      emit(AddReceiptLoaded(addReceiptUrlModel: addReceiptUrlModel));
    } catch (e) {
      emit(AddReceiptError());
    }
  }

  cancelOrder(Map<String, dynamic> req) async {
    try {
      emit(CancelOrderStatusLoading());
      ChangeOrderStatusModel orderStatusModel = await orderAPI.change(req);
      emit(CancelOrderStatusLoaded(orderStatusModel: orderStatusModel));
    } catch (e) {
      emit(CanceleOrderStatusError());
    }
  }

  updateOrder(String receiptNo, List<Map<String, dynamic>> list) async {
    try {
      emit(UpdateOrderLoading());
      UpdateOrderModel updateOrderModel =
          await orderAPI.updateOrder(receiptNo, list);
      emit(UpdateOrderLoaded(updateOrderModel: updateOrderModel));
    } catch (e) {
      emit(UpdateOrderError());
    }
  }
}
