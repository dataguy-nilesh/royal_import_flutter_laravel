import 'package:app/cubit/order/order-cubit.dart';
import 'package:app/cubit/order/order-state.dart';
import 'package:app/models/order-list.dart';
import 'package:app/screens/order_details_screen.dart';
import 'package:app/widgets/loading.dart';
import 'package:app/widgets/status_card.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Order;
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl/intl.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../theme/theme_colors.dart';

class ConfirmOrderScreen extends StatefulWidget {
  const ConfirmOrderScreen({super.key});

  @override
  State<ConfirmOrderScreen> createState() => _ConfirmOrderScreenState();
}

class _ConfirmOrderScreenState extends State<ConfirmOrderScreen> {
  List<OrderData> confirmedList = [];

  @override
  void initState() {
    context.read<OrderCubit>().orderList();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: kPrimaryColor,
        foregroundColor: white,
        title: const Text(
          'Confirmed Orders',
          style: TextStyle(color: white),
        ),
      ),
      body: BlocConsumer<OrderCubit, OrderState>(listener: (context, state) {
        if (state is OrderListLoaded) {
          if (state.orderListModel.success == true) {
            confirmedList = state.orderListModel.confirmedOrders!;
          } else {
            Fluttertoast.showToast(msg: 'Data not found!');
          }
        } else if (state is OrderListError) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
              content: Text('Something went wrong. Please try again!')));
        }
      }, builder: (context, state) {
        if (state is OrderListLoading) {
          return const LoadingWidget();
        }
        return StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('orders').snapshots(),
            builder: (context, snapshot) {
              return confirmedList.isEmpty
                  ? const Center(
                      child: Text("Empty Orders"),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(10),
                      itemCount: confirmedList.length,
                      itemBuilder: (context, index) {
                        final order = confirmedList[index];
                        final date = DateTime.parse(
                            order.orders?.first.createdAt.toString() ?? "");
                        return StatusCard(
                          restName: order.orders?.first.user?.withRestaurant
                                  ?.first.businessName ??
                              "",
                          date: DateFormat('dd\nMMM\nyyy').format(date),
                          acceptedTime: DateFormat('dd MMM, yyy').format(
                              DateTime.parse(order.orders!.first.updatedAt
                                      .toString()) ??
                                  DateTime.now()),
                          receiptNo: order.receiptNo.toString(),
                          status: order.orders?.first.status,
                          acceptedBy:
                              order.orders?.first.acceptedByUser?.fullname ??
                                  '',
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    OrderDetailsScreen(order: order),
                              ),
                            );
                          },
                        );
                      },
                    );
            });
      }),
    );
  }
}
