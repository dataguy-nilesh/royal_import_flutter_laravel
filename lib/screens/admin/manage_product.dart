import 'package:app/cubit/category/category-state.dart';
import 'package:app/cubit/category/categry-cubit.dart';
import 'package:app/cubit/main_category.dart/category-state.dart';
import 'package:app/cubit/main_category.dart/categry-cubit.dart';
import 'package:app/models/category-list.dart';
import 'package:app/models/main_category_list.dart';
import 'package:app/models/product.dart';
import 'package:app/repository/main_category.dart';
import 'package:app/screens/admin/add_category_type.dart';
import 'package:app/screens/admin/manage_sub_category.dart';
import 'package:app/theme/theme_colors.dart';
import 'package:app/widgets/loading.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:gap/gap.dart';

class ManageProductScreen extends StatefulWidget {
  const ManageProductScreen({super.key});

  @override
  State<ManageProductScreen> createState() => _ManageProductScreenState();
}

class _ManageProductScreenState extends State<ManageProductScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  var selectedIndex = 0;
  List<MainCategoryData> categories = [];

  @override
  void initState() {
    getMainCategories();
    super.initState();
  }

  getMainCategories() async {
    MainCategoryListModel mainCategoryListModel =
        await MainCategoryAPI().list();
    if (mainCategoryListModel.success == true) {
      categories = mainCategoryListModel.data!;
      _tabController = TabController(length: categories.length, vsync: this);
      // _tabController.addListener(() {
      //   print("=====> ${_tabController.length}");

      //   context.read<CategoryCubit>().selectTabIndex(_tabController.index);
      // });
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Manage Product"),
        actions: [
          InkWell(
              onTap: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const CategoryTypeScreen()),
                );
              },
              child: const Icon(Icons.add))
        ],
        // actions: [
        //   InkWell(
        //       onTap: () async {
        //         Navigator.pushReplacement(
        //           context,
        //           MaterialPageRoute(builder: (_) => const CategoryTypeScreen()),
        //         );
        //       },
        //       child: const Icon(Icons.add)),
        //   SizedBox(
        //     width: MediaQuery.of(context).size.width * .04,
        //   )
        // ],
      ),
      body: Column(
        children: [
          const Gap(10),
          categories.isEmpty
              ? const SizedBox()
              : BlocConsumer<MainCategoryCubit, MainCategoryState>(
                  listener: (context, state) {
                  if (state is SelectedTabIndex) {
                    selectedIndex = state.idx;
                  }
                }, builder: (context, state) {
                  return TabBar(
                    isScrollable: true,
                    controller: _tabController,
                    onTap: (index) {
                      context.read<MainCategoryCubit>().selectTabIndex(index);
                    },
                    indicator: BoxDecoration(
                      color: kPrimaryColor,
                      borderRadius: BorderRadius.circular(25),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 10,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    tabs: (categories
                          ..sort((a, b) => a.position!.compareTo(b.position!)))
                        .where((category) => category.position != null)
                        .map((category) {
                      int index = categories.indexOf(category);
                      bool isSelected = selectedIndex == index;
                      return
                          //  Tab(
                          //   child: Container(
                          //     height: 35,
                          //     padding: const EdgeInsets.symmetric(horizontal: 30),
                          //     margin: const EdgeInsets.symmetric(horizontal: 4),
                          //     alignment: Alignment.center,
                          //     decoration: BoxDecoration(
                          //       color:
                          //           selectedIndex == index ? kPrimaryColor : grey,
                          //       borderRadius: BorderRadius.circular(10),
                          //     ),
                          //     child: Text(
                          //       category.mainCategoryName!,
                          //       style: TextStyle(
                          //         fontSize: 18,
                          //         fontWeight: FontWeight.w500,
                          //         color: selectedIndex == index
                          //             ? Colors.white
                          //             : Colors.black,
                          //       ),
                          //     ),
                          //   ),
                          // );
                          Tab(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 30, vertical: 10),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? kPrimaryColor
                                : grey, // Background for selected/unselected
                            borderRadius: BorderRadius.circular(25),
                          ),
                          child: Text(
                            category.mainCategoryName!,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w500,
                              color:
                                  selectedIndex == categories.indexOf(category)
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
                      children: (categories
                            ..sort(
                                (a, b) => a.position!.compareTo(b.position!)))
                          .where((category) => category.position != null)
                          .map((e) => ProductScreen(
                                key: UniqueKey(),
                                mainCategoryData: e,
                              ))
                          .toList())),
          const Gap(10),
        ],
      ),
    );
  }
}

class ProductScreen extends StatefulWidget {
  MainCategoryData mainCategoryData;
  ProductScreen({super.key, required this.mainCategoryData});

  @override
  State<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen> {
  List<CategoryData> list = [];
  final Map<String, bool> expandedSubcategories = {};
  @override
  void initState() {
    context.read<CategoryCubit>().list(widget.mainCategoryData.id.toString());
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: widget.key,
      child: Column(
        children: [
          Expanded(
            child: BlocConsumer<CategoryCubit, CategoryState>(
              listener: (context, state) {
                if (state is CategoryLoaded) {
                  if (state.categoryListModel.success!) {
                    list = state.categoryListModel.data!
                      ..sort((a, b) => a.id!.compareTo(b.id!));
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
                    context
                        .read<CategoryCubit>()
                        .updatedList(widget.mainCategoryData.id.toString());
                  }
                } else if (state is UpdateCategoryListLoaded) {
                  list = state.categoryListModel.data!
                    ..sort((a, b) => a.id!.compareTo(b.id!));
                }
              },
              builder: (context, state) {
                if (state is CategoryLoading) {
                  return const LoadingWidget();
                }
                return list.isEmpty
                    ? const Center(
                        child: Text("No Data Found"),
                      )
                    : ListView.builder(
                        itemCount: list.length,
                        itemBuilder: (context, index) =>
                            SingleSubCategoryWidget(
                          list[index],
                          key: UniqueKey(),
                          isExpanded: expandedSubcategories[
                                  list[index].id.toString()] ??
                              false,
                          onExpandToggle: () {
                            setState(() {
                              expandedSubcategories[list[index].id.toString()] =
                                  !(expandedSubcategories[
                                          list[index].id.toString()] ??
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
                    subCategory: SubCategory(
                        mainCategory: widget.mainCategoryData.id.toString()),
                  ),
                );
              },
              child: const Text("Add Product Type"),
            ),
          ),
        ],
      ),
    );
  }
}
