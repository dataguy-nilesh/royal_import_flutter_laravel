import 'dart:developer';

import 'package:app/cubit/cart/cart-cubit.dart';
import 'package:app/cubit/cart/cart-state.dart';
import 'package:app/cubit/category/category-state.dart';
import 'package:app/cubit/category/categry-cubit.dart';
import 'package:app/cubit/main_category.dart/category-state.dart';
import 'package:app/cubit/main_category.dart/categry-cubit.dart';
import 'package:app/models/category-list.dart';
import 'package:app/models/main_category_list.dart';
import 'package:app/models/product.dart';
import 'package:app/repository/main_category.dart';
import 'package:app/screens/add_update_order_screen.dart';
import 'package:app/screens/drawer_menu.dart';
import 'package:app/widgets/loading.dart';
import 'package:app/widgets/title_widget.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:gap/gap.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../constants/image.dart';
import '../constants/size_config.dart';
import '../theme/theme_colors.dart';
import '../utils/session_manager.dart';

// class ProductsListScreen extends StatefulWidget {
//   final bool isSave;
//   const ProductsListScreen({super.key, this.isSave = false});

//   @override
//   State<ProductsListScreen> createState() => _ProductsListScreenState();
// }

// class _ProductsListScreenState extends State<ProductsListScreen>
//     with SingleTickerProviderStateMixin {
//   List<MainCategoryData> categories = [];
//   late TabController _tabController;

//   @override
//   void initState() {
//     // context.read<MainCategoryCubit>().list();

//     getMainCategories();
//     super.initState();
//   }

//   // getCategories(List<MainCategoryData> data) async {
//   //   _tabController = TabController(length: data.length, vsync: this);
//   //   _tabController.addListener(() {
//   //     context.read<CategoryCubit>().selectTabIndex(_tabController.index);
//   //   });
//   // }

//   getMainCategories() async {
//     MainCategoryListModel mainCategoryListModel =
//         await MainCategoryAPI().list();
//     if (mainCategoryListModel.success == true) {
//       categories = mainCategoryListModel.data!;
//       _tabController = TabController(length: categories.length, vsync: this);
//       // _tabController.addListener(() {
//       //   print("=====> ${_tabController.length}");

//       //   context.read<CategoryCubit>().selectTabIndex(_tabController.index);
//       // });
//       setState(() {});
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       drawer: const RestaurantDrawer(),
//       appBar: AppBar(
//         title: const Text('All Products'),
//         actions: [
//           InkWell(
//               onTap: () => Navigator.push(
//                     context,
//                     MaterialPageRoute(
//                       builder: (context) => const AddUpdateOrderScreen(),
//                     ),
//                   ),
//               child: const Icon(Icons.shopping_cart)),
//           SizedBox(
//             width: MediaQuery.of(context).size.width * .04,
//           )
//         ],
//       ),
//       floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
//       // body: BlocConsumer<MainCategoryCubit, MainCategoryState>(
//       //     listener: (context, state) {
//       //   if (state is MainCategoryLoaded) {
//       //     if (state.mainCategoryListModel.success == true) {
//       //       categories = state.mainCategoryListModel.data!;
//       //       //getCategories(categories);
//       //     }
//       //   }
//       // }, builder: (context, state) {
//       //   if (state is MainCategoryLoading) {
//       //     return const LoadingWidget();
//       //   }
//       //   return CenterHighlightTabsWidget(
//       //     tabList: categories,
//       //   );
//       // }),

//       body: categories.isEmpty
//           ? const LoadingWidget()
//           : CenterHighlightTabsWidget(
//               tabList: categories,
//             ),
//     );
//   }
// }

class ProductsListScreen extends StatefulWidget {
  const ProductsListScreen({super.key});

  @override
  State<ProductsListScreen> createState() => _ProductsListScreenState();
}

class _ProductsListScreenState extends State<ProductsListScreen>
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
      drawer: const RestaurantDrawer(),
      appBar: AppBar(
        title: const Text('All Products'),
        // flexibleSpace: Container(
        //   decoration: const BoxDecoration(
        //     gradient: LinearGradient(
        //       colors: [kPrimaryColor, Colors.pinkAccent],
        //       begin: Alignment.topLeft,
        //       end: Alignment.bottomRight,
        //     ),
        //   ),
        // ),
        actions: [
          InkWell(
              onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const AddUpdateOrderScreen(),
                    ),
                  ),
              child: const Icon(Icons.shopping_cart)),
          SizedBox(
            width: MediaQuery.of(context).size.width * .04,
          )
        ],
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

                    // indicator: null,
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
                      // return Tab(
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

                      return Tab(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 30, vertical: 10),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? kPrimaryColor
                                : grey, // Background for selected/unselected
                            borderRadius: BorderRadius.circular(25),
                            // border: isSelected
                            //     ? null
                            //     : Border.all(
                            //         color: Colors
                            //             .grey, // Border for unselected tab
                            //         width: 1.5,
                            //       ),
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
                    controller: _tabController,
                    physics: const NeverScrollableScrollPhysics(),
                    children: (categories
                          ..sort((a, b) => a.position!.compareTo(b.position!)))
                        .where((category) => category.position != null)
                        .map((e) => SingleCategoryWidget(
                              key: UniqueKey(),
                              mainCatName: e.id.toString(),
                            ))
                        .toList(),
                  ),
                ),
          const Gap(10),
        ],
      ),
    );
  }
}

// class CenterHighlightTabsWidget extends StatefulWidget {
//   // final Map<String, List<NewsPost>>? highlights;
//   final List<MainCategoryData>? tabList;
//   const CenterHighlightTabsWidget({
//     super.key,
//     this.tabList,
//     // required this.highlights,
//   });

//   @override
//   State<CenterHighlightTabsWidget> createState() =>
//       _CenterHighlightTabsWidgetState();
// }

// class _CenterHighlightTabsWidgetState extends State<CenterHighlightTabsWidget>
//     with SingleTickerProviderStateMixin {
//   var selectedIndex = 0;

//   List<Product> products = [];
//   bool isLoading = true;
//   late TabController _tabController;
//   var tablist = <MainCategoryData>[];
//   final Map<String, List<SubCategory>> subCategories = {};

//   String searchTerm = "";

//   @override
//   void initState() {
//     tablist.addAll(widget.tabList ?? []);
//     _tabController = TabController(length: tablist.length, vsync: this);
//     // _tabController.addListener(() {
//     //   context.read<CategoryCubit>().selectTabIndex(_tabController.index);
//     // });

//     super.initState();
//   }

//   @override
//   void dispose() {
//     _tabController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Column(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           const Gap(20),
//           BlocConsumer<CategoryCubit, CategoryState>(
//               listener: (context, state) {
//             if (state is SelectTabIndex) {
//               selectedIndex = state.index;
//             }
//           }, builder: (context, state) {
//             return TabBar(
//               isScrollable: true,
//               controller: _tabController,
//               onTap: (index) {
//                 context.read<CategoryCubit>().selectTabIndex(index);
//               },

//               indicator: null, // Hide the indicator
//               tabs: (tablist
//                     ..sort((a, b) => a.position!.compareTo(b.position!)))
//                   .where((category) => category.position != null)
//                   .map((category) {
//                 int index = tablist.indexOf(category);
//                 return Tab(
//                   child: Container(
//                     height: 35,
//                     padding: const EdgeInsets.symmetric(horizontal: 30),
//                     margin: const EdgeInsets.symmetric(horizontal: 4),
//                     alignment: Alignment.center,
//                     decoration: BoxDecoration(
//                       color: selectedIndex == index ? kPrimaryColor : grey,
//                       borderRadius: BorderRadius.circular(10),
//                     ),
//                     child: Text(
//                       category.mainCategoryName ?? '',
//                       style: TextStyle(
//                         fontSize: 18,
//                         fontWeight: FontWeight.w500,
//                         color: selectedIndex == index
//                             ? Colors.white
//                             : Colors.black,
//                       ),
//                     ),
//                   ),
//                 );
//               }).toList(),
//               labelPadding: EdgeInsets.zero,
//               indicatorColor: Colors.transparent,

//               padding: EdgeInsets.zero,
//             );
//           }),
//           tablist.isEmpty
//               ? const SizedBox()
//               : Expanded(
//                   child: TabBarView(
//                     controller: _tabController,
//                     physics: const NeverScrollableScrollPhysics(),
//                     children: tablist
//                         .map((e) => SingleCategoryWidget(
//                               key: UniqueKey(),
//                               mainCatName: e.id.toString(),
//                             ))
//                         .toList(),
//                   ),
//                 ),
//         ],
//       ),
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

  @override
  void initState() {
    super.initState();
    // Initial data fetching
    _fetchData();
  }

  @override
  void didUpdateWidget(SingleCategoryWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Check if the category name has changed
    if (oldWidget.mainCatName != widget.mainCatName) {
      _fetchData();
    }
  }

  void _fetchData() {
    log("category Name: ${widget.mainCatName}");
    context.read<CategoryCubit>().list(widget.mainCatName);
  }

  Future<void> _refreshData() async {
    // Refresh the data
    await context.read<CategoryCubit>().list(widget.mainCatName);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CategoryCubit, CategoryState>(
        listener: (context, state) {
      if (state is CategoryLoaded) {
        if (state.categoryListModel.success!) {
          // list = state.categoryListModel.data!;
          list = state.categoryListModel.data!
            ..sort((a, b) => a.id!.compareTo(b.id!));
        } else {
          Fluttertoast.showToast(msg: 'No Data');
        }
      } else if (state is CategoryError) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Something went wrong!. Please try again!')));
      }
    }, builder: (context, state) {
      if (state is CategoryLoading) {
        return const LoadingWidget();
      }
      return RefreshIndicator(
        onRefresh: _refreshData,
        child: list.isEmpty
            ? const Center(
                child: Text("No Data Found"),
              )
            : ListView.builder(
                itemCount: list.length,
                itemBuilder: (context, index) =>
                    SingleSubCategoryWidget(list[index]),
              ),
      );
    });
  }
}

class SingleSubCategoryWidget extends StatefulWidget {
  final CategoryData subCategory;
  const SingleSubCategoryWidget(this.subCategory, {super.key});

  @override
  State<SingleSubCategoryWidget> createState() =>
      _SingleSubCategoryWidgetState();
}

class _SingleSubCategoryWidgetState extends State<SingleSubCategoryWidget> {
  bool subcategoryClicked = false;

  @override
  Widget build(BuildContext context) {
    return widget.subCategory.withBrands!.isEmpty
        ? const SizedBox()
        : Padding(
            padding: const EdgeInsets.only(left: 15, right: 15, top: 10),
            child: Column(
              children: [
                InkWell(
                  onTap: () => setState(() {
                    subcategoryClicked = !subcategoryClicked;
                  }),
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
                        const Gap(20),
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
                        const Gap(20),
                      ],
                    ),
                  ),
                ),
                if (subcategoryClicked) ...[
                  Gap(widget.subCategory.withBrands == null ? 0 : 10),
                  BrandListWidget(subcategory: widget.subCategory),
                ]
              ],
            ),
          );
  }
}

class BrandListWidget extends StatelessWidget {
  const BrandListWidget({
    super.key,
    required this.subcategory,
  });

  final CategoryData subcategory;

  @override
  Widget build(BuildContext context) {
    return subcategory.withBrands != null
        ? Column(
            mainAxisSize: MainAxisSize.min,
            children: (subcategory.withBrands!
                  ..sort((a, b) => a.brand!.compareTo(b.brand!)))
                .map((e) => BrandsWidget(brand: e))
                .toList(),
          )
        : Card(
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Text("No Data"),
                ],
              ),
            ),
          );
  }
}

class BrandsWidget extends StatefulWidget {
  final WithBrands brand;
  const BrandsWidget({
    super.key,
    required this.brand,
  });

  @override
  State<BrandsWidget> createState() => _BrandsWidgetState();
}

class _BrandsWidgetState extends State<BrandsWidget> {
  bool product = false;

  List<Product> products = [];
  String? userId;
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return widget.brand.withProducts!.isEmpty
        ? const SizedBox()
        : Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              InkWell(
                onTap: () => setState(() {
                  product = !product;
                }),
                child: Container(
                  alignment: Alignment.center,
                  width: SizeConfig.screenWidth * 0.85,
                  height: 35,
                  margin: const EdgeInsets.symmetric(vertical: 3),
                  decoration: BoxDecoration(
                    boxShadow: product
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
                      const Gap(20),
                      Expanded(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: CustomeText(
                            // text: "Oil",
                            text: widget.brand.brand ?? "",
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                      const Gap(20),
                    ],
                  ),
                ),
              ),
              if (product) ...[
                widget.brand.withProducts == null
                    ? Card(
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              Text("No Data"),
                            ],
                          ),
                        ),
                      )
                    : Padding(
                        padding:
                            const EdgeInsets.only(left: 10, top: 5, right: 10),
                        // child: Row(
                        //   children: [
                        //     Expanded(
                        //       child: Wrap(
                        //         runSpacing: 10,
                        //         spacing: 10,
                        //         alignment: WrapAlignment.start,
                        //         crossAxisAlignment: WrapCrossAlignment.start,
                        //         children: (widget.brand.withProducts!
                        //               ..sort((a, b) => a.desc!.compareTo(b
                        //                   .desc!))) // Sort by 'desc' in ascending order
                        //             .map(
                        //                 (e) => ProductCard(e, key: UniqueKey()))
                        //             .toList(),
                        //       ),
                        //     ),
                        //   ],
                        // ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: (widget.brand.withProducts!
                                ..sort((a, b) => a.desc!.compareTo(b
                                    .desc!))) // Sort by 'desc' in ascending order
                              .map((e) => ProductCard(e, key: UniqueKey()))
                              .toList(),
                        )),
              ]
            ],
          );
  }
}

// class ProductCard extends StatefulWidget {
//   final WithProducts product;

//   const ProductCard(this.product, {super.key});

//   @override
//   State<ProductCard> createState() => _ProductCardState();
// }

// class _ProductCardState extends State<ProductCard> {
//   bool selectedProduct = false;

//   @override
//   void initState() {
//     super.initState();

//     context.read<CartCubit>().checkProductInCart(widget.product.id.toString());
//   }

//   @override
//   Widget build(BuildContext context) {
//     return BlocConsumer<CartCubit, CartState>(
//       listener: (context, state) {
//         log(state.toString());
//         if (state is CartLoading) {
//         } else if (state is CartUpdated) {
//           log("State : ${state.isProductSelected.toString()}");
//           selectedProduct = state.isProductSelected;
//         }
//       },
//       builder: (context, state) {
//         return InkWell(
//           onTap: () async {
//             if (selectedProduct) {
//               log(widget.product.id.toString());
//               context
//                   .read<CartCubit>()
//                   .removeProductFromCart(widget.product.id.toString());
//             } else {
//               context.read<CartCubit>().addProductToCart(
//                   widget.product.id.toString(),
//                   widget.product.mainCategoryId.toString());
//             }
//           },
//           child: Container(
//             padding: const EdgeInsets.all(10),
//             width: (SizeConfig.screenWidth * 0.4),
//             decoration: BoxDecoration(
//                 color: selectedProduct ? white : grey,
//                 borderRadius: BorderRadius.circular(15),
//                 border: selectedProduct
//                     ? Border.all(color: kPrimaryColor, width: 3)
//                     : null,
//                 boxShadow: selectedProduct
//                     ? null
//                     : [
//                         BoxShadow(
//                           color: black.withOpacity(0.1),
//                           offset: const Offset(1, 1),
//                           blurRadius: 2,
//                           spreadRadius: 0.8,
//                         )
//                       ]),
//             child: Stack(
//               children: [
//                 Row(
//                   children: [
//                     const Gap(10),
//                     Expanded(
//                       child: Align(
//                         alignment:
//                             Alignment.centerLeft, // Align text to the left
//                         child: CustomeText(
//                           text: widget.product.desc ?? '',
//                           color: kPrimaryColor,
//                           fontWeight: FontWeight.w700,
//                           textAlign:
//                               TextAlign.start, // Text starts from the left
//                         ),
//                       ),
//                     ),
//                     const Gap(10),
//                     // state is CartLoading
//                     //     ? const SizedBox(
//                     //         width: 10, height: 10, child: LoadingWidget())
//                     //     :
//                     Container(
//                       decoration: BoxDecoration(
//                         color: selectedProduct ? white : grey,
//                         borderRadius: const BorderRadius.only(
//                           bottomLeft: Radius.circular(4),
//                         ),
//                       ),
//                       child: Icon(
//                         selectedProduct
//                             ? Icons.check_box
//                             : Icons.check_box_outline_blank,
//                         color: kPrimaryColor,
//                         size: 20,
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }

//   @override
//   void dispose() {
//     super.dispose();
//   }
// }

class ProductCard extends StatefulWidget {
  final WithProducts product;

  const ProductCard(this.product, {super.key});

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  bool selectedProduct = false;

  @override
  void initState() {
    super.initState();
    // Check if the product is in the cart when the widget is initialized
    context.read<CartCubit>().checkProductInCart(widget.product.id.toString());
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CartCubit, CartState>(
      listener: (context, state) {
        log(state.toString());

        if (state is CartUpdated &&
            state.productId == widget.product.id.toString()) {
          log("State Product Id : ${state.productId.toString()} product id : ${widget.product.id.toString()}  is Selected : ${state.isProductSelected}");

          // setState(() {
          selectedProduct = state.isProductSelected;
          // });
        }
      },
      builder: (context, state) {
        bool isLoading = state is CartLoading &&
            state.loadingProductId == widget.product.id.toString();
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: InkWell(
            onTap: () async {
              if (selectedProduct) {
                context
                    .read<CartCubit>()
                    .removeProductFromCart(widget.product.id.toString());
              } else {
                context.read<CartCubit>().addProductToCart(
                    widget.product.id.toString(),
                    widget.product.mainCategoryId.toString());
              }
            },
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                  //color: selectedProduct ? white : grey,
                  color: white,
                  borderRadius: BorderRadius.circular(15),
                  border: selectedProduct
                      ? Border.all(color: kPrimaryColor, width: 3)
                      : null,
                  boxShadow: selectedProduct
                      ? null
                      : [
                          BoxShadow(
                            color: black.withOpacity(0.1),
                            offset: const Offset(1, 1),
                            blurRadius: 2,
                            spreadRadius: 0.8,
                          )
                        ]),
              child: Stack(
                children: [
                  Row(
                    children: [
                      const Gap(10),
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: CustomeText(
                            text: widget.product.desc ?? '',
                            color: kPrimaryColor,
                            fontWeight: FontWeight.w700,
                            textAlign: TextAlign.start,
                          ),
                        ),
                      ),
                      const Gap(10),
                      Container(
                        decoration: BoxDecoration(
                          color: selectedProduct ? white : grey,
                          borderRadius: const BorderRadius.only(
                            bottomLeft: Radius.circular(4),
                          ),
                        ),
                        child: isLoading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.0,
                                  color: kPrimaryColor,
                                ),
                              )
                            : Icon(
                                selectedProduct
                                    ? Icons.check_box
                                    : Icons.check_box_outline_blank,
                                color: kPrimaryColor,
                                size: 20,
                              ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

// class ProductCard extends StatefulWidget {
//   final WithProducts product;

//   const ProductCard(
//     this.product, {
//     super.key,
//   });

//   @override
//   State<ProductCard> createState() => _ProductCardState();
// }

// class _ProductCardState extends State<ProductCard> {
//   bool selectedProduct = false;

//   @override
//   void initState() {
//     isAvailable();
//     super.initState();
//   }

//   isAvailable() async {
//     selectedProduct = await check();
//     setState(() {});
//   }

//   Future<bool> check() async {
//     // selectedProduct = widget.product.inCart == 1 ? true : false;

//     // log(selectedProduct.toString());
//     // setState(() {});
//     LoginModel loginModel = await SessionManager().getUser();
//     String uid = loginModel.data!.id.toString();
//     CartListModel cartListModel = await CartAPI().list();
//     if (cartListModel.success == true) {
//       if (cartListModel.data != null) {
//         log("CartList Length : ${cartListModel.data?.length}");

//         bool value = cartListModel.data!.any((element) =>
//             element.userId.toString() == uid &&
//             element.productId == widget.product.id);
//         return value;
//       } else {
//         return false;
//       }
//     } else {
//       return false;
//     }
//   }

//   @override
//   void dispose() {
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return InkWell(
//       onTap: () async {
//         try {
//           if (selectedProduct) {
//             showLoadingWidget(context);
//             RemoveCartModel removeCartModel =
//                 await CartAPI().remove(widget.product.id.toString());
//             hideLoadingWidget(context);
//             if (removeCartModel.success == true) {
//               selectedProduct = await check();
//             } else {
//               selectedProduct = false;
//             }
//           } else {
//             LoginModel loginModel = await SessionManager().getUser();
//             String uid = loginModel.data!.id.toString();
//             showLoadingWidget(context);
//             AddCartModel addCartModel = await CartAPI().add(
//                 uid.toString(),
//                 widget.product.id.toString(),
//                 widget.product.mainCategoryId.toString());
//             hideLoadingWidget(context);
//             if (addCartModel.success == true) {
//               selectedProduct = await check();
//             } else {
//               selectedProduct = false;
//             }
//           }

//           setState(() {});
//         } catch (e) {
//           hideLoadingWidget(context);
//           ScaffoldMessenger.of(context).showSnackBar(
//               const SnackBar(content: Text('Product not added!')));
//         }
//         setState(() {});
//       },
//       child: Container(
//         padding: const EdgeInsets.all(10),
//         //  height: 50,
//         width: (SizeConfig.screenWidth * 0.4),
//         decoration: BoxDecoration(
//             color: selectedProduct ? white : grey,
//             borderRadius: BorderRadius.circular(15),
//             border: selectedProduct
//                 ? Border.all(color: kPrimaryColor, width: 3)
//                 : null,
//             boxShadow: selectedProduct
//                 ? null
//                 : [
//                     BoxShadow(
//                       color: black.withOpacity(0.1),
//                       offset: const Offset(1, 1),
//                       blurRadius: 2,
//                       spreadRadius: 0.8,
//                     )
//                   ]),
//         child: Stack(
//           children: [

//             Row(
//               children: [
//                 const Gap(10),
//                 Expanded(
//                   child: Align(
//                     alignment: Alignment.centerLeft, // Align text to the left
//                     child: CustomeText(
//                       text: widget.product.desc ?? '',
//                       // text:
//                       //     'siout y ior etyui eowiruehe                   eiou',
//                       color: kPrimaryColor,
//                       fontWeight: FontWeight.w700,
//                       textAlign: TextAlign.start, // Text starts from the left
//                     ),
//                   ),
//                 ),
//                 const Gap(10),
//                 Container(
//                   decoration: BoxDecoration(
//                     color: selectedProduct ? white : grey,
//                     borderRadius: const BorderRadius.only(
//                       bottomLeft: Radius.circular(4),
//                     ),
//                   ),
//                   child: Icon(
//                     selectedProduct
//                         ? Icons.check_box
//                         : Icons.check_box_outline_blank,
//                     color: kPrimaryColor,
//                     size: 20,
//                   ),
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

class ProductCardWithRef extends StatefulWidget {
  final DocumentReference ref;
  const ProductCardWithRef(
    this.ref, {
    super.key,
  });

  @override
  State<ProductCardWithRef> createState() => _ProductCardWithRefState();
}

class _ProductCardWithRefState extends State<ProductCardWithRef> {
  bool selectedProduct = true;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<DocumentSnapshot<Object?>>(
      future: widget.ref.get(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final product =
            Product.fromMap(snapshot.data!.data() as Map<String, dynamic>);

        return InkWell(
          onTap: () async {
            setState(() {
              selectedProduct = !selectedProduct;
            });

            if (selectedProduct) {
              FirebaseFirestore.instance
                  .collection('users')
                  .doc(SessionManager.userId)
                  .collection("cart")
                  .doc(product.id)
                  .set({"ref": product.ref});
            } else {
              FirebaseFirestore.instance
                  .collection('users')
                  .doc(SessionManager.userId)
                  .collection("cart")
                  .doc(product.id)
                  .delete();
            }
          },
          child: Container(
            padding: const EdgeInsets.all(10),
            margin: const EdgeInsets.all(5),
            decoration: BoxDecoration(
                color: selectedProduct ? white : grey,
                borderRadius: BorderRadius.circular(15),
                border: selectedProduct
                    ? Border.all(color: kPrimaryColor, width: 1)
                    : null,
                boxShadow: selectedProduct
                    ? null
                    : [
                        BoxShadow(
                          color: black.withOpacity(0.1),
                          offset: const Offset(1, 1),
                          blurRadius: 2,
                          spreadRadius: 0.8,
                        )
                      ]),
            child: Stack(
              children: [
                Column(
                  // crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Center(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.network(
                            product.image ?? defualtNoImage,
                            height: 115,
                            width: 150,
                            fit: BoxFit.fill,
                            errorBuilder: (context, error, stackTrace) =>
                                const SizedBox(
                              height: 80,
                              width: 80,
                              child: Icon(Icons.image_not_supported_outlined),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const Gap(10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Gap(10),
                        Expanded(
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: CustomeText(
                              text: product.name,
                              color: kPrimaryColor,
                              fontWeight: FontWeight.w700,
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                        const Gap(10),
                      ],
                    ),
                    const Gap(3),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
