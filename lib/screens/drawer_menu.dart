import 'package:app/cubit/user/user-cubit.dart';
import 'package:app/cubit/user/user-state.dart';
import 'package:app/models/get_user_data.dart';
import 'package:app/models/login.dart';
import 'package:app/models/logout.dart';
import 'package:app/models/restaurant-list.dart';
import 'package:app/models/resturant-details.dart';
import 'package:app/repository/auth.dart';
import 'package:app/repository/restaurant.dart';
import 'package:app/screens/add_update_order_screen.dart';
import 'package:app/screens/login_screen.dart';
import 'package:app/screens/order_status_screeen.dart';
import 'package:app/screens/view_products_screen.dart';
import 'package:app/screens/view_resturant_page.dart';
import 'package:app/theme/app_theme.dart';
import 'package:app/theme/theme_colors.dart';
import 'package:app/utils/extensions.dart';
import 'package:app/utils/session_manager.dart';
import 'package:app/widgets/loading.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:gap/gap.dart';

class RestaurantDrawer extends StatefulWidget {
  const RestaurantDrawer({super.key});

  @override
  State<RestaurantDrawer> createState() => _RestaurantDrawerState();
}

class _RestaurantDrawerState extends State<RestaurantDrawer> {
  String name = '';
  GetUserDataModel? getUserDataModel;
  int index = 0;
  @override
  void initState() {
    getUserData();
    super.initState();
  }

  getUserData() async {
    LoginModel? loginModel = await SessionManager().getUser();
    context.read<UserCubit>().getUser(loginModel.data!.id.toString());
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: MediaQuery.of(context).size.width * .8,
      child: Drawer(
        backgroundColor: kPrimaryColor,
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.only(
                topRight: Radius.circular(15),
                bottomRight: Radius.circular(15))),
        child: SafeArea(
          child: Column(
            children: [
              BlocConsumer<UserCubit, UserState>(listener: (context, state) {
                if (state is GetUser) {
                  name = state.getUserDataModel.data?.fullname ?? '';
                  if (state.getUserDataModel.success == true) {
                    getUserDataModel = state.getUserDataModel;
                  }
                }
              }, builder: (context, state) {
                return Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.person,
                        size: 40,
                      ),
                      const SizedBox(
                        width: 10,
                      ),
                      Expanded(
                          child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: context.headlineSmall
                                .copyWith(fontWeight: FontWeight.w900),
                          ),
                          const Gap(2),
                          Container(
                            decoration: BoxDecoration(
                                color: white,
                                borderRadius: BorderRadius.circular(5)),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 7, vertical: 3),
                            child: Text(
                                "${getUserDataModel == null ? '-' : getUserDataModel?.data?.type.toMax().toString()}"),
                          )
                        ],
                      ))
                    ],
                  ),
                );
              }),
              Divider(
                height: 0,
                color: black.withOpacity(.5),
              ),
              ListTile(
                leading: Icon(Icons.person, color: index == 2 ? white : null),
                title: Text(
                  "My Profile",
                  style: TextStyle(color: index == 2 ? white : null),
                ),
                onTap: () async {
                  setState(() {
                    index = 2;
                  });
                  if (getUserDataModel!.data!.restaurant!.isEmpty) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => RestaurantViewPage(
                          user: getUserDataModel,
                        ),
                      ),
                    );
                  } else {
                    showLoadingWidget(context);
                    RestaurantDetailsModel restaurantDetailsModel =
                        await RestaurantAPI().details(getUserDataModel
                                ?.data?.restaurant?.first.id
                                .toString() ??
                            '');
                    hideLoadingWidget(context);
                    if (restaurantDetailsModel.success == true) {
                      ResturantDetailsData? restaurantDetails =
                          restaurantDetailsModel.data;
                      if (mounted) {}
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => RestaurantViewPage(
                            user: getUserDataModel,
                            restaurantData: restaurantDetails,
                          ),
                        ),
                      );
                    } else {
                      Fluttertoast.showToast(
                          msg: 'Restaurant details not fetch');
                    }
                  }
                },
              ),
              Divider(
                height: 0,
                color: black.withOpacity(.5),
              ),
              ListTile(
                leading: Icon(
                  Icons.shopping_cart,
                  color: index == 0 ? white : null,
                ),
                title: Text("All Products",
                    style: TextStyle(color: index == 0 ? white : null)),
                onTap: () {
                  setState(() {
                    index = 0;
                  });
                  Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const ProductsListScreen()),
                      (route) => false);
                },
              ),
              Divider(
                height: 0,
                color: black.withOpacity(.5),
              ),
              ListTile(
                  leading: Icon(
                    Icons.create,
                    color: index == 1 ? white : null,
                  ),
                  title: Text(
                    "Regular Order",
                    style: TextStyle(color: index == 1 ? white : null),
                  ),
                  onTap: () {
                    setState(() {
                      index = 1;
                    });
                    getUserDataModel!.data!.restaurant!.isEmpty
                        ? Fluttertoast.showToast(
                            msg: 'Please enter restaurant details')
                        : Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  const AddUpdateOrderScreen(),
                            ),
                          );
                  }),
              Divider(
                height: 0,
                color: black.withOpacity(.5),
              ),
              ListTile(
                  leading: Icon(
                    Icons.list,
                    color: index == 3 ? white : null,
                  ),
                  title: Text(
                    "Order Status (View/Edit)",
                    style: TextStyle(color: index == 3 ? white : null),
                  ),
                  onTap: () {
                    setState(() {
                      index = 3;
                    });
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const OrderStatusScreen(),
                      ),
                    );
                  }),
              const Spacer(),
              Divider(
                height: 0,
                color: black.withOpacity(.5),
              ),
              ListTile(
                leading: const Icon(Icons.logout),
                title: const Text("Logout"),
                onTap: () async {
                  LogoutModel logoutModel = await AuthAPI().logout();
                  try {
                    if (logoutModel.success!) {
                      SessionManager.instance.signOut().then(
                          (value) => Navigator.of(context).pushAndRemoveUntil(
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
              )
            ],
          ),
        ),
      ),
    );
  }
}
