import 'package:app/models/add_main_category.dart';
import 'package:app/models/delete_main_category.dart';
import 'package:app/models/main_category_list.dart';
import 'package:app/models/update-main-category.dart';

abstract class MainCategoryState {}

class MainCategoryInitial extends MainCategoryState {}

class MainCategoryLoading extends MainCategoryState {}

class MainCategoryLoaded extends MainCategoryState {
  final MainCategoryListModel mainCategoryListModel;
  MainCategoryLoaded({required this.mainCategoryListModel});
}

class MainCategoryError extends MainCategoryState {}

class AddMainCategoryLoading extends MainCategoryState {}

class AddMainCategoryLoaded extends MainCategoryState {
  AddMainCategoryModel addMainCategoryModel;
  AddMainCategoryLoaded({required this.addMainCategoryModel});
}

class AddMainCategoryError extends MainCategoryState {}

class UpdateMainCategoryLoading extends MainCategoryState {}

class UpdateMainCategoryLoaded extends MainCategoryState {
  UpdateMainCategoryModel updateMainCategoryModel;
  UpdateMainCategoryLoaded({required this.updateMainCategoryModel});
}

class UpdateMainCategoryError extends MainCategoryState {}

class DeleteMainCategoryLoading extends MainCategoryState {}

class DeleteMainCategoryLoaded extends MainCategoryState {
  DeleteMainCategoryModel deleteMainCategoryModel;
  DeleteMainCategoryLoaded({required this.deleteMainCategoryModel});
}

class DeleteMainCategoryError extends MainCategoryState {}

class SelectedTabIndex extends MainCategoryState {
  final int idx;
  SelectedTabIndex({required this.idx});
}
