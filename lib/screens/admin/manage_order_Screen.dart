import 'package:app/cubit/order/order-cubit.dart';
import 'package:app/cubit/order/order-state.dart';
import 'package:app/models/order-list.dart';
import 'package:app/screens/order_details_screen.dart';
import 'package:app/widgets/loading.dart';
import 'package:app/widgets/status_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';

import '../../theme/theme_colors.dart';

class ManagerOrderScreen extends StatefulWidget {
  const ManagerOrderScreen({super.key});

  @override
  State<ManagerOrderScreen> createState() => _ManagerOrderScreenState();
}

class _ManagerOrderScreenState extends State<ManagerOrderScreen>
    with TickerProviderStateMixin {
  late TabController tabController;
  List<OrderData> pendingList = [], confirmedList = [], canceledList = [];

  @override
  void initState() {
    tabController = TabController(length: 3, vsync: this);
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
          'Manage Orders',
          style: TextStyle(color: white),
        ),
      ),
      body: Column(
        children: [
          const Gap(15),
          TabBar(
            isScrollable: true,
            unselectedLabelColor: Colors.grey,
            labelColor: black,
            labelStyle:
                const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            unselectedLabelStyle: const TextStyle(
              fontSize: 15,
            ),
            tabs: const [
              Tab(text: 'Pending'),
              Tab(text: 'Confirmed'),
              Tab(text: 'Canceled'),
            ],
            controller: tabController,
            indicatorSize: TabBarIndicatorSize.tab,
            indicatorColor: kPrimaryColor,
          ),
          // const Gap(20),
          Expanded(
            child: BlocConsumer<OrderCubit, OrderState>(
                listener: (context, state) {
              if (state is OrderListLoaded) {
                if (state.orderListModel.success == true) {
                  pendingList = state.orderListModel.pendingOrders!;
                  confirmedList = state.orderListModel.confirmedOrders!;
                  canceledList = state.orderListModel.canceledOrders!;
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
              return TabBarView(
                controller: tabController,
                children: [
                  pendingList.isEmpty
                      ? const Center(
                          child: Text('No Pending order'),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(10),
                          itemCount: pendingList.length,
                          itemBuilder: (context, index) {
                            final order = pendingList[index];

                            return StatusCard(
                              restName: order.orders?.first.user?.withRestaurant
                                      ?.first.businessName ??
                                  '',
                              date: DateFormat('dd MMM,\nyyy').format(
                                  DateTime.parse(
                                      '${order.orders?.first.createdAt.toString()}')),
                              receiptNo: order.receiptNo.toString(),
                              status: order.orders?.first.status,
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
                        ),
                  confirmedList.isEmpty
                      ? const Center(
                          child: Text('No Pending order'),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(10),
                          itemCount: confirmedList.length,
                          itemBuilder: (context, index) {
                            final order = confirmedList[index];

                            return StatusCard(
                              restName: order.orders?.first.user?.withRestaurant
                                      ?.first.businessName ??
                                  '',
                              date: DateFormat('dd MMM,\nyyy').format(
                                  DateTime.parse(
                                      '${order.orders?.first.createdAt.toString()}')),
                              receiptNo: order.receiptNo.toString(),
                              status: order.orders?.first.status,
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
                        ),
                  canceledList.isEmpty
                      ? const Center(
                          child: Text('No Pending order'),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(10),
                          itemCount: canceledList.length,
                          itemBuilder: (context, index) {
                            final order = canceledList[index];

                            return StatusCard(
                              restName: order.orders?.first.user?.withRestaurant
                                      ?.first.businessName ??
                                  '',
                              date: DateFormat('dd MMM,\nyyy').format(
                                  DateTime.parse(
                                      '${order.orders?.first.createdAt.toString()}')),
                              receiptNo: order.receiptNo.toString(),
                              status: order.orders?.first.status,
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
                        ),
                  // pendingList.isEmpty
                  //     ? const Center(child: Text("No pending order"))
                  //     : ListView.builder(
                  //         padding: const EdgeInsets.all(10),
                  //         itemCount: pendingList.length,
                  //         itemBuilder: (context, index) {
                  //           final order = pendingList[index];
                  //           final date = DateTime.parse(order.orderDate ?? "");
                  //           return StatusCard(
                  //             restName: order.restaurant?.businessName ?? "",
                  //             date: DateFormat('dd MMM,\nyyy').format(date),
                  //             receiptNo: order.receiptNo.toString(),
                  //             status: order.status,
                  //             onTap: () {
                  //               Navigator.push(
                  //                 context,
                  //                 MaterialPageRoute(
                  //                   builder: (context) =>
                  //                       OrderDetailsScreen(order),
                  //                 ),
                  //               );
                  //             },
                  //           );
                  //         },
                  //       ),
                  // confirmList.isEmpty
                  //     ? const Center(
                  //         child: Text('No confirmed orders'),
                  //       )
                  //     : ListView.builder(
                  //         padding: const EdgeInsets.all(10),
                  //         itemCount: confirmList.length,
                  //         itemBuilder: (context, index) {
                  //           final order = confirmList[index];
                  //           final date = DateTime.parse(order.orderDate ?? "");
                  //           return StatusCard(
                  //             restName: order.restaurant?.businessName ?? "",
                  //             date: DateFormat('dd MMM,\nyyy').format(date),
                  //             receiptNo: order.receiptNo.toString(),
                  //             status: order.status,
                  //             onTap: () {
                  //               Navigator.push(
                  //                 context,
                  //                 MaterialPageRoute(
                  //                   builder: (context) =>
                  //                       OrderDetailsScreen(order),
                  //                 ),
                  //               );
                  //             },
                  //           );
                  //         },
                  //       ),
                  // canceledList.isEmpty
                  //     ? const Center(
                  //         child: Text('No canceled orders'),
                  //       )
                  //     : ListView.builder(
                  //         padding: const EdgeInsets.all(10),
                  //         itemCount: canceledList.length,
                  //         itemBuilder: (context, index) {
                  //           final order = canceledList[index];
                  //           final date = DateTime.parse(order.orderDate ?? "");
                  //           return StatusCard(
                  //             restName: order.restaurant?.businessName ?? "",
                  //             date: DateFormat('dd MMM,\nyyy').format(date),
                  //             receiptNo: order.receiptNo.toString(),
                  //             status: order.status,
                  //             onTap: () {
                  //               Navigator.push(
                  //                 context,
                  //                 MaterialPageRoute(
                  //                   builder: (context) =>
                  //                       OrderDetailsScreen(order),
                  //                 ),
                  //               );
                  //             },
                  //           );
                  //         },
                  //       ),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }
}
