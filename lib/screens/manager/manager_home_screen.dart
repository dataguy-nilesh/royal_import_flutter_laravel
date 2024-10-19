import 'package:app/constants/image.dart';
import 'package:app/cubit/order/order-cubit.dart';
import 'package:app/cubit/order/order-state.dart';
import 'package:app/models/logout.dart';
import 'package:app/models/order-list.dart';
import 'package:app/models/user-list.dart';
import 'package:app/repository/auth.dart';
import 'package:app/screens/admin/add_manager_screen.dart';
import 'package:app/screens/order_details_screen.dart';
import 'package:app/theme/app_theme.dart';
import 'package:app/widgets/loading.dart';
import 'package:app/widgets/title_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';

import '../../constants/enums.dart';
import '../../theme/theme_colors.dart';
import '../../utils/session_manager.dart';
import '../../widgets/status_card.dart';
import '../login_screen.dart';
import 'package:app/models/get_user_data.dart';
import 'package:app/models/login.dart';
import 'package:app/repository/user.dart';

class ManagerDashboard extends StatefulWidget {
  const ManagerDashboard({super.key});

  @override
  State<ManagerDashboard> createState() => _ManagerDashboardState();
}

class _ManagerDashboardState extends State<ManagerDashboard> {
  GetUserDataModel? getUserDataModel;
  List<OrderData> list = [];

  @override
  void initState() {
    getUserData();
    super.initState();
  }

  getUserData() async {
    LoginModel? loginModel = await SessionManager().getUser();
    getUserDataModel = await UserAPI().getUser(loginModel.data?.id.toString());
    context.read<OrderCubit>().empOrderList();
    setState(() {});
  }

  Future<void> _onRefresh() async {
    context.read<OrderCubit>().empOrderList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        toolbarHeight: 80,
        backgroundColor: white,
        leadingWidth: 70,
        leading: Padding(
          padding: const EdgeInsets.only(left: 15),
          child: Center(
            child: Container(
              // margin: const EdgeInsets.all(10.0),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: kPrimaryColor.withOpacity(0.3),
                    offset: const Offset(1, 10),
                    blurRadius: 8,
                    spreadRadius: 0.1,
                  )
                ],
                color: white,
              ),
              width: 100,
              height: 100,
              alignment: Alignment.center,
              child: InkWell(
                onTap: () {
                  Navigator.of(context)
                      .push(MaterialPageRoute(
                          builder: (_) => AddManagerScreen(
                                isDriver: true,
                                user: UserData(
                                    activeJob:
                                        getUserDataModel?.data?.activeJob,
                                    contactNo:
                                        getUserDataModel?.data?.contactNo,
                                    createdAt:
                                        getUserDataModel?.data?.createdAt,
                                    deletedAt:
                                        getUserDataModel?.data?.deletedAt,
                                    deviceToken:
                                        getUserDataModel?.data?.deviceToken,
                                    email: getUserDataModel?.data?.email,
                                    emailVerifiedAt:
                                        getUserDataModel?.data?.emailVerifiedAt,
                                    fullname: getUserDataModel?.data?.fullname,
                                    id: getUserDataModel?.data?.id,
                                    pwd: getUserDataModel?.data?.pwd,
                                    sendconfirmation: getUserDataModel
                                        ?.data?.sendconfirmation,
                                    status: getUserDataModel?.data?.status,
                                    type: getUserDataModel?.data?.type,
                                    updatedAt:
                                        getUserDataModel?.data?.updatedAt),
                              )))
                      .then((value) => getUserData());
                },
                child: Container(
                  width: 85,
                  height: 50,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    image: DecorationImage(
                      image: const NetworkImage(
                        profile,
                      ),
                      onError: (exception, stackTrace) =>
                          const Icon(Icons.broken_image),
                      fit: BoxFit.fill,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        elevation: 2,
        title: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              Text(
                getUserDataModel?.data?.fullname ?? '',
                style:
                    context.headlineSmall.copyWith(fontWeight: FontWeight.w900),
              ),
            ],
          ),
        ),
        actions: [
          IconButton(
            onPressed: () async {
              LogoutModel logoutModel = await AuthAPI().logout();
              try {
                if (logoutModel.success!) {
                  SessionManager.instance
                      .signOut()
                      .then((value) => Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute(
                            builder: (context) => const LoginScreen(),
                          ),
                          (route) => false));
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(logoutModel.message.toString())),
                  );
                }
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(e.toString())),
                );
              }
            },
            icon: const Icon(
              Icons.logout,
              color: kPrimaryColor,
            ),
          ),
        ],
      ),
      body: getUserDataModel != null
          ? getUserDataModel?.data?.status?.toLowerCase() !=
                  Status.active.getStringValue().toLowerCase()
              ? Center(
                  child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CustomeText(
                      text: "Something Went Wrong!",
                      fontSize: 20,
                    ),
                    const Gap(5),
                    CustomeText(
                      text:
                          "Status : ${SessionManager.user?.status.getStringValue() ?? ""}",
                      fontSize: 22,
                    ),
                    const Gap(15),
                    const CustomeText(text: "Please Contact Admin"),
                  ],
                ))
              : BlocConsumer<OrderCubit, OrderState>(
                  listener: (context, state) {
                  if (state is EmployeeOrderListLoaded) {
                    list.clear();
                    if (state.orderListModel.success == true) {
                      list = state.orderListModel.orders!;
                    }
                  } else if (state is EmployeeOrderListError) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                        content: Text('Order schedule not found...')));
                  }
                }, builder: (context, state) {
                  if (state is EmployeeOrderListLoading) {
                    return const LoadingWidget();
                  }
                  return Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Gap(20),
                        const CustomeText(
                          text: "Order Schedule",
                          color: kPrimaryColor,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                        const Gap(20),
                        Expanded(
                          child: RefreshIndicator(
                            onRefresh: _onRefresh,
                            child: list.isEmpty
                                ? const Center(child: Text("Empty"))
                                : ListView.builder(
                                    itemCount: list.length,
                                    itemBuilder: (context, index) {
                                      final order = list[index];
                                      final date = DateTime.parse(order
                                              .orders?.first.createdAt
                                              .toString() ??
                                          "");
                                      return StatusCard(
                                        date: DateFormat('dd MMM,\nyyy')
                                            .format(date),
                                        receiptNo: order.receiptNo.toString(),
                                        status: order.orders?.first.status,
                                        restName: order.orders!.first.user!
                                                .withRestaurant!.isNotEmpty
                                            ? order
                                                .orders
                                                ?.first
                                                .user
                                                ?.withRestaurant
                                                ?.first
                                                .businessName
                                            : 'NA',
                                        onTap: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) =>
                                                  OrderDetailsScreen(
                                                      order: order),
                                            ),
                                          ).then((value) => context
                                              .read<OrderCubit>()
                                              .updateEmpOrderList());
                                        },
                                      );
                                    },
                                  ),
                          ),
                        ),
                      ],
                    ),
                  );
                })
          : const SizedBox(),
    );
  }
}
