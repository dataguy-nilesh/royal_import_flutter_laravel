import 'package:app/models/get_user_data.dart';
import 'package:app/models/login.dart';
import 'package:app/models/logout.dart';
import 'package:app/repository/auth.dart';
import 'package:app/repository/user.dart';
import 'package:app/screens/admin/app_info_screen.dart';
import 'package:app/screens/admin/confirm_orders.dart';
import 'package:app/screens/admin/manage_managers.dart';
import 'package:app/screens/admin/view_sliders_screen.dart';
import 'package:app/theme/app_theme.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../constants/enums.dart';
import '../../constants/image.dart';
import '../../theme/theme_colors.dart';
import '../../utils/session_manager.dart';
import '../../widgets/title_widget.dart';
import '../home_screen.dart';
import '../login_screen.dart';
import '../super_admin/home_screen.dart';
import 'contract_screen.dart';
import 'manage_order_Screen.dart';
import 'manage_resturants_screen.dart';
import 'manage_sub_category.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  GetUserDataModel? getUserDataModel;

  @override
  void initState() {
    getUserData();
    super.initState();
  }

  getUserData() async {
    LoginModel? loginModel = await SessionManager().getUser();
    getUserDataModel = await UserAPI().getUser(loginModel.data?.id.toString());
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        toolbarHeight: 80,
        backgroundColor: white,
        elevation: 2,
        leadingWidth: 70,
        leading: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Gap(10),
            Image.asset(
              imageAppIcon,
              width: 60,
            ),
          ],
        ),
        centerTitle: true,
        title: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              Text(
                'Welcome ',
                style: context.headlineSmall.copyWith(
                    color: kPrimaryColor, fontWeight: FontWeight.w600),
              ),
              Text(
                getUserDataModel?.data?.fullname ?? "",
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
                          "Status : ${getUserDataModel?.data?.status?.toUpperCase() ?? ""}",
                      fontSize: 22,
                    ),
                    const Gap(15),
                    const CustomeText(text: "Please Contact Admin"),
                  ],
                ))
              : SingleChildScrollView(
                  child: GridView.count(
                    padding: const EdgeInsets.all(16.0),
                    crossAxisCount: 2,
                    physics: const NeverScrollableScrollPhysics(),
                    shrinkWrap: true,
                    childAspectRatio: 1,
                    children: [
                      OptionCard(
                        icons: Icons.shopping_cart,
                        title: "Manage Products",
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const ManageSubCategory(),
                          ),
                        ),
                      ),
                      OptionCard(
                        icons: Icons.shopping_bag,
                        title: "Manage Order",
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const ManagerOrderScreen(),
                          ),
                        ),
                      ),
                      OptionCard(
                        icons: Icons.check_box,
                        title: "Confirmed Order",
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const ConfirmOrderScreen(),
                          ),
                        ),
                      ),
                      OptionCard(
                        icons: Icons.group,
                        title: "Manage Importers",
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                const ManageResturantsScreen(),
                          ),
                        ),
                      ),
                      OptionCard(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const ViewSliderPage(),
                          ),
                        ),
                        icons: Icons.image,
                        title: "Manage Banners",
                      ),
                      OptionCard(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const ManageManagerScreen(),
                          ),
                        ),
                        icons: Icons.person_2,
                        title: "Manage Managers",
                      ),
                      OptionCard(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const ContractScreen(),
                          ),
                        ),
                        icons: Icons.receipt_long,
                        title: "Manage \nContract Terms",
                      ),
                      OptionCard(
                        onTap: () async {
                          final myAppData = MyAppData.fromSnapshot(
                              (await FirebaseFirestore.instance
                                  .collection('app_config')
                                  .doc("app_info")
                                  .get()));

                          if (mounted) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    AppInfoScreen(myAppData: myAppData),
                              ),
                            );
                          }
                        },
                        icons: Icons.info_outline,
                        title: "App Info",
                      ),
                    ],
                  ),
                )
          : const SizedBox(),
    );
  }
}
