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
    _fetchOrders(); // Fetch orders on init
    super.initState();
  }

  Future<void> _fetchOrders() async {
    context.read<OrderCubit>().orderList();
  }

  Future<void> _onRefresh() async {
    // Re-fetch the orders when refreshing
    await _fetchOrders();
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
          Expanded(
            child: BlocConsumer<OrderCubit, OrderState>(
              listener: (context, state) {
                if (state is OrderListLoaded) {
                  if (state.orderListModel.success == true) {
                    setState(() {
                      pendingList = state.orderListModel.pendingOrders!;
                      confirmedList = state.orderListModel.confirmedOrders!;
                      canceledList = state.orderListModel.canceledOrders!;
                    });
                  } else {
                    Fluttertoast.showToast(msg: 'Data not found!');
                  }
                } else if (state is OrderListError) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text('Something went wrong. Please try again!'),
                  ));
                }
              },
              builder: (context, state) {
                if (state is OrderListLoading) {
                  return const LoadingWidget();
                }

                return TabBarView(
                  controller: tabController,
                  children: [
                    _buildOrderList(pendingList, 'No Pending orders'),
                    _buildOrderList(confirmedList, 'No Confirmed orders'),
                    _buildOrderList(canceledList, 'No Canceled orders'),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderList(List<OrderData> orders, String emptyMessage) {
    return RefreshIndicator(
      onRefresh: _onRefresh, // Trigger refresh on swipe down
      child: orders.isEmpty
          ? Center(child: Text(emptyMessage))
          : ListView.builder(
              padding: const EdgeInsets.all(10),
              itemCount: orders.length,
              itemBuilder: (context, index) {
                final order = orders[index];

                return StatusCard(
                  restName: order.orders!.first.user!.withRestaurant!.isNotEmpty
                      ? order.orders?.first.user?.withRestaurant?.first
                          .businessName
                      : 'Not Available',
                  date: DateFormat('dd MMM,\nyyy').format(DateTime.parse(
                      '${order.orders?.first.createdAt.toString()}')),
                  receiptNo: order.receiptNo.toString(),
                  status: order.orders?.first.status,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => OrderDetailsScreen(order: order),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}
