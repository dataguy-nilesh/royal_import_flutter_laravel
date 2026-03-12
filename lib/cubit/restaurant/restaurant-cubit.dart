import 'dart:io';

import 'package:app/cubit/restaurant/restaurant-state.dart';
import 'package:app/models/restaurant-create.dart';
import 'package:app/models/restaurant-list.dart';
import 'package:app/models/restaurant-update.dart';
import 'package:app/models/user-restaurant.dart';
import 'package:app/repository/restaurant.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class RestaurantCubit extends Cubit<RestaurantState> {
  RestaurantAPI restaurantAPI;
  RestaurantCubit(this.restaurantAPI) : super(RestaurantInitial());

  add(
      String tradingName,
      String businessType,
      String businessName,
      String abcAcn,
      String estMonthly,
      String businessYear,
      File? image,
      String address,
      String userId,
      String sub,
      String postcode,
      String state) async {
    try {
      emit(AddRestaurantLoading());
      AddRestaurantModel addRestaurantModel = await restaurantAPI.add(
          tradingName,
          businessType,
          businessName,
          abcAcn,
          estMonthly,
          businessYear,
          image,
          address,
          userId,
          sub,
          postcode,
          state);
      emit(AddRestaurantLoaded(addRestaurantModel: addRestaurantModel));
    } catch (e) {
      emit(AddRestaurantError());
    }
  }

  restaurantDetails(String id) async {
    try {
      emit(UserRestaurantDetailsLoading());
      UserRestaurantModel userRestaurantModel =
          await restaurantAPI.restauntDetails(id);
      emit(UserRestaurantDetailsLoaded(
          userRestaurantModel: userRestaurantModel));
    } catch (e) {
      emit(UserRestaurantDetailsError());
    }
  }

  list() async {
    try {
      emit(RestaurantListLoading());
      RestaurantListModel restaurantListModel = await restaurantAPI.list();
      emit(RestaurantListLoaded(restaurantListModel: restaurantListModel));
    } catch (e) {
      emit(RestaurantListError());
    }
  }

  updateList() async {
    try {
      emit(RestaurantInitial());
      RestaurantListModel restaurantListModel = await restaurantAPI.list();
      emit(RestaurantListLoaded(restaurantListModel: restaurantListModel));
    } catch (e) {
      emit(RestaurantListError());
    }
  }

  update(
      String id,
      String tradingName,
      String businessType,
      String businessName,
      String abcAcn,
      String estMonthly,
      String businessYear,
      File? image,
      String address,
      String userId,
      String sub,
      String postcode,
      String state) async {
    try {
      emit(UpdateRestaurantLoading());
      RestaurantUpdateModel restaurantUpdateModel = await restaurantAPI.update(
          id,
          tradingName,
          businessType,
          businessName,
          abcAcn,
          estMonthly,
          businessYear,
          image,
          address,
          userId,
          sub,
          postcode,
          state);
      emit(
          UpdateRestaurantLoaded(restaurantUpdateModel: restaurantUpdateModel));
    } catch (e) {
      emit(UpdateRestaurantError());
    }
  }

  updateContract(
    String id,
    File? contract,
  ) async {
    // try {
    emit(UpdateResturantContractLoading());
    RestaurantUpdateModel restaurantUpdateModel =
        await restaurantAPI.updateContract(
      id,
      contract,
    );
    emit(UpdateResturantContractLoaded(
        restaurantUpdateModel: restaurantUpdateModel));
    // } catch (e) {
    //   emit(UpdateResturantContractError());
    // }
  }
}
