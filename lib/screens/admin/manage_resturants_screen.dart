import 'package:app/cubit/restaurant/restaurant-cubit.dart';
import 'package:app/cubit/restaurant/restaurant-state.dart';
import 'package:app/models/restaurant-list.dart';
import 'package:app/screens/add_resturant_details_screen.dart';
import 'package:app/screens/view_resturant_page.dart';
import 'package:app/widgets/generic_action_card.dart';
import 'package:app/widgets/loading.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ManageResturantsScreen extends StatefulWidget {
  const ManageResturantsScreen({super.key});

  @override
  State<ManageResturantsScreen> createState() => _ManageResturantsScreenState();
}

class _ManageResturantsScreenState extends State<ManageResturantsScreen> {
  List<ResturantDetailsData> list = [];

  @override
  void initState() {
    context.read<RestaurantCubit>().list();
    super.initState();
  }

  Future<void> _onRefresh() async {
    await context.read<RestaurantCubit>().list();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          elevation: 1,
          title: const Text("Manage Restaurants"),
        ),
        body: BlocConsumer<RestaurantCubit, RestaurantState>(
          listener: (context, state) {
            if (state is RestaurantListLoaded) {
              list = state.restaurantListModel.data!;
            } else if (state is RestaurantListError) {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text('Something went wrong. Please try again!')));
            }
          },
          builder: (context, state) {
            if (state is RestaurantListLoading) {
              return const LoadingWidget();
            }
            return RefreshIndicator(
              onRefresh: _onRefresh,
              child: list.isEmpty
                  ? const Expanded(
                      child: Center(
                      child: Text("No Restaurant Found"),
                    ))
                  : ListView.builder(
                      itemCount: list.length,
                      itemBuilder: (context, index) {
                        final resturant = list[index];

                        return GenericActionCard(
                          onEdit: () =>
                              Navigator.of(context).push(MaterialPageRoute(
                            builder: (context) =>
                                AddRestaurantDetailsScreen(data: resturant),
                          )),
                          child: ListTile(
                            onTap: () =>
                                Navigator.of(context).push(MaterialPageRoute(
                              builder: (context) =>
                                  RestaurantViewPage(restaurantData: resturant),
                            )),
                            // leading: CircleAvatar(
                            //   minRadius: 30,
                            //   maxRadius: 30,
                            //   backgroundImage: NetworkImage(
                            //     '${APIConst.restaurantImage}${resturant.bImage?.replaceAll('"', "").toString()}',
                            //   ),
                            // ),
                            title: Text(resturant.businessName ?? ''),

                            // subtitle: Text(resturant.contactNo),
                          ),
                        );
                      },
                    ),
            );
          },
        ));
  }
}
