import 'dart:developer';

import 'package:app/cubit/user/user-cubit.dart';
import 'package:app/cubit/user/user-state.dart';
import 'package:app/models/banner-list.dart';
import 'package:app/models/get_user_data.dart';
import 'package:app/models/login.dart';
import 'package:app/models/logout.dart';
import 'package:app/repository/auth.dart';
import 'package:app/screens/drawer_menu.dart';
import 'package:app/screens/login_screen.dart';
import 'package:app/screens/view_products_screen.dart';
import 'package:app/theme/app_theme.dart';
import 'package:app/theme/theme_colors.dart';
import 'package:app/utils/session_manager.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ImporterDashboard extends StatefulWidget {
  const ImporterDashboard({
    super.key,
  });

  @override
  State<ImporterDashboard> createState() => _ImporterDashboardState();
}

class _ImporterDashboardState extends State<ImporterDashboard> {
  GetUserDataModel? getUserDataModel;
  List<ListData> bannerList = [];
  String name = '';
  bool loading = false;
  @override
  void initState() {
    getUserData();

    super.initState();
  }

  getUserData() async {
    log("Get User Data =====");

    LoginModel? loginModel = await SessionManager().getUser();
    context.read<UserCubit>().getUser(loginModel.data!.id.toString());
    // getUserDataModel = await UserAPI().getUser(loginModel.data?.id.toString());
    // loading = false;
    // setState(() {});
    // context.read<BannerCubit>().list();
  }

  Future<Widget> loadImage(String imageUrl) async {
    final imageRef = FirebaseStorage.instance.ref().child(imageUrl);
    final url = await imageRef.getDownloadURL();

    return Image.network(
      url,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => const SizedBox(
        height: 80,
        width: 80,
        child: Icon(Icons.image_not_supported_outlined),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: Colors.grey.shade50,
        drawer: const RestaurantDrawer(),
        appBar: AppBar(
          backgroundColor: white,
          elevation: 2,
          iconTheme: const IconThemeData(color: kPrimaryColor),
          titleSpacing: 0,
          // leadingWidth: 70,
          // leading: Row(
          //   mainAxisSize: MainAxisSize.min,
          //   children: [
          //     const Gap(10),
          //     Image.asset(
          //       imageAppIcon,
          //       width: 60,
          //     ),
          //   ],
          // ),
          centerTitle: true,
          title: BlocConsumer<UserCubit, UserState>(listener: (context, state) {
            if (state is GetUser) {
              name = state.getUserDataModel.data?.fullname ?? '';
            }
          }, builder: (context, state) {
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  Text(
                    name,
                    style: context.headlineSmall
                        .copyWith(fontWeight: FontWeight.w900),
                  ),
                ],
              ),
            );
          }),
          actions: [
            IconButton(
              onPressed: () async {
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
              icon: const Icon(
                Icons.logout,
                color: kPrimaryColor,
              ),
            ),
          ],
        ),
        body: const ProductsListScreen());
  }
}

class OptionCard extends StatelessWidget {
  final IconData icons;
  final String title;
  final Function()? onTap;
  const OptionCard({
    super.key,
    required this.icons,
    required this.title,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15.0),
      ),
      color: grey,
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: kPrimaryColor,
                // borderRadius: BorderRadius.circular(100),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: black.withOpacity(0.3),
                    offset: const Offset(1, 1),
                    blurRadius: 8,
                    spreadRadius: 0.1,
                  )
                ],
              ),
              child: Icon(
                icons,
                size: 25,
                color: white,
              ),
            ),
            const SizedBox(height: 10.0),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: black,
                fontSize: 16.0,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
