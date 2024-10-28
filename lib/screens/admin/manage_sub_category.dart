import 'dart:io';
import 'package:app/cubit/brand/brand-cubit.dart';
import 'package:app/cubit/brand/brand-state.dart';
import 'package:app/cubit/category/category-state.dart';
import 'package:app/cubit/main_category.dart/category-state.dart';
import 'package:app/cubit/main_category.dart/categry-cubit.dart';
import 'package:app/models/category-list.dart';
import 'package:app/models/main_category_list.dart';
import 'package:app/screens/admin/add_category_type.dart';
import 'package:app/widgets/loading.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:app/cubit/category/categry-cubit.dart';
import 'package:app/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:gap/gap.dart';

import '../../constants/size_config.dart';
import '../../models/product.dart';
import '../../theme/theme_colors.dart';
import '../../widgets/title_widget.dart';

class ManageSubCategory extends StatefulWidget {
  const ManageSubCategory({super.key});

  @override
  State<ManageSubCategory> createState() => _ManageSubCategoryState();
}

class _ManageSubCategoryState extends State<ManageSubCategory>
    with SingleTickerProviderStateMixin {
  List<MainCategoryData> categories = [];

  final pageController = PageController();
  late TabController _tabController;
  var selectedIndex = 0;

  @override
  void initState() {
    context.read<MainCategoryCubit>().list();
    super.initState();
  }

  getCategories(List<MainCategoryData> data) async {
    _tabController = TabController(length: data.length, vsync: this);

    _tabController.addListener(() {
      print("=====> ${_tabController.length}");

      context.read<CategoryCubit>().selectTabIndex(_tabController.index);
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Manage Products",
        ),
        actions: [
          InkWell(
              // onTap: () => Navigator.push(
              //     context,
              //     MaterialPageRoute(
              //         builder: (_) => const CategoryTypeScreen())),

              onTap: () async {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CategoryTypeScreen()),
                );
              },
              child: const Icon(Icons.add)),
          SizedBox(
            width: MediaQuery.of(context).size.width * .04,
          )
        ],
      ),
      body: BlocConsumer<MainCategoryCubit, MainCategoryState>(
        listener: (context, state) {
          if (state is MainCategoryLoaded) {
            if (state.mainCategoryListModel.success == true) {
              categories = state.mainCategoryListModel.data!;
              getCategories(categories);
            }
          }
        },
        builder: (context, state) {
          return Column(
            children: [
              const Gap(10),
              categories.isEmpty
                  ? const SizedBox()
                  : BlocConsumer<CategoryCubit, CategoryState>(
                      listener: (context, state) {
                      if (state is SelectTabIndex) {
                        selectedIndex = state.index;
                      }
                    }, builder: (context, state) {
                      return TabBar(
                        isScrollable: true,
                        controller: _tabController,
                        onTap: (index) {
                          context.read<CategoryCubit>().selectTabIndex(index);
                        },

                        indicator: null, // Hide the indicator
                        tabs: categories.map((category) {
                          int index = categories.indexOf(category);
                          return Tab(
                            child: Container(
                              height: 35,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 30),
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: selectedIndex == index
                                    ? kPrimaryColor
                                    : grey,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                category.mainCategoryName!,
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w500,
                                  color: selectedIndex == index
                                      ? Colors.white
                                      : Colors.black,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                        labelPadding: EdgeInsets.zero,
                        indicatorColor: Colors.transparent,

                        padding: EdgeInsets.zero,
                      );
                    }),
              categories.isEmpty
                  ? const SizedBox()
                  : Expanded(
                      child: TabBarView(
                          physics: const NeverScrollableScrollPhysics(),
                          controller: _tabController,
                          children: categories
                              .map((e) => SingleCategoryWidget(
                                    key: UniqueKey(),
                                    mainCatName: e.id.toString(),
                                  ))
                              .toList())),
              const Gap(10),
            ],
          );
        },
      ),
    );
  }
}

// class SingleCategoryWidget extends StatefulWidget {
//   const SingleCategoryWidget({super.key, required this.mainCatName});

//   final String mainCatName;

//   @override
//   State<SingleCategoryWidget> createState() => _SingleCategoryWidgetState();
// }

// class _SingleCategoryWidgetState extends State<SingleCategoryWidget> {
//   @override
//   void initState() {
//     context.read<CategoryCubit>().list(widget.mainCatName);
//     super.initState();
//   }

//   List<CategoryData> list = [];
//   final Map<String, bool> expandedSubcategories = {};

//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       children: [
//         Expanded(
//           child: BlocConsumer<CategoryCubit, CategoryState>(
//               listener: (context, state) {
//             // if (state is AddCategoryLoaded) {
//             //   Navigator.pop(context);
//             //   if (state.questionCategoryModel.success!) {
//             //     Fluttertoast.showToast(
//             //         msg: state.questionCategoryModel.message.toString());
//             //   }
//             // } else if (state is AddCategoryError) {
//             //   ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
//             //       content: Text('Something went wrong!. Please try again!')));
//             // }
//             if (state is CategoryLoaded) {
//               if (state.categoryListModel.success!) {
//                 list = state.categoryListModel.data!;
//               } else {
//                 Fluttertoast.showToast(msg: 'No Data');
//               }
//             } else if (state is CategoryError) {
//               ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
//                   content: Text('Something went wrong!. Please try again!')));
//             } else if (state is UpdateCategoryListLoading) {
//             } else if (state is UpdateCategoryListLoaded) {
//               if (state.categoryListModel.success!) {
//                 list = state.categoryListModel.data!;
//               }
//             } else if (state is UpdateCategoryListError) {
//               ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
//                   content: Text('Something went wrong!. Please try again!')));
//             } else if (state is DeleteCategoryLoading) {
//             } else if (state is DeleteCategoryLoaded) {
//               if (state.deleteModel.success!) {
//                 context.read<CategoryCubit>().updatedList(widget.mainCatName);
//               }
//             } else if (state is DeleteCategoryError) {
//               ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
//                   content: Text('Something went wrong!. Please try again!')));
//             }
//           }, builder: (context, state) {
//             if (state is CategoryLoading) {
//               return const LoadingWidget();
//             }
//             return ListView.builder(
//               itemCount: list.length,
//               itemBuilder: (context, index) => SingleSubCategoryWidget(
//                 list[index],
//                 key: UniqueKey(),
//                 isExpanded:
//                     expandedSubcategories[list[index].id.toString()] ?? false,
//                 onExpandToggle: () {
//                   setState(() {
//                     expandedSubcategories[list[index].id.toString()] =
//                         !(expandedSubcategories[list[index].id.toString()] ??
//                             false);
//                   });
//                 },
//               ),
//             );
//           }),
//         ),
//         const Gap(10),
//         Padding(
//           padding: const EdgeInsets.all(8.0),
//           child: OutlinedButton(
//             onPressed: () {
//               showDialog(
//                 context: context,
//                 builder: (context) => AddSubCategoryDialog(
//                   subCategory: SubCategory(mainCategory: widget.mainCatName),
//                 ),
//               );
//             },
//             child: const Text("Add Subcategory"),
//           ),
//         )
//       ],
//     );
//   }
// }

class SingleCategoryWidget extends StatefulWidget {
  const SingleCategoryWidget({super.key, required this.mainCatName});

  final String mainCatName;

  @override
  State<SingleCategoryWidget> createState() => _SingleCategoryWidgetState();
}

class _SingleCategoryWidgetState extends State<SingleCategoryWidget> {
  List<CategoryData> list = [];
  bool _isDataLoaded = false; // Flag to track if data is already loaded
  final Map<String, bool> expandedSubcategories = {};

  @override
  void initState() {
    super.initState();
    _fetchCategories(); // Fetch the categories once at initialization
  }

  // Method to fetch categories based on the main category
  void _fetchCategories() {
    if (!_isDataLoaded) {
      context.read<CategoryCubit>().list(widget.mainCatName);
    }
  }

  // Method to refresh the category list after adding a subcategory
  void _refreshCategories() {
    setState(() {
      _isDataLoaded = false; // Mark data as not loaded to re-fetch
      _fetchCategories(); // Fetch the updated list
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: BlocConsumer<CategoryCubit, CategoryState>(
            listener: (context, state) {
              if (state is CategoryLoaded) {
                if (state.categoryListModel.success!) {
                  list = state.categoryListModel.data!;
                  _isDataLoaded = true; // Data has been successfully loaded
                } else {
                  Fluttertoast.showToast(msg: 'No Data');
                }
              } else if (state is CategoryError) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Something went wrong!. Please try again!'),
                  ),
                );
              } else if (state is DeleteCategoryLoaded) {
                if (state.deleteModel.success!) {
                  _refreshCategories(); // Refresh list after deletion
                }
              }
            },
            builder: (context, state) {
              if (state is CategoryLoading && !_isDataLoaded) {
                return const LoadingWidget();
              }
              return ListView.builder(
                itemCount: list.length,
                itemBuilder: (context, index) => SingleSubCategoryWidget(
                  list[index],
                  key: UniqueKey(),
                  isExpanded:
                      expandedSubcategories[list[index].id.toString()] ?? false,
                  onExpandToggle: () {
                    setState(() {
                      expandedSubcategories[list[index].id.toString()] =
                          !(expandedSubcategories[list[index].id.toString()] ??
                              false);
                    });
                  },
                ),
              );
            },
          ),
        ),
        const Gap(10),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: OutlinedButton(
            onPressed: () async {
              // Open the dialog and wait for the result
              var result = await showDialog<bool>(
                context: context,
                builder: (context) => AddSubCategoryDialog(
                  subCategory: SubCategory(mainCategory: widget.mainCatName),
                ),
              );

              // If a subcategory is added, refresh the list
              if (result == true) {
                // _refreshCategories();
              }
            },
            child: const Text("Add Subcategory"),
          ),
        ),
      ],
    );
  }
}

class SingleSubCategoryWidget extends StatefulWidget {
  final CategoryData subCategory;
  final bool isExpanded;
  final VoidCallback onExpandToggle;
  const SingleSubCategoryWidget(this.subCategory,
      {super.key, required this.isExpanded, required this.onExpandToggle});

  @override
  State<SingleSubCategoryWidget> createState() =>
      _SingleSubCategoryWidgetState();
}

class _SingleSubCategoryWidgetState extends State<SingleSubCategoryWidget> {
  bool subcategoryClicked = false;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      child: Column(
        children: [
          InkWell(
            // onTap: () => setState(() {
            //   subcategoryClicked = !subcategoryClicked;
            // }),
            onTap: widget.onExpandToggle,
            child: Container(
              alignment: Alignment.center,
              height: 40,
              width: SizeConfig.screenWidth,
              // padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                  boxShadow: subcategoryClicked
                      ? null
                      : [
                          BoxShadow(
                            color: black.withOpacity(0.1),
                            offset: const Offset(1, 8),
                            blurRadius: 10,
                            spreadRadius: 0.8,
                          )
                        ],
                  color: kPrimaryColor,
                  borderRadius: BorderRadius.circular(10)),
              child: Row(
                children: [
                  const Gap(10),
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: CustomeText(
                        // text: "Oil",
                        text: widget.subCategory.categoryName ?? "",
                        color: white,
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
                        builder: (context) => AddSubCategoryDialog(
                          subCategory: SubCategory(
                              mainCategory:
                                  widget.subCategory.mainCategoryId ?? '',
                              name: widget.subCategory.categoryName ?? '',
                              id: widget.subCategory.id.toString()),
                        ),
                      );
                    },
                    child: const Icon(Icons.edit, color: white),
                  ),
                  const Gap(10),
                  InkWell(
                    onTap: () {
                      showDeleteDialog(
                        context: context,
                        title: "Delete Subcategory?",
                        subtitle:
                            "Are you sure you want to delete subcategory? All Products and Brand under this Subcategory will be deleted!",
                        onYesPressed: () async {
                          context
                              .read<CategoryCubit>()
                              .delete(widget.subCategory.id.toString());
                        },
                      );
                    },
                    child: const Icon(Icons.delete, color: white),
                  ),
                  const Gap(10)
                ],
              ),
            ),
          ),
          if (widget.isExpanded) ...[
            const Gap(10),
            BrandListWidget(
              subcategory: widget.subCategory,
              key: UniqueKey(),
            ),
            const Gap(10),
            BlocListener<BrandCubit, BrandState>(
              listener: (context, state) {
                if (state is AddBrandLoading) {
                  showDialog(
                      context: context,
                      useSafeArea: true,
                      barrierDismissible: false,
                      builder: (_) => const LoadingWidget());
                } else if (state is AddBrandLoaded) {
                  Navigator.pop(context);
                  if (state.addBrandModel.success!) {
                    context.read<CategoryCubit>().updatedList(
                        widget.subCategory.mainCategoryId.toString());
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text(state.addBrandModel.message.toString())));
                  }
                } else if (state is AddBrandError) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content:
                          Text('Something went wrong. Please try again!')));
                } else if (state is UpdateBrandLoading) {
                  showDialog(
                      context: context,
                      useSafeArea: true,
                      barrierDismissible: false,
                      builder: (_) => const LoadingWidget());
                } else if (state is UpdateBrandLoaded) {
                  Navigator.pop(context);
                  if (state.updateBrandModel.success == true) {
                    context.read<CategoryCubit>().updatedList(
                        widget.subCategory.mainCategoryId.toString());
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content:
                            Text(state.updateBrandModel.message.toString())));
                  }
                } else if (state is UpdateBrandError) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content:
                          Text('Something went wrong. Please try again!')));
                } else if (state is DeleteBrandLoading) {
                  // Navigator.pop(context);
                  showDialog(
                      context: context,
                      useSafeArea: true,
                      barrierDismissible: false,
                      builder: (_) => const LoadingWidget());
                } else if (state is DeleteBrandLoaded) {
                  Navigator.pop(context);
                  if (state.deleteBrandModel.success!) {
                    context.read<CategoryCubit>().updatedList(
                        widget.subCategory.mainCategoryId.toString());
                  }
                } else if (state is DeleteBrandError) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content:
                          Text('Something went wrong. Please try again!')));
                } else if (state is AddProductLoading) {
                  showDialog(
                      context: context,
                      useSafeArea: true,
                      barrierDismissible: false,
                      builder: (_) => const LoadingWidget());
                } else if (state is AddProductLoaded) {
                  Navigator.pop(context);
                  if (state.addProductModel.success == true) {
                    context.read<CategoryCubit>().updatedList(
                        widget.subCategory.mainCategoryId.toString());
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content:
                            Text(state.addProductModel.message.toString())));
                  }
                } else if (state is AddBrandError) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content:
                          Text('Something went wrong. Please try again!')));
                } else if (state is DeleteProductLoading) {
                  showLoadingWidget(context);
                } else if (state is DeleteProductLoaded) {
                  Navigator.pop(context);
                  if (state.productDeleteModel.success == true) {
                    context.read<CategoryCubit>().updatedList(
                        widget.subCategory.mainCategoryId.toString());
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content:
                            Text(state.productDeleteModel.message.toString())));
                  }
                } else if (state is DeleteProductError) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content:
                          Text('Something went wrong. Please try again!')));
                } else if (state is UpdateProductLoading) {
                  showDialog(
                      context: context,
                      useSafeArea: true,
                      barrierDismissible: false,
                      builder: (_) => const LoadingWidget());
                } else if (state is UpdateProductLoaded) {
                  Navigator.pop(context);
                  if (state.updateProductModel.success == true) {
                    context.read<CategoryCubit>().updatedList(
                        widget.subCategory.mainCategoryId.toString());
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content:
                            Text(state.updateProductModel.message.toString())));
                  }
                } else if (state is UpdateBrandError) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content:
                          Text('Something went wrong. Please try again!')));
                }
              },
              child: OutlinedButton(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) => AddBrandDialog(
                        brand: WithBrands(
                          categoryId: widget.subCategory.id,
                        ),
                        mainCategory: widget.subCategory.mainCategory!),
                  );
                },
                child: const Text("Add Brand"),
              ),
            ),
          ]
          // InkWell(
          //   onTap: () => setState(() {
          //     subcategoryClicked = !subcategoryClicked;
          //   }),
          //   child: Container(
          //     alignment: Alignment.center,
          //     height: 40,
          //     width: SizeConfig.screenWidth,
          //     // padding: const EdgeInsets.all(10),
          //     decoration: BoxDecoration(
          //         boxShadow: subcategoryClicked
          //             ? null
          //             : [
          //                 BoxShadow(
          //                   color: black.withOpacity(0.1),
          //                   offset: const Offset(1, 8),
          //                   blurRadius: 10,
          //                   spreadRadius: 0.8,
          //                 )
          //               ],
          //         color: kPrimaryColor,
          //         borderRadius: BorderRadius.circular(10)),
          //     child: Row(
          //       children: [
          //         const Gap(10),
          //         Expanded(
          //           child: SingleChildScrollView(
          //             scrollDirection: Axis.horizontal,
          //             child: CustomeText(
          //               // text: "Oil",
          //               text: widget.subCategory.categoryName ?? "",
          //               color: white,
          //               fontSize: 18,
          //               fontWeight: FontWeight.w700,
          //               textAlign: TextAlign.center,
          //             ),
          //           ),
          //         ),
          //         const Gap(10),
          //         InkWell(
          //           onTap: () {
          //             // showDialog(
          //             //   context: context,
          //             //   builder: (context) => AddSubCategoryDialog(
          //             //     subCategory: widget.subCategory,
          //             //   ),
          //             // );
          //           },
          //           child: const Icon(Icons.edit, color: white),
          //         ),
          //         const Gap(10),
          //         InkWell(
          //           onTap: () {
          //             // showDeleteDialog(
          //             //   context: context,
          //             //   title: "Delete Subcategory?",
          //             //   subtitle:
          //             //       "Are you sure you want to delete subcategory? All Products and Brand under this Subcategory will be deleted!",
          //             //   onYesPressed: () async {
          //             //     await FirebaseFirestore.instance
          //             //         .collection("products")
          //             //         .where("sub_category_name",
          //             //             isEqualTo: widget.subCategory.ref)
          //             //         .get()
          //             //         .then((value) async {
          //             //       for (var doc in value.docs) {
          //             //         final prod = Product.fromMap(doc.data());
          //             //         prod.brandRef.delete();
          //             //         await doc.reference.delete();
          //             //       }

          //             //       widget.subCategory.ref.delete();
          //             //     });

          //             //     FirebaseFirestore.instance
          //             //         .collection("brands")
          //             //         .where("subCategory",
          //             //             isEqualTo: widget.subCategory.ref)
          //             //         .get()
          //             //         .then((value) async {
          //             //       for (var doc in value.docs) {
          //             //         await doc.reference.delete();
          //             //       }
          //             //       widget.subCategory.ref.delete();
          //             //     });
          //             //   },
          //             // );
          //           },
          //           child: const Icon(Icons.delete, color: white),
          //         ),
          //         const Gap(10)
          //       ],
          //     ),
          //   ),
          // ),
          // if (subcategoryClicked) ...[
          //   const Gap(10),
          //   // BrandListWidget(
          //   //   subcategory: widget.subCategory,
          //   //   key: UniqueKey(),
          //   // ),
          //   const Gap(10),
          //   OutlinedButton(
          //     onPressed: () {
          //       // showDialog(
          //       //   context: context,
          //       //   builder: (context) => AddBrandDialog(
          //       //       brand: Brand(subCategory: widget.subCategory.ref)),
          //       // );
          //     },
          //     child: const Text("Add Brand"),
          //   ),
          // ]
        ],
      ),
    );
  }
}

class BrandListWidget extends StatefulWidget {
  const BrandListWidget({
    super.key,
    required this.subcategory,
  });

  final CategoryData subcategory;

  @override
  State<BrandListWidget> createState() => _BrandListWidgetState();
}

class _BrandListWidgetState extends State<BrandListWidget> {
  final Map<String, bool> expandedSubcategories = {};
  @override
  Widget build(BuildContext context) {
    return widget.subcategory.withBrands != null
        ? Column(
            mainAxisSize: MainAxisSize.min,
            children: (widget.subcategory.withBrands!
                  ..sort((a, b) => a.brand!.compareTo(b.brand!)))
                .map((e) => BrandsWidget(
                      brand: e,
                      isExpanded:
                          expandedSubcategories[e.id.toString()] ?? false,
                      onExpandToggle: () {
                        setState(() {
                          expandedSubcategories[e.id.toString()] =
                              !(expandedSubcategories[e.id.toString()] ??
                                  false);
                        });
                      },
                      onProductAdded: () {
                        expandedSubcategories[e.id.toString()] = true;
                      },
                      mainCategory: widget.subcategory.mainCategory!,
                    ))
                .toList(),
          )
        : const Center(
            child: Text("No Data Found"),
          );
  }
}

class AddSubCategoryDialog extends StatefulWidget {
  final SubCategory subCategory;
  const AddSubCategoryDialog({super.key, required this.subCategory});

  @override
  State<AddSubCategoryDialog> createState() => _AddSubCategoryDialogState();
}

class _AddSubCategoryDialogState extends State<AddSubCategoryDialog> {
  final _controller = TextEditingController();

  @override
  void initState() {
    _controller.text = widget.subCategory.name ?? "";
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
              widget.subCategory.name != null
                  ? "Edit Product Type"
                  : "Add Product Type",
              style: context.titleLarge,
            ),
            const Gap(10),
            TextField(
              maxLength: 30,
              controller: _controller,
              decoration: const InputDecoration(hintText: "Product Type"),
            ),
            const Gap(10),
            SizedBox(
              width: 300,
              child: Row(
                children: [
                  Expanded(
                      child: OutlinedButton(
                          onPressed: () {
                            FocusScope.of(context)
                                .unfocus(); // Ensure keyboard is hidden
                            Navigator.of(context).pop(); // Close the dialog
                          },
                          child: const Text("Cancel"))),
                  const Gap(10),
                  Expanded(
                    child: BlocListener<CategoryCubit, CategoryState>(
                      listener: (context, state) {
                        if (state is AddCategoryLoaded) {
                          Navigator.pop(context);
                          if (state.questionCategoryModel.success == true) {
                            // Fluttertoast.showToast(
                            //     msg: state.questionCategoryModel.message
                            //         .toString());
                            context
                                .read<CategoryCubit>()
                                .updatedList(widget.subCategory.mainCategory);
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                content: Text(state
                                    .questionCategoryModel.message
                                    .toString())));
                          }
                        } else if (state is AddCategoryError) {
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                              content: Text(
                                  'Something went wrong!. Please try again!')));
                        } else if (state is UpdateCategoryLoaded) {
                          Navigator.pop(context);
                          if (state.updateModel.success == true) {
                            context
                                .read<CategoryCubit>()
                                .updatedList(widget.subCategory.mainCategory);
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                content: Text(
                                    state.updateModel.message.toString())));
                          }
                        } else if (state is UpdateCategoryError) {
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                              content: Text(
                                  'Something went wrong!. Please try again!')));
                        }
                      },
                      child: OutlinedButton(
                        onPressed: () {
                          if (_controller.text.trim().isNotEmpty) {
                            print(widget.subCategory.mainCategory);
                            final sub = widget.subCategory.copyWith(
                              name: _controller.text,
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
                          foregroundColor:
                              const MaterialStatePropertyAll(white),
                        ),
                        child: Text(
                            widget.subCategory.name != null ? "Update" : "Add"),
                      ),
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
    if (widget.subCategory.name != null) {
      context.read<CategoryCubit>().update(subcat.id, {
        'category_name': subcat.name,
        'main_category_id': subcat.mainCategory
      });
    } else {
      context.read<CategoryCubit>().add({
        'category_name': subcat.name,
        'main_category_id': subcat.mainCategory
      });
    }
  }
}

class AddBrandDialog extends StatefulWidget {
  final WithBrands brand;
  final MainCategory mainCategory;
  const AddBrandDialog(
      {super.key, required this.brand, required this.mainCategory});

  @override
  State<AddBrandDialog> createState() => _AddBrandDialogState();
}

class _AddBrandDialogState extends State<AddBrandDialog> {
  final _controller = TextEditingController();

  @override
  void initState() {
    _controller.text = widget.brand.brand ?? "";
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
              widget.brand.brand != null ? "Edit Brand" : "Add Brand",
              style: context.titleLarge,
            ),
            const Gap(10),
            TextField(
              maxLength: 30,
              controller: _controller,
              decoration: const InputDecoration(hintText: "Brand Name"),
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
                          if (widget.brand.brand != null) {
                            Navigator.pop(context);
                            context
                                .read<BrandCubit>()
                                .update(widget.brand.id.toString(), {
                              'brand': _controller.text,
                              'category_id': widget.brand.categoryId.toString(),
                              'main_category_id':
                                  widget.mainCategory.id.toString()
                            });
                          } else {
                            _addBrand(WithBrands(
                                categoryId: widget.brand.categoryId,
                                brand: _controller.text));
                          }
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Error! Add  Brands Name!"),
                            ),
                          );
                        }
                      },
                      style: OutlinedButton.styleFrom().copyWith(
                        backgroundColor:
                            const MaterialStatePropertyAll(kPrimaryColor),
                        foregroundColor: const MaterialStatePropertyAll(white),
                      ),
                      child:
                          Text(widget.brand.brand != null ? "Update" : "Add"),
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

  Future<void> _addBrand(WithBrands brand) async {
    Navigator.pop(context);

    context.read<BrandCubit>().add({
      'brand': brand.brand,
      'category_id': brand.categoryId.toString(),
      'main_category_id': widget.mainCategory.id.toString()
    });
  }
}

class BrandsWidget extends StatefulWidget {
  final WithBrands brand;
  final bool isExpanded;
  final VoidCallback onExpandToggle;
  final VoidCallback onProductAdded;
  final MainCategory mainCategory;
  const BrandsWidget(
      {super.key,
      required this.brand,
      required this.isExpanded,
      required this.onExpandToggle,
      required this.onProductAdded,
      required this.mainCategory});

  @override
  State<BrandsWidget> createState() => _BrandsWidgetState();
}

class _BrandsWidgetState extends State<BrandsWidget> {
  bool product = false;
  int? id;
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            // onTap: () => setState(() {
            //   product = !product;
            // }),

            onTap: widget.onExpandToggle,
            // onTap: () =>
            //     context.read<BrandCubit>().expand(widget.brand.id!, !product),
            child: Container(
              alignment: Alignment.center,
              width: SizeConfig.screenWidth * 0.85,
              height: 35,
              margin: const EdgeInsets.symmetric(vertical: 3),
              decoration: BoxDecoration(
                boxShadow: widget.isExpanded
                    ? null
                    : [
                        BoxShadow(
                          color: black.withOpacity(0.1),
                          offset: const Offset(1, 8),
                          blurRadius: 10,
                          spreadRadius: 0.8,
                        )
                      ],
                color: brandColor,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: kPrimaryColor, width: 1),
              ),
              child: Row(
                children: [
                  const Gap(10),
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: CustomeText(
                        text: widget.brand.brand ?? "",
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
                        builder: (context) => AddBrandDialog(
                          brand: widget.brand,
                          mainCategory: widget.mainCategory,
                        ),
                      );
                    },
                    child: const Icon(
                      Icons.edit,
                      color: kPrimaryColor,
                      size: 18,
                    ),
                  ),
                  const Gap(10),
                  InkWell(
                    onTap: () {
                      showDeleteDialog(
                        context: context,
                        title: "Delete Brand?",
                        subtitle:
                            "Are you sure you want to delete subcategory? All Products  under this Brand will be deleted!",
                        onYesPressed: () async {
                          context
                              .read<BrandCubit>()
                              .delete(widget.brand.id.toString());
                        },
                      );
                    },
                    child: const Icon(
                      Icons.delete,
                      color: kPrimaryColor,
                      size: 18,
                    ),
                  ),
                  const Gap(10)
                ],
              ),
            ),
          ),
          // BlocConsumer<BrandCubit, BrandState>(
          //   listener: (context, state) {
          //     log(state.toString());
          //     if (state is ExpandProduct) {
          //       id = state.index;
          //       product = state.expand;
          //       log(id.toString());
          //       log(product.toString());
          //     }
          //   },
          //   builder: (context, state) {
          //     if (product) {
          //       return SizedBox(
          //         height: 150,
          //         child: ListView(
          //           scrollDirection: Axis.horizontal,
          //           children: [
          //             InkWell(
          //               onTap: () {
          //                 showDialog(
          //                   context: context,
          //                   builder: (context) => AddProductDialogWidget(
          //                     withBrands: widget.brand,
          //                     onSuccess: () {
          //                       // Call the callback to notify the parent
          //                       widget.onProductAdded();
          //                     },
          //                   ),
          //                 );
          //               },
          //               child: Card(
          //                 child: Padding(
          //                   padding: const EdgeInsets.symmetric(horizontal: 10),
          //                   child: Column(
          //                     mainAxisAlignment: MainAxisAlignment.center,
          //                     children: const [
          //                       Icon(Icons.add),
          //                       Gap(10),
          //                       Text("Add Product")
          //                     ],
          //                   ),
          //                 ),
          //               ),
          //             ),

          //             if (widget.brand.withProducts != null)
          //               ...widget.brand.withProducts!.reversed
          //                   .map((e) => ProductCard(
          //                         e,
          //                         key: UniqueKey(),
          //                         withBrands: widget.brand,
          //                         onSuccess: () {
          //                           // Call the callback to notify the parent
          //                           widget.onProductAdded();
          //                         },
          //                       ))
          //                   .toList()

          //             // ...widget.brand.withProducts.reversed
          //             //     .map((e) => ProductCard(e, key: UniqueKey()))
          //             //     .toList()
          //           ],
          //         ),
          //       );
          //     }
          //     return const SizedBox();
          //   },
          // ),
          if (widget.isExpanded)
            ListView(
              // scrollDirection: Axis.horizontal,
              //   padding: const EdgeInsets.symmetric(horizontal: 15),
              shrinkWrap: true,
              children: [
                if (widget.brand.withProducts != null)
                  ...widget.brand.withProducts!.reversed
                      .map((e) => ProductCard(
                            e,
                            key: UniqueKey(),
                            withBrands: widget.brand,
                            mainCategory: widget.mainCategory,
                            onSuccess: () {
                              // Call the callback to notify the parent
                              widget.onProductAdded();
                            },
                          ))
                      .toList(),
                const Gap(10),
                OutlinedButton(
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (context) => AddProductDialogWidget(
                        withBrands: widget.brand,
                        mainCategory: widget.mainCategory,
                        onSuccess: () {
                          // Call the callback to notify the parent
                          widget.onProductAdded();
                        },
                      ),
                    );
                  },
                  child: const Text("Add Product"),
                ),
                // ...widget.brand.withProducts.reversed
                //     .map((e) => ProductCard(e, key: UniqueKey()))
                //     .toList()
              ],
            ),
        ],
      ),
    );
  }
}

class AddProductDialogWidget extends StatefulWidget {
  final WithProducts? product;
  final WithBrands withBrands;
  final VoidCallback onSuccess;
  final MainCategory mainCategory;
  const AddProductDialogWidget(
      {super.key,
      this.product,
      required this.withBrands,
      required this.onSuccess,
      required this.mainCategory});

  @override
  State<AddProductDialogWidget> createState() => _AddProductDialogWidgetState();
}

class _AddProductDialogWidgetState extends State<AddProductDialogWidget> {
  var productController = TextEditingController();
  File? file;
  WithProducts? product;

  @override
  void initState() {
    if (widget.product != null) {
      product = widget.product!;
      productController.text = product?.desc ?? '';
    }

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.8, // Set max height
          minWidth: MediaQuery.of(context).size.width * 0.8, // Set min width
        ),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text("  ${widget.product != null ? "Edit" : "Add"} Product"),
                const Gap(20),
                TextField(
                  maxLength: 30,
                  controller: productController,
                  decoration:
                      const InputDecoration(label: Text("Product Name")),
                ),
                const Gap(10),
                OutlinedButton(
                  onPressed: widget.product != null ? update : _addProduct,
                  child: Text(widget.product != null ? "Update" : "Save"),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  update() {
    if (productController.text.trim().isEmpty) {
      Fluttertoast.showToast(msg: "Add Product Name");
    } else {
      context.read<BrandCubit>().updateProduct(
          widget.product!.id.toString(),
          widget.product!.categoryId.toString(),
          widget.product!.brandIDs.toString(),
          file,
          productController.text,
          widget.mainCategory.id.toString());
      Navigator.pop(context);
    }
  }

  void _addProduct() async {
    if (productController.text.trim().isEmpty) {
      Fluttertoast.showToast(msg: "Add Product Name");
      return;
    } else {
      context.read<BrandCubit>().addProduct(
          widget.withBrands.categoryId.toString(),
          widget.withBrands.id.toString(),
          file,
          productController.text,
          widget.mainCategory.id.toString());
      widget.onSuccess();
      Navigator.pop(context);
    }
    // var productImageUrl = product.image ?? defualtNoImage;
    // showLoadingDialog(context: context);
    // if (file != null) {
    //   try {
    //     final imageName = DateTime.now().millisecondsSinceEpoch.toString();
    //     final storageRef =
    //         FirebaseStorage.instance.ref().child('images/$imageName.jpg');
    //     final uploadTask = storageRef.putFile(file!);
    //     final snapshot = await uploadTask.whenComplete(() {});

    //     // Get the download URL of the uploaded image
    //     final downloadUrl = await snapshot.ref.getDownloadURL();
    //     productImageUrl = downloadUrl;
    //   } catch (e) {
    //     Fluttertoast.showToast(msg: "Failed to Upload Image! Try Again!");
    //     hideLoadingDialog(context: context);
    //     return;
    //   }
    // }
    // if (mounted) hideLoadingDialog(context: context);
    // if (mounted) Navigator.pop(context);
  }
}

class ProductCard extends StatelessWidget {
  final WithProducts product;
  final WithBrands withBrands;
  final VoidCallback onSuccess;
  final MainCategory mainCategory;
  const ProductCard(this.product,
      {super.key,
      required this.withBrands,
      required this.onSuccess,
      required this.mainCategory});

  @override
  Widget build(BuildContext context) {
    // return InkWell(
    //   onTap: () async {
    //     showDialog(
    //       context: context,
    //       builder: (context) => AddProductDialogWidget(
    //         product: product,
    //         withBrands: withBrands,
    //         onSuccess: onSuccess,
    //         mainCategory: mainCategory,
    //       ),
    //     );
    //   },
    //   child: Container(
    //     margin: const EdgeInsets.all(4),
    //     width: 120,
    //     decoration: BoxDecoration(
    //       color: white,
    //       borderRadius: BorderRadius.circular(4),
    //       boxShadow: [
    //         BoxShadow(
    //           color: black.withOpacity(0.1),
    //           offset: const Offset(1, 1),
    //           blurRadius: 2,
    //           spreadRadius: 0.8,
    //         )
    //       ],
    //     ),
    //     child: Stack(
    //       children: [
    //         Padding(
    //           padding: const EdgeInsets.all(4.0),
    //           child: Column(
    //             mainAxisAlignment: MainAxisAlignment.center,
    //             children: [
    //               Row(
    //                 mainAxisAlignment: MainAxisAlignment.center,
    //                 children: [
    //                   const Gap(10),
    //                   Expanded(
    //                     child: SingleChildScrollView(
    //                       scrollDirection: Axis.horizontal,
    //                       child: CustomeText(
    //                         text: product.desc ?? '',
    //                         color: kPrimaryColor,
    //                         fontWeight: FontWeight.w700,
    //                         textAlign: TextAlign.center,
    //                       ),
    //                     ),
    //                   ),
    //                   const Gap(10),
    //                 ],
    //               ),
    //               const Gap(3),
    //             ],
    //           ),
    //         ),
    //         Positioned(
    //           right: 2,
    //           top: 2,
    //           child: InkWell(
    //             onTap: () => showDeleteDialog(
    //               context: context,
    //               title: "Delete Product!",
    //               subtitle: "Are you sure you want to delete Product?",
    //               onYesPressed: () {
    //                 context
    //                     .read<BrandCubit>()
    //                     .deleteProduct(product.id.toString());
    //               },
    //             ),
    //             child: const CircleAvatar(
    //               radius: 10,
    //               child: Icon(
    //                 Icons.close,
    //                 color: white,
    //                 size: 12,
    //               ),
    //             ),
    //           ),
    //         )
    //       ],
    //     ),
    //   ),
    // );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.symmetric(vertical: 3),
            alignment: Alignment.center,
            width: SizeConfig.screenWidth * 0.85,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              color: white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: kPrimaryColor, width: 1),
              boxShadow: [
                BoxShadow(
                  color: black.withOpacity(0.1),
                  offset: const Offset(1, 8),
                  blurRadius: 10,
                  spreadRadius: 0.8,
                )
              ],
            ),
            child: Row(
              children: [
                Expanded(
                    child: CustomeText(
                  text: product.desc ?? '',
                  color: black,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                )),
                const Gap(10),
                InkWell(
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (context) => AddProductDialogWidget(
                        product: product,
                        withBrands: withBrands,
                        onSuccess: onSuccess,
                        mainCategory: mainCategory,
                      ),
                    );
                  },
                  child: const Icon(
                    Icons.edit,
                    color: kPrimaryColor,
                    size: 18,
                  ),
                ),
                const Gap(10),
                InkWell(
                  onTap: () {
                    onTap:
                    () => showDeleteDialog(
                          context: context,
                          title: "Delete Product!",
                          subtitle: "Are you sure you want to delete Product?",
                          onYesPressed: () {
                            context
                                .read<BrandCubit>()
                                .deleteProduct(product.id.toString());
                          },
                        );
                  },
                  child: const Icon(
                    Icons.delete,
                    color: kPrimaryColor,
                    size: 18,
                  ),
                ),
                const Gap(10)
              ],
            ),
          )
        ],
      ),
    );
  }
}

void showDeleteDialog({
  required BuildContext context,
  required String title,
  required String subtitle,
  required void Function() onYesPressed,
}) {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: Text(title),
        content: Text(subtitle),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text('No'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              onYesPressed();
            },
            child: const Text('Yes'),
          ),
        ],
      );
    },
  );
}
