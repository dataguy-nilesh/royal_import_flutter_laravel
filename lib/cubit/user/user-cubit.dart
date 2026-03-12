import 'package:app/cubit/user/user-state.dart';
import 'package:app/models/get_user_data.dart';
import 'package:app/models/user-add.dart';
import 'package:app/models/user-delete.dart';
import 'package:app/models/user-details.dart';
import 'package:app/models/user-list.dart';
import 'package:app/models/user-update.dart';
import 'package:app/repository/user.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class UserCubit extends Cubit<UserState> {
  UserAPI userAPI;
  UserCubit(this.userAPI) : super(UserInitial());

  add(Map<String, dynamic> req) async {
    try {
      emit(AddUserLoading());
      AddUserModel addUserModel = await userAPI.add(req);
      emit(AddUserLoaded(addUserModel: addUserModel));
    } catch (e) {
      emit(AddUserError());
    }
  }

  list() async {
    try {
      emit(UserListLoading());
      UserListModel userListModel = await userAPI.userList();
      emit(UserListLoaded(userListModel: userListModel));
    } catch (e) {
      emit(UserListError());
    }
  }

  updateList() async {
    try {
      emit(UserInitial());
      UserListModel userListModel = await userAPI.userList();
      emit(UserListLoaded(userListModel: userListModel));
    } catch (e) {
      emit(UserListError());
    }
  }

  updateUser(String id, Map<String, dynamic> req) async {
    try {
      emit(UpdateUserLoading());
      UpdateUserModel updateUserModel = await userAPI.update(id, req);
      emit(UpdateUserLoaded(updateUserModel: updateUserModel));
    } catch (e) {
      emit(UpdateUserError());
    }
  }

  deleteUser(String id) async {
    try {
      emit(DeleteUserLoading());
      DeleteUserModel deleteUserModel = await userAPI.deleteUser(id);
      emit(DeleteUserLoaded(deleteUserModel: deleteUserModel));
    } catch (e) {
      emit(DeleteUserError());
    }
  }

  details(String id) async {
    try {
      emit(UserDetailsLoading());
      UserDetailsModel userDetailsModel = await userAPI.details(id);
      emit(UserDetailsLoaded(userDetailsModel: userDetailsModel));
    } catch (e) {
      emit(UserDetailsError());
    }
  }

  getUser(String userId) async {
    try {
      emit(UserDetailsLoading());
      GetUserDataModel getUserDataModel = await userAPI.getUser(userId);
      emit(GetUser(getUserDataModel: getUserDataModel));
    } catch (e) {
      emit(UserDetailsError());
    }
  }
}
