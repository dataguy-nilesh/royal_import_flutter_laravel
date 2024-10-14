import 'dart:developer';

import 'package:app/constants/enums.dart';
import 'package:app/constants/strings.dart';
import 'package:app/cubit/partner/partner-cubit.dart';
import 'package:app/cubit/partner/partner-state.dart';
import 'package:app/cubit/user/user-cubit.dart';
import 'package:app/cubit/user/user-state.dart';
import 'package:app/models/get_user_data.dart';
import 'package:app/models/partner-list.dart';
import 'package:app/models/user-list.dart';
import 'package:app/models/user-restaurant.dart';
import 'package:app/screens/add_partner_details_screen.dart';
import 'package:app/screens/add_resturant_details_screen.dart';
import 'package:app/screens/admin/add_manager_screen.dart';
import 'package:app/theme/theme_colors.dart';
import 'package:app/utils/extensions.dart';
import 'package:app/widgets/generic_action_card.dart';
import 'package:app/widgets/loading.dart';
import 'package:app/widgets/title_widget.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:gap/gap.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/resturant.dart';
import 'contract_sign_screen.dart';
import 'package:app/models/restaurant-list.dart';

class RestaurantViewPage extends StatefulWidget {
  final ResturantDetailsData? restaurantData;
  final GetUserDataModel? user;

  const RestaurantViewPage({super.key, this.user, this.restaurantData});

  @override
  State<RestaurantViewPage> createState() => _RestaurantViewPageState();
}

class _RestaurantViewPageState extends State<RestaurantViewPage>
    with TickerProviderStateMixin {
  late TabController tabController;
  UserRestaurantData? userRestaurantModel;
  RestaurantData? restaurantData;
  UserData? userDetails;
  String? contract;

  @override
  void initState() {
    tabController = TabController(length: 2, vsync: this);

    getRestaurantData();
    super.initState();
  }

  getRestaurantData() async {
    if (widget.restaurantData != null) {
      context
          .read<UserCubit>()
          .details(widget.restaurantData!.userId.toString());
    } else {
      context.read<UserCubit>().details(widget.user!.data!.id.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          backgroundColor: kPrimaryColor,
          foregroundColor: white,
          title: const Text(
            'Restaurant Details',
            style: TextStyle(color: white),
          ),
          actions: [
            widget.restaurantData == null
                ? const SizedBox()
                : IconButton(
                    // onPressed: userDetails != null
                    //     ? () {
                    //         Navigator.of(context).push(MaterialPageRoute(
                    //           builder: (context) => AddRestaurantDetailsScreen(
                    //               data: widget.restaurantData ??
                    //                   userDetails?.withRestaurant?.first),
                    //         ));
                    //       }
                    //     : () {
                    //         log(userDetails!.toJson().toString());
                    //       },
                    onPressed: () {
                      Navigator.of(context).push(MaterialPageRoute(
                        builder: (context) => AddRestaurantDetailsScreen(
                            data: widget.restaurantData ??
                                userDetails?.withRestaurant?.first),
                      ));
                    },
                    icon: const Icon(
                      Icons.edit_location_alt_outlined,
                    ),
                  )
          ],
        ),
        body: BlocConsumer<UserCubit, UserState>(listener: (context, state) {
          log(state.toString());
          if (state is UserDetailsLoaded) {
            if (state.userDetailsModel.success!) {
              userDetails = state.userDetailsModel.data!;
            } else {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text('something went wrong. Please try again!')));
            }
          } else if (state is UserDetailsError) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                content: Text('something went wrong. Please try again!')));
          }
        }, builder: (context, state) {
          if (state is UserDetailsLoading) {
            return const LoadingWidget();
          }
          return widget.restaurantData == null
              ? SizedBox(
                  width: MediaQuery.of(context).size.width,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      SizedBox(
                        width: MediaQuery.of(context).size.width * .6,
                        child: ElevatedButton(
                            onPressed: () =>
                                Navigator.of(context).push(MaterialPageRoute(
                                  builder: (context) =>
                                      const AddRestaurantDetailsScreen(),
                                )),
                            child: const Text('Add Restaurant Details')),
                      ),
                      const Gap(20)
                    ],
                  ),
                )
              : Column(
                  children: [
                    // const Gap(10),
                    // Padding(
                    //   padding: const EdgeInsets.symmetric(horizontal: 30),
                    //   child: ClipRRect(
                    //     borderRadius: BorderRadius.circular(10),
                    //     child: Image.network(
                    //       // profile,
                    //       widget.restaurantData != null
                    //           ? '${APIConst.restaurantImage}${widget.restaurantData?.bImage?.replaceAll('"', "").toString()}'
                    //           : '${APIConst.restaurantImage}${userDetails?.withRestaurant?.first.bImage?.replaceAll('"', "")}',
                    //       height: 150,
                    //       width: 300,
                    //       errorBuilder: (context, error, stackTrace) =>
                    //           const SizedBox(
                    //         height: 80,
                    //         width: 80,
                    //         child: Icon(Icons.image_not_supported_outlined),
                    //       ),
                    //       fit: BoxFit.cover,
                    //     ),
                    //   ),
                    // ),
                    // const Gap(10),
                    // Text(
                    //   restaurantData?.businessName ?? '',
                    //   style: context.titleLarge,
                    // ),
                    const Gap(15),
                    TabBar(
                      isScrollable: true,
                      unselectedLabelColor: Colors.grey,
                      labelColor: black,
                      labelStyle: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w600),
                      unselectedLabelStyle: const TextStyle(
                        fontSize: 15,
                      ),
                      tabs: const [
                        Tab(text: 'Basic Details'),
                        Tab(text: 'Partners List'),
                      ],
                      controller: tabController,
                      indicatorSize: TabBarIndicatorSize.tab,
                      indicatorColor: kPrimaryColor,
                    ),
                    userDetails != null
                        ? Expanded(
                            child: TabBarView(
                              controller: tabController,
                              children: [
                                BasicDetailsTab(
                                    restaurantData:
                                        widget.restaurantData == null
                                            ? userDetails!.withRestaurant!.first
                                            : widget.restaurantData!,
                                    userData: userDetails),
                                PartnersListTab(
                                    rData: widget.restaurantData == null
                                        ? userDetails!.withRestaurant!.first
                                        : widget.restaurantData!),
                                // Container(),
                                //Container()
                              ],
                            ),
                          )
                        : const SizedBox(),
                  ],
                );
        }));
  }
}

class BasicDetailsTab extends StatelessWidget {
  final ResturantDetailsData restaurantData;
  final UserData? userData;
  const BasicDetailsTab(
      {super.key, required this.restaurantData, required this.userData});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ContractSignScreen(
                    resDataId: restaurantData, userData: userData!),
              ),
            );
          },
          child: const Icon(Icons.receipt_long)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            buildDetailRow('Business Type:', restaurantData.businessType ?? ''),
            buildDetailRow(
                'Business / Company Name:', restaurantData.businessName ?? ''),
            buildDetailRow('Trading Name:', restaurantData.tradingName ?? ''),
            buildDetailRow(
                'ABN or ACN:', restaurantData.abnAcn.toString() ?? ''),
            buildDetailRow('Address:', restaurantData.address ?? ''),
            buildDetailRow('Sub:', restaurantData.sub ?? ''),
            buildDetailRow('Postcode:', restaurantData.postcode ?? ''),
            buildDetailRow('State:', restaurantData.state ?? ''),
            buildDetailRow('Est. Monthly Requirement:',
                restaurantData.estMonthlyReq.toString() ?? ''),
            buildDetailRow('Business Year:', restaurantData.bYear ?? ''),
            const Divider(),
            userData == null
                ? const SizedBox()
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          const CustomeText(
                            text: "Owner Details",
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                          const Spacer(),
                          InkWell(
                            onTap: () {
                              Navigator.of(context).push(MaterialPageRoute(
                                builder: (context) => AddManagerScreen(
                                  user: userData!,
                                  isDriver: userData?.type?.toLowerCase() ==
                                          EmpType.driver
                                              .getStringValue()
                                              .toLowerCase()
                                      ? true
                                      : false,
                                ),
                              ));
                            },
                            child: const CustomeText(
                              text: "Edit",
                              fontWeight: FontWeight.bold,
                              color: kPrimaryColor,
                            ),
                          ),
                          const Gap(10)
                        ],
                      ),
                      const Gap(20),
                      buildDetailRow('Username:', userData?.fullname ?? ""),
                      buildDetailRow('Email:', userData?.email ?? ""),
                      buildDetailRow('Contact No:', userData?.contactNo ?? ""),
                    ],
                  ),
            const Gap(80),
          ],
        ),
      ),
    );
  }

  Widget buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
          ),
          const Gap(30),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class PartnersListTab extends StatefulWidget {
  final ResturantDetailsData rData;
  const PartnersListTab({super.key, required this.rData});

  @override
  State<PartnersListTab> createState() => _PartnersListTabState();
}

class _PartnersListTabState extends State<PartnersListTab> {
  List<PartnerData> list = [];

  @override
  void initState() {
    context.read<PartnerCubit>().get(widget.rData.id.toString());
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).push(MaterialPageRoute(
            builder: (context) => PartnersAddUpdateDetailsPage(
              restaurantData: widget.rData,
            ),
          ));
        },
        child: const Icon(Icons.add),
      ),
      body:
          BlocConsumer<PartnerCubit, PartnerState>(listener: (context, state) {
        if (state is PartnerLoaded) {
          if (state.partnerListModel.success == true) {
            list = state.partnerListModel.data!;
          }
        } else if (state is PartnerError) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
              content: Text('Something went wrong. Please try again!')));
        } else if (state is DeletePartnerLoading) {
          showLoadingWidget(context);
        } else if (state is DeletePartnerLoaded) {
          hideLoadingWidget(context);
          if (state.deletePartnerModel.success == true) {
            context.read<PartnerCubit>().updateList(widget.rData.id.toString());
          } else {
            Fluttertoast.showToast(
                msg: state.deletePartnerModel.message.toString());
          }
        } else if (state is DeletePartnerError) {
          hideLoadingWidget(context);
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
              content: Text('Partner deletion failed. Please try again!')));
        }
      }, builder: (context, state) {
        if (state is PartnerLoading) {
          return const LoadingWidget();
        }
        return list.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [Text("No Partners!"), Gap(80)],
                ),
              )
            : ListView.builder(
                itemCount: list.length,
                itemBuilder: (context, index) {
                  final partner = list[index];

                  return GenericActionCard(
                    onEdit: () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (context) => PartnersAddUpdateDetailsPage(
                        restaurantData: widget.rData,
                        partnerDetails: partner,
                      ),
                    )),
                    onDeleteConfirm: () {
                      context
                          .read<PartnerCubit>()
                          .delete(partner.id.toString());
                    },
                    child: ListTile(
                      leading: Image.network(
                        '${APIConst.idProof}${partner.idProof}',
                        // width: 90,
                        errorBuilder: (context, error, stackTrace) =>
                            const SizedBox(
                          height: 80,
                          width: 80,
                          child: Icon(Icons.image_not_supported_outlined),
                        ),
                      ),
                      title: Text(partner.partnerName.toMax()),
                      subtitle: Text(partner.contactNo.toMax()),
                    ),
                  );
                },
              );
      }),
      // body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      //   stream: docRef.snapshots(),
      //   builder: (context, snapshot) {
      //     if (snapshot.connectionState == ConnectionState.waiting) {
      //       return const Center(child: CircularProgressIndicator());
      //     }

      //     if (snapshot.hasError) {
      //       return const Center(
      //           child: Text('Error loading restaurant details'));
      //     }

      //     final restaurantDataMap = (snapshot.data?.data() ?? {});
      //     final partnersList =
      //         RestaurantData.fromJson(restaurantDataMap).partners;

      //     final resturantData = RestaurantData.fromJson(restaurantDataMap);

      //     if (partnersList.isEmpty) {
      //       return Center(
      //         child: Column(
      //           mainAxisAlignment: MainAxisAlignment.center,
      //           children: const [Text("No Partners!"), Gap(80)],
      //         ),
      //       );
      //     }

      //     return Column(
      //       children: [
      //         Expanded(
      //           child: ListView.builder(
      //             itemCount: partnersList.length,
      //             itemBuilder: (context, index) {
      //               final partner = partnersList[index];

      //               return GenericActionCard(
      //                 onEdit: () =>
      //                     Navigator.of(context).push(MaterialPageRoute(
      //                   builder: (context) => PartnersAddUpdateDetailsPage(
      //                     restaurantData: resturantData,
      //                     partnerDetails: partner,
      //                   ),
      //                 )),
      //                 onDeleteConfirm: () {
      //                   partnersList.remove(partner);
      //                   docRef.update({
      //                     "partners":
      //                         partnersList.map((e) => e.toMap()).toList()
      //                   });
      //                   // Navigator.of(context).pop();
      //                 },
      //                 child: ListTile(
      //                   leading: Image.network(
      //                     partner.imageUrl,
      //                     width: 90,
      //                     errorBuilder: (context, error, stackTrace) =>
      //                         const SizedBox(
      //                       height: 80,
      //                       width: 80,
      //                       child: Icon(Icons.image_not_supported_outlined),
      //                     ),
      //                   ),
      //                   title: Text(partner.name.toMax()),
      //                   subtitle: Text(partner.contactNo.toMax()),
      //                 ),
      //               );
      //             },
      //           ),
      //         ),
      //         if (resturantData.contract == null)
      //           Container(
      //             margin: const EdgeInsets.only(bottom: 20, top: 10),
      //             width: 200,
      //             child: ElevatedButton(
      //               onPressed: () {
      //                 Navigator.push(
      //                   context,
      //                   MaterialPageRoute(
      //                     builder: (context) =>
      //                         ContractSignScreen(resDataId: resturantData.id),
      //                   ),
      //                 );
      //               },
      //               child: const Text("Submit Contract"),
      //             ),
      //           )
      //       ],
      //     );
      //   },
      // ),
    );
  }
}
