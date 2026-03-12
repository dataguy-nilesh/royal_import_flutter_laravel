import 'package:app/cubit/category/category-state.dart';
import 'package:app/models/category-list.dart';
import 'package:app/models/category.dart';
import 'package:app/models/delete-category.dart';
import 'package:app/models/update-category.dart';
import 'package:app/repository/category.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CategoryCubit extends Cubit<CategoryState> {
  CategoryAPI categoryAPI;
  CategoryCubit(this.categoryAPI) : super(CategoryInitial());

  Map<String, bool> expandedSubcategories = {};


  add(Map<String, dynamic> req) async {
    try {
      emit(AddCategoryLoading());
      CategoryModel categoryModel = await categoryAPI.add(req);
      emit(AddCategoryLoaded(questionCategoryModel: categoryModel));
    } catch (e) {
      emit(AddCategoryError());
    }
  }

  selectTabIndex(int index) {
    emit(SelectTabIndex(index: index));
  }

  list(String type) async {
    try {
      emit(CategoryLoading());
      CategoryListModel categoryListModel = await categoryAPI.list(type);
      emit(CategoryLoaded(categoryListModel: categoryListModel));
    } catch (e) {
      emit(CategoryError());
    }
  }

  updatedList(String type) async {
    try {
      emit(UpdateCategoryListLoading());
      CategoryListModel categoryListModel = await categoryAPI.list(type);
      emit(UpdateCategoryListLoaded(categoryListModel: categoryListModel));
    } catch (e) {
      emit(UpdateCategoryListError());
    }
  }

  update(String id, Map<String, dynamic> req) async {
    try {
      emit(UpdateCategoryLoading());
      UpdateCategoryModel updateCategoryModel =
          await categoryAPI.update(id, req);
      emit(UpdateCategoryLoaded(updateModel: updateCategoryModel));
    } catch (e) {
      emit(UpdateCategoryError());
    }
  }

  delete(String id) async {
    try {
      emit(DeleteCategoryLoading());
      DeleteCategoryModel deleteCategoryModel = await categoryAPI.delete(id);
      emit(DeleteCategoryLoaded(deleteModel: deleteCategoryModel));
    } catch (e) {
      emit(DeleteCategoryError());
    }
  }

   void toggleSubCategoryExpansion(String subCategoryId) {
    expandedSubcategories[subCategoryId] =
        !(expandedSubcategories[subCategoryId] ?? false);
    emit(ToggleSubCategoryExpansion()); // Emit a state to update the UI
  }

  // Check if a subcategory is expanded
  bool? isSubCategoryExpanded(String subCategoryId) {
    return expandedSubcategories[subCategoryId];
  }

//   list() async {
//     try {
//       emit(CategoryLoading());
//       Future.delayed(const Duration(seconds: 1), () {});
//       QuestionCategoryListModel questionListModel = await categoryAPI.list();
//       emit(CategoryLoaded(questionListModel: questionListModel));
//     } catch (e) {
//       emit(CategoryError());
//     }
//   }

//   update(String id, String category) async {
//     try {
//       emit(UpdateCategoryLoading());
//       QuestionCategoryUpdateModel updateModel =
//           await categoryAPI.update(id, category);
//       emit(UpdateCategoryLoaded(updateModel: updateModel));
//     } catch (e) {
//       emit(UpdateCategoryError());
//     }
//   }

//   updatedList() async {
//     try {
//       emit(QuestionInitial());

//       QuestionCategoryListModel questionListModel = await categoryAPI.list();
//       emit(CategoryLoaded(questionListModel: questionListModel));
//     } catch (e) {
//       emit(CategoryError());
//     }
//   }

//   delete(String id) async {
//     try {
//       emit(DeleteCategoryLoading());
//       QuestionDeleteModel deleteModel = await categoryAPI.delete(id.toString());
//       emit(DeleteCategoryLoaded(deleteModel: deleteModel));
//     } catch (e) {
//       emit(DeleteCategoryError());
//     }
//   }

//   addQuestion(String question, String categoryId, List<String> answers) async {
//     try {
//       emit(AddQuestionLoading());
//       QuestionAddModel questionAddModel =
//           await questionAPI.add(question, categoryId, answers);
//       emit(AddQuestionLoaded(questionAddModel: questionAddModel));
//     } catch (e) {
//       emit(AddQuestionError());
//     }
//   }

//   updateQuestion(String queId, String question, String categoryId,
//       List<String> answers) async {
//     try {
//       emit(UpdateQuestionLoading());
//       QuestionUpdateModel questionUpdateModel =
//           await questionAPI.update(queId, question, categoryId, answers);
//       log("Response : ${questionUpdateModel.toString()}");
//       emit(UpdateQuestionLoaded(questionUpdateModel: questionUpdateModel));
//     } catch (e) {
//       emit(UpdateQuestionError());
//     }
//   }

//   deleteQuestion(String queId) async {
//     try {
//       emit(DeleteQuestionLoading());
//       QuestionDeleteModel questionDeleteModel = await questionAPI.delete(queId);
//       emit(DeleteQuestionLoaded(questionDeleteModel: questionDeleteModel));
//     } catch (e) {
//       emit(DeleteQuestionError());
//     }
//   }

//   selectedCategories(List<WithCategories> categories) {
//     emit(QuestionInitial());
//     List<CategoryData> list = [];
//     for (int i = 0; i < categories.length; i++) {
//       list.add(CategoryData(
//           categoryName: categories[i].categoryName,
//           createdAt: categories[i].createdAt,
//           deletedAt: categories[i].deletedAt,
//           id: categories[i].id,
//           status: categories[i].status,
//           updatedAt: categories[i].updatedAt));
//     }
//     emit(SelectedCategories(list: list));
//   }
}
