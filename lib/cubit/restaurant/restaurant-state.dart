import 'package:app/models/restaurant-create.dart';
import 'package:app/models/restaurant-list.dart';
import 'package:app/models/restaurant-update.dart';
import 'package:app/models/user-restaurant.dart';

abstract class RestaurantState {}

class RestaurantInitial extends RestaurantState {}

class AddRestaurantLoading extends RestaurantState {}

class AddRestaurantLoaded extends RestaurantState {
  final AddRestaurantModel addRestaurantModel;
  AddRestaurantLoaded({required this.addRestaurantModel});
}

class AddRestaurantError extends RestaurantState {}

class UserRestaurantDetailsLoading extends RestaurantState {}

class UserRestaurantDetailsLoaded extends RestaurantState {
  final UserRestaurantModel userRestaurantModel;
  UserRestaurantDetailsLoaded({required this.userRestaurantModel});
}

class UserRestaurantDetailsError extends RestaurantState {}

class RestaurantListLoading extends RestaurantState {}

class RestaurantListLoaded extends RestaurantState {
  final RestaurantListModel restaurantListModel;
  RestaurantListLoaded({required this.restaurantListModel});
}

class RestaurantListError extends RestaurantState {}

class UpdateRestaurantLoading extends RestaurantState {}

class UpdateRestaurantLoaded extends RestaurantState {
  final RestaurantUpdateModel restaurantUpdateModel;
  UpdateRestaurantLoaded({required this.restaurantUpdateModel});
}

class UpdateRestaurantError extends RestaurantState {}

class UpdateResturantContractLoading extends RestaurantState {}

class UpdateResturantContractLoaded extends RestaurantState {
  final RestaurantUpdateModel restaurantUpdateModel;
  UpdateResturantContractLoaded({required this.restaurantUpdateModel});
}

class UpdateResturantContractError extends RestaurantState {}
