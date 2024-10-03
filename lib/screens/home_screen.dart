import 'dart:developer';

import 'package:app/constants/image.dart';
import 'package:app/constants/size_config.dart';
import 'package:app/constants/strings.dart';
import 'package:app/cubit/banner/banner-cubit.dart';
import 'package:app/cubit/banner/banner-state.dart';
import 'package:app/cubit/user/user-cubit.dart';
import 'package:app/cubit/user/user-state.dart';
import 'package:app/models/banner-list.dart';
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
import 'package:app/screens/view_resturant_page.dart';
import 'package:app/theme/app_theme.dart';
import 'package:app/theme/theme_colors.dart';
import 'package:app/utils/extensions.dart';
import 'package:app/utils/session_manager.dart';
import 'package:app/widgets/loading.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:gap/gap.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../constants/enums.dart';
import '../widgets/title_widget.dart';
import 'view_products_screen.dart';

class RestaurantDashboardPage extends StatefulWidget {
  const RestaurantDashboardPage({
    super.key,
  });

  @override
  State<RestaurantDashboardPage> createState() =>
      _RestaurantDashboardPageState();
}

class _RestaurantDashboardPageState extends State<RestaurantDashboardPage> {
  GetUserDataModel? getUserDataModel;
  List<ListData> bannerList = [];
  String name = '';
  bool loading = false;
  @override
  void initState() {
    context.read<BannerCubit>().list();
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
      appBar: AppBar(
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
                  'Welcome ',
                  style: context.headlineSmall.copyWith(
                      color: kPrimaryColor, fontWeight: FontWeight.w600),
                ),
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
      body: Column(
        children: [
          const Gap(10),
          BlocConsumer<BannerCubit, BannerState>(listener: (context, state) {
            log(state.toString());
            if (state is BannerLoaded) {
              if (state.bannerListModel.success!) {
                bannerList = state.bannerListModel.data!;
              }
            }
          }, builder: (context, state) {
            return bannerList.isEmpty
                ? const SizedBox()
                : CarouselSlider.builder(
                    options: CarouselOptions(
                      height: SizeConfig.screenHeight * .28,
                      autoPlay: true,
                      aspectRatio: 3.5 / 4,
                      viewportFraction: 0.9,
                    ),
                    itemBuilder: (context, index, realIndex) => Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      child: Row(
                        children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Image.network(
                                '${APIConst.bannerImage}${bannerList[index].images?.replaceAll('"', "").toString()}',
                                fit: BoxFit.cover,
                                height: SizeConfig.screenHeight * .28,
                                errorBuilder: (context, error, stackTrace) =>
                                    const SizedBox(
                                  height: 80,
                                  width: 80,
                                  child:
                                      Icon(Icons.image_not_supported_outlined),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    itemCount: bannerList.length,
                  );
          }),
          BlocConsumer<UserCubit, UserState>(listener: (context, state) {
            if (state is GetUser) {
              if (state.getUserDataModel.success == true) {
                getUserDataModel = state.getUserDataModel;
              }
            }
          }, builder: (context, state) {
            if (state is UserDetailsLoading) {
              return const Expanded(child: LoadingWidget());
            }
            return getUserDataModel != null
                ? getUserDataModel?.data?.status?.toLowerCase() !=
                        Status.active.getStringValue().toLowerCase()
                    ? Expanded(
                        child: Center(
                            child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CustomeText(
                              text:
                                  "Access Status : ${getUserDataModel?.data?.status?.toCapitalized() ?? ""}",
                              fontSize: 22,
                            ),
                            const Gap(15),
                            const CustomeText(
                              text: "Something Went Wrong!",
                              fontSize: 18,
                            ),
                            const Gap(5),
                            const CustomeText(text: "Please Contact Admin"),
                          ],
                        )),
                      )
                    : Expanded(
                        child: GridView.count(
                          padding: const EdgeInsets.all(16.0),
                          crossAxisCount: 2,
                          physics: const NeverScrollableScrollPhysics(),
                          shrinkWrap: true,
                          childAspectRatio: 1.1,
                          children: [
                            OptionCard(
                              icons: Icons.shopping_cart,
                              title: "All Products",
                              onTap: () => getUserDataModel!
                                      .data!.restaurant!.isEmpty
                                  ? Fluttertoast.showToast(
                                      msg: 'Please enter restaurant details')
                                  : Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            const ProductsListScreen(),
                                      ),
                                    ),
                            ),
                            OptionCard(
                              icons: Icons.create,
                              title: "Regular Order",
                              onTap: () => getUserDataModel!
                                      .data!.restaurant!.isEmpty
                                  ? Fluttertoast.showToast(
                                      msg: 'Please enter restaurant details')
                                  : Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            const AddUpdateOrderScreen(),
                                      ),
                                    ),
                            ),
                            OptionCard(
                                icons: Icons.person,
                                title: "My Profile",
                                onTap: () async {
                                  // if(getUserDataModel.data.restaurant)

                                  if (getUserDataModel!
                                      .data!.restaurant!.isEmpty) {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            RestaurantViewPage(
                                          user: getUserDataModel,
                                        ),
                                      ),
                                    );
                                  } else {
                                    log(getUserDataModel!.data!
                                        .toJson()
                                        .toString());
                                    showLoadingWidget(context);
                                    RestaurantDetailsModel
                                        restaurantDetailsModel =
                                        await RestaurantAPI().details(
                                            getUserDataModel
                                                    ?.data?.restaurant?.first.id
                                                    .toString() ??
                                                '');
                                    hideLoadingWidget(context);
                                    if (restaurantDetailsModel.success ==
                                        true) {
                                      ResturantDetailsData? restaurantDetails =
                                          restaurantDetailsModel.data;
                                      if (mounted) {}
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              RestaurantViewPage(
                                            user: getUserDataModel,
                                            restaurantData: restaurantDetails,
                                          ),
                                        ),
                                      );  
                                    } else {
                                      Fluttertoast.showToast(
                                          msg: 'Restaurant details not fetch');
                                    }
                                    // ResturantDetailsData resturantDetailsData = ResturantDetailsData(
                                    //     abnAcn: getUserDataModel
                                    //         ?.data?.restaurant?.first.abnAcn,
                                    //     address: getUserDataModel
                                    //         ?.data?.restaurant?.first.address,
                                    //     bImage: getUserDataModel
                                    //         ?.data?.restaurant?.first.bImage,
                                    //     bYear: getUserDataModel
                                    //         ?.data?.restaurant?.first.bYear,
                                    //     businessName: getUserDataModel?.data
                                    //         ?.restaurant?.first.businessName,
                                    //     businessType: getUserDataModel?.data
                                    //         ?.restaurant?.first.businessType,
                                    //     contractUrl: getUserDataModel?.data
                                    //         ?.restaurant?.first.contractUrl,
                                    //     createdAt: getUserDataModel
                                    //         ?.data?.restaurant?.first.createdAt,
                                    //     deletedAt: getUserDataModel
                                    //         ?.data?.restaurant?.first.deletedAt,
                                    //     partners: getUserDataModel
                                    //         ?.data?.restaurant?.first.partners,
                                    //     estMonthlyReq: getUserDataModel?.data?.restaurant?.first.estMonthlyReq,
                                    //     id: getUserDataModel?.data?.restaurant?.first.id,
                                    //     status: getUserDataModel?.data?.restaurant?.first.status,
                                    //     tradingName: getUserDataModel?.data?.restaurant?.first.tradingName,
                                    //     updatedAt: getUserDataModel?.data?.restaurant?.first.updatedAt,
                                    //     userId: getUserDataModel?.data?.restaurant?.first.userId);
                                  }
                                }),
                            OptionCard(
                              icons: Icons.list,
                              title: "View Order Status",
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const OrderStatusScreen(),
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                : const SizedBox();
          }),
        ],
      ),
    );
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
