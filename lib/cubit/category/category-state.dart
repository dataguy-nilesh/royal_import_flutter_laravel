import 'package:app/models/category-list.dart';
import 'package:app/models/category.dart';
import 'package:app/models/delete-category.dart';
import 'package:app/models/update-category.dart';

abstract class CategoryState {}

class CategoryInitial extends CategoryState {}

class CategoryLoading extends CategoryState {}

class CategoryLoaded extends CategoryState {
  final CategoryListModel categoryListModel;
  CategoryLoaded({required this.categoryListModel});
}

class CategoryError extends CategoryState {}

class AddCategoryLoading extends CategoryState {}

class AddCategoryLoaded extends CategoryState {
  CategoryModel questionCategoryModel;
  AddCategoryLoaded({required this.questionCategoryModel});
}

class AddCategoryError extends CategoryState {}

class SelectTabIndex extends CategoryState {
  final int index;
  SelectTabIndex({required this.index});
}

class UpdateCategoryListLoading extends CategoryState {}

class UpdateCategoryListLoaded extends CategoryState {
  final CategoryListModel categoryListModel;
  UpdateCategoryListLoaded({required this.categoryListModel});
}

class UpdateCategoryListError extends CategoryState {}

class UpdateCategoryLoading extends CategoryState {}

class UpdateCategoryLoaded extends CategoryState {
  UpdateCategoryModel updateModel;
  UpdateCategoryLoaded({required this.updateModel});
}

class UpdateCategoryError extends CategoryState {}

class DeleteCategoryLoading extends CategoryState {}

class DeleteCategoryLoaded extends CategoryState {
  DeleteCategoryModel deleteModel;
  DeleteCategoryLoaded({required this.deleteModel});
}

class DeleteCategoryError extends CategoryState {}

class ToggleSubCategoryExpansion extends CategoryState {}

// class AddQuestionLoading extends CategoryState {}

// class AddQuestionLoaded extends CategoryState {
//   QuestionAddModel questionAddModel;
//   AddQuestionLoaded({required this.questionAddModel});
// }

// class AddQuestionError extends CategoryState {}

// class UpdateQuestionLoading extends CategoryState {}

// class UpdateQuestionLoaded extends CategoryState {
//   QuestionUpdateModel questionUpdateModel;
//   UpdateQuestionLoaded({required this.questionUpdateModel});
// }

// class UpdateQuestionError extends CategoryState {}

// class DeleteQuestionLoading extends CategoryState {}

// class DeleteQuestionLoaded extends CategoryState {
//   QuestionDeleteModel questionDeleteModel;
//   DeleteQuestionLoaded({required this.questionDeleteModel});
// }

// class DeleteQuestionError extends CategoryState {}

// class SelectedCategories extends CategoryState {
//   List<CategoryData> list;
//   SelectedCategories({required this.list});
// }
