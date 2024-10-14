import 'package:app/cubit/order/order-cubit.dart';
import 'package:app/cubit/order/order-state.dart';
import 'package:app/models/order-list.dart';
import 'package:app/screens/order_details_screen.dart';
import 'package:app/widgets/loading.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../widgets/status_card.dart';

class OrderStatusScreen extends StatefulWidget {
  const OrderStatusScreen({super.key});

  @override
  State<OrderStatusScreen> createState() => _OrderStatusScreenState();
}

class _OrderStatusScreenState extends State<OrderStatusScreen> {
  List<OrderData> list = [];

  @override
  void initState() {
    // fetchCurrentUser();
    context.read<OrderCubit>().empOrderList();
    super.initState();
  }

  Future<void> _refreshData() async {
    // Refresh the data
    await context.read<OrderCubit>().empOrderList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 1,
        title: const Text("My Orders"),
      ),
      body: BlocConsumer<OrderCubit, OrderState>(listener: (context, state) {
        if (state is EmployeeOrderListLoaded) {
          if (state.orderListModel.success == true) {
            list = state.orderListModel.orders!;
          }
        } else if (state is EmployeeOrderListError) {
          ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Orders not found..')));
        }
      }, builder: (context, state) {
        if (state is EmployeeOrderListLoading) {
          return SizedBox(
            width: MediaQuery.of(context).size.width,
            height: MediaQuery.of(context).size.height,
            child: const Center(
              child: LoadingWidget(),
            ),
          );
        }
        return Padding(
          padding: const EdgeInsets.all(8.0),
          child: RefreshIndicator(
            onRefresh: _refreshData,
            child: list.isEmpty
                ? const Center(
                    child: Text("No Order Found"),
                  )
                : ListView.builder(
                    itemCount: list.length,
                    itemBuilder: (context, index) {
                      final order = list[index];
                      final date = DateTime.parse(
                          order.orders?.first.createdAt?.toString() ?? "");
                      return StatusCard(
                        date: DateFormat('dd MMM,\nyyy').format(date),
                        receiptNo: order.receiptNo.toString(),
                        status: order.orders?.first.status.toString(),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  OrderDetailsScreen(order: order),
                            ),
                          ).then((value) =>
                              context.read<OrderCubit>().updateEmpOrderList());
                        },
                      );
                    },
                  ),
          ),
        );
      }),
    );
  }
}
