import 'package:app/cubit/main_category.dart/category-state.dart';
import 'package:app/models/add_main_category.dart';
import 'package:app/models/delete_main_category.dart';
import 'package:app/models/main_category_list.dart';
import 'package:app/models/update-main-category.dart';
import 'package:app/repository/main_category.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MainCategoryCubit extends Cubit<MainCategoryState> {
  MainCategoryAPI mainCategoryAPI;
  MainCategoryCubit(this.mainCategoryAPI) : super(MainCategoryInitial());

  add(String name) async {
    // try {
    emit(AddMainCategoryLoading());
    AddMainCategoryModel addMainCategoryModel = await mainCategoryAPI.add(name);
    emit(AddMainCategoryLoaded(addMainCategoryModel: addMainCategoryModel));
    // } catch (e) {
    //   emit(AddMainCategoryError());
    // }
  }

  list() async {
    try {
      emit(MainCategoryLoading());
      MainCategoryListModel mainCategoryListModel =
          await mainCategoryAPI.list();
      emit(MainCategoryLoaded(mainCategoryListModel: mainCategoryListModel));
    } catch (e) {
      emit(MainCategoryError());
    }
  }

  updatedList() async {
    try {
      emit(MainCategoryInitial());
      MainCategoryListModel mainCategoryListModel =
          await mainCategoryAPI.list();
      emit(MainCategoryLoaded(mainCategoryListModel: mainCategoryListModel));
    } catch (e) {
      emit(MainCategoryError());
    }
  }

  delete(String id) async {
    try {
      emit(DeleteMainCategoryLoading());
      DeleteMainCategoryModel deleteMainCategoryModel =
          await mainCategoryAPI.delete(id);
      emit(DeleteMainCategoryLoaded(
          deleteMainCategoryModel: deleteMainCategoryModel));
    } catch (e) {
      emit(DeleteMainCategoryError());
    }
  }

  update(String id, String name) async {
    try {
      emit(UpdateMainCategoryLoading());
      UpdateMainCategoryModel updateMainCategoryModel =
          await mainCategoryAPI.update(id, name);
      emit(UpdateMainCategoryLoaded(
          updateMainCategoryModel: updateMainCategoryModel));
    } catch (e) {
      emit(UpdateMainCategoryError());
    }
  }

  selectTabIndex(int index) async {
    emit(SelectedTabIndex(idx: index));
  }
}
