import 'package:app/models/get_user_data.dart';
import 'package:app/models/user-add.dart';
import 'package:app/models/user-delete.dart';
import 'package:app/models/user-details.dart';
import 'package:app/models/user-list.dart';
import 'package:app/models/user-update.dart';

abstract class UserState {}

class UserInitial extends UserState {}

class AddUserLoading extends UserState {}

class AddUserLoaded extends UserState {
  final AddUserModel addUserModel;
  AddUserLoaded({required this.addUserModel});
}

class AddUserError extends UserState {}

class UserListLoading extends UserState {}

class UserListLoaded extends UserState {
  final UserListModel userListModel;
  UserListLoaded({required this.userListModel});
}

class UserListError extends UserState {}

class UpdateUserLoading extends UserState {}

class UpdateUserLoaded extends UserState {
  final UpdateUserModel updateUserModel;
  UpdateUserLoaded({required this.updateUserModel});
}

class UpdateUserError extends UserState {}

class DeleteUserLoading extends UserState {}

class DeleteUserLoaded extends UserState {
  final DeleteUserModel deleteUserModel;
  DeleteUserLoaded({required this.deleteUserModel});
}

class DeleteUserError extends UserState {}

class UserDetailsLoading extends UserState {}

class UserDetailsLoaded extends UserState {
  final UserDetailsModel userDetailsModel;
  UserDetailsLoaded({required this.userDetailsModel});
}

class UserDetailsError extends UserState {}

class GetUser extends UserState {
  final GetUserDataModel getUserDataModel;
  GetUser({required this.getUserDataModel});
}
