import 'dart:developer';

import 'package:app/constants/size_config.dart';
import 'package:app/cubit/main_category.dart/category-state.dart';
import 'package:app/cubit/main_category.dart/categry-cubit.dart';
import 'package:app/models/main_category_list.dart';
import 'package:app/models/product.dart';
import 'package:app/screens/admin/manage_product.dart';
import 'package:app/screens/admin/manage_sub_category.dart';
import 'package:app/theme/app_theme.dart';
import 'package:app/theme/theme_colors.dart';
import 'package:app/widgets/loading.dart';
import 'package:app/widgets/title_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

class CategoryTypeScreen extends StatefulWidget {
  const CategoryTypeScreen({super.key});

  @override
  State<CategoryTypeScreen> createState() => _CategoryTypeScreenState();
}

class _CategoryTypeScreenState extends State<CategoryTypeScreen> {
  List<MainCategoryData> mainCategoryList = [];

  @override
  void initState() {
    context.read<MainCategoryCubit>().list();
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.pushReplacement(context,
            MaterialPageRoute(builder: (_) => const ManageProductScreen()));
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Main Category"),
        ),
        body: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            children: [
              Expanded(
                child: BlocConsumer<MainCategoryCubit, MainCategoryState>(
                    listener: (context, state) {
                  if (state is MainCategoryLoaded) {
                    if (state.mainCategoryListModel.success == true) {
                      mainCategoryList = state.mainCategoryListModel.data!;
                    }
                  } else if (state is MainCategoryError) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                        content:
                            Text('Something went wrong. Please try again!')));
                  } else if (state is DeleteMainCategoryLoading) {
                    showLoadingWidget(context);
                  } else if (state is DeleteMainCategoryLoaded) {
                    Navigator.pop(context);
                    if (state.deleteMainCategoryModel.success == true) {
                      context.read<MainCategoryCubit>().updatedList();
                    }
                  } else if (state is DeleteMainCategoryError) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                        content:
                            Text('Something went wrong. Please try again!.')));
                  }
                }, builder: (context, state) {
                  if (state is MainCategoryLoading) {
                    return const Center(
                      child: LoadingWidget(),
                    );
                  }
                  return ListView.builder(
                      itemCount: mainCategoryList.length,
                      itemBuilder: (context, index) => Column(
                            children: [
                              Container(
                                alignment: Alignment.center,
                                height: 40,
                                width: SizeConfig.screenWidth,
                                // padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                    border: Border.all(color: kPrimaryColor),
                                    borderRadius: BorderRadius.circular(10)),
                                child: Row(
                                  children: [
                                    const Gap(10),
                                    Expanded(
                                      child: SingleChildScrollView(
                                        scrollDirection: Axis.horizontal,
                                        child: CustomeText(
                                          // text: "Oil",
                                          text: mainCategoryList[index]
                                                  .mainCategoryName ??
                                              '',
                                          color: black,
                                          fontSize: 18,
                                          fontWeight: FontWeight.w700,
                                          textAlign: TextAlign.center,
                                        ),
                                      ),
                                    ),
                                    const Gap(10),
                                    InkWell(
                                      onTap: () {
                                        showDialog(
                                          context: context,
                                          builder: (context) =>
                                              AddMainCategoryDialog(
                                            subCategory: SubCategory(
                                                mainCategory:
                                                    mainCategoryList[index]
                                                            .mainCategoryName ??
                                                        '',
                                                id: mainCategoryList[index]
                                                    .id
                                                    .toString()),
                                          ),
                                        );
                                      },
                                      child: const Icon(Icons.edit,
                                          color: kPrimaryColor),
                                    ),
                                    const Gap(10),
                                    InkWell(
                                      onTap: () {
                                        showDeleteDialog(
                                          context: context,
                                          title: "Delete Main Category?",
                                          subtitle:
                                              "Are you sure you want to delete main Cateogry? All Products and Brand under this Main category will be deleted!",
                                          onYesPressed: () async {
                                            context
                                                .read<MainCategoryCubit>()
                                                .delete(mainCategoryList[index]
                                                    .id
                                                    .toString());
                                          },
                                        );
                                      },
                                      child: const Icon(Icons.delete,
                                          color: kPrimaryColor),
                                    ),
                                    const Gap(10)
                                  ],
                                ),
                              ),
                              const Gap(07)
                            ],
                          ));
                }),
              ),
              BlocListener<MainCategoryCubit, MainCategoryState>(
                listener: (context, state) {
                  log(state.toString());
                  if (state is AddMainCategoryLoading) {
                    showLoadingWidget(context);
                  }
                  if (state is AddMainCategoryLoaded) {
                    Navigator.pop(context);

                    if (state.addMainCategoryModel.success == true) {
                      log("==========> ${state.addMainCategoryModel.success}");
                      // Fluttertoast.showToast(
                      //     msg: state.questionCategoryModel.message
                      //         .toString());
                      context.read<MainCategoryCubit>().updatedList();
                    } else {
                      log("==========>");
                      // Fluttertoast.showToast(
                      //     msg: state.addMainCategoryModel.message
                      //         .toString());
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text(
                              state.addMainCategoryModel.message.toString())));
                    }
                  } else if (state is AddMainCategoryError) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                        content:
                            Text('Something went wrong!. Please try again!')));
                  } else if (state is UpdateMainCategoryLoading) {
                    showLoadingWidget(context);
                  } else if (state is UpdateMainCategoryLoaded) {
                    Navigator.pop(context);
                    if (state.updateMainCategoryModel.success == true) {
                      context.read<MainCategoryCubit>().updatedList();
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text(state.updateMainCategoryModel.message
                              .toString())));
                    }
                  } else if (state is UpdateMainCategoryError) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                        content:
                            Text('Something went wrong!. Please try again!')));
                  }
                },
                child: OutlinedButton(
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (context) => AddMainCategoryDialog(
                        subCategory: SubCategory(
                          mainCategory: '',
                        ),
                      ),
                    );
                  },
                  child: const Text("Add Main Category"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AddMainCategoryDialog extends StatefulWidget {
  final SubCategory subCategory;
  const AddMainCategoryDialog({super.key, required this.subCategory});

  @override
  State<AddMainCategoryDialog> createState() => _AddMainCategoryDialogState();
}

class _AddMainCategoryDialogState extends State<AddMainCategoryDialog> {
  final _controller = TextEditingController();

  @override
  void initState() {
    _controller.text = widget.subCategory.mainCategory ?? "";
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.subCategory.mainCategory != null
                  ? "Edit Main Category"
                  : "Add Main Category",
              style: context.titleLarge,
            ),
            const Gap(10),
            TextField(
              maxLength: 30,
              controller: _controller,
              decoration: const InputDecoration(hintText: "Main Category Name"),
            ),
            const Gap(10),
            SizedBox(
              width: 300,
              child: Row(
                children: [
                  Expanded(
                      child: OutlinedButton(
                          onPressed: Navigator.of(context).pop,
                          child: const Text("Cancel"))),
                  const Gap(10),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        if (_controller.text.trim().isNotEmpty) {
                          print(widget.subCategory.mainCategory);
                          final sub = widget.subCategory.copyWith(
                            mainCategory: _controller.text,
                          );
                          // FocusScope.of(context).unfocus();
                          _addSubCategory(sub);
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Error! Add  SubCategory Name!"),
                            ),
                          );
                        }
                      },
                      style: OutlinedButton.styleFrom().copyWith(
                        backgroundColor:
                            const MaterialStatePropertyAll(kPrimaryColor),
                        foregroundColor: const MaterialStatePropertyAll(white),
                      ),
                      child: Text(widget.subCategory.mainCategory != null
                          ? "Update"
                          : "Add"),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _addSubCategory(SubCategory subcat) async {
    FocusScope.of(context).unfocus();

    if (widget.subCategory.mainCategory != '') {
      context
          .read<MainCategoryCubit>()
          .update(widget.subCategory.id, subcat.mainCategory);
    } else {
      context.read<MainCategoryCubit>().add(subcat.mainCategory);
    }
    Navigator.pop(context);
    // if (widget.subCategory.mainCategory != null) {
    //   // context.read<MainCategoryCubit>().update(subcat.id,
    //   //     {'category_name': subcat.name, 'category_type': subcat.mainCategory});
    // } else {
    //   context.read<MainCategoryCubit>().add(subcat.mainCategory);
    // }
  }
}
