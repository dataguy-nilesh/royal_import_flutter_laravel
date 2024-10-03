import 'package:app/constants/size_config.dart';
import 'package:app/theme/theme_colors.dart';
import 'package:app/widgets/title_widget.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

class CategoryTypeScreen extends StatefulWidget {
  const CategoryTypeScreen({super.key});

  @override
  State<CategoryTypeScreen> createState() => _CategoryTypeScreenState();
}

class _CategoryTypeScreenState extends State<CategoryTypeScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Add Category Type Name"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            Expanded(
              child: ListView.builder(
                  itemCount: 2,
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
                                const Expanded(
                                  child: SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    child: CustomeText(
                                      // text: "Oil",
                                      text: "sds",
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
                                    // showDialog(
                                    //   context: context,
                                    //   builder: (context) => AddSubCategoryDialog(
                                    //     subCategory: SubCategory(
                                    //         mainCategory:
                                    //             widget.subCategory.categoryType ?? '',
                                    //         name: widget.subCategory.categoryName ?? '',
                                    //         id: widget.subCategory.id.toString()),
                                    //   ),
                                    // );
                                  },
                                  child: const Icon(Icons.edit,
                                      color: kPrimaryColor),
                                ),
                                const Gap(10),
                                InkWell(
                                  onTap: () {
                                    // showDeleteDialog(
                                    //   context: context,
                                    //   title: "Delete Subcategory?",
                                    //   subtitle:
                                    //       "Are you sure you want to delete subcategory? All Products and Brand under this Subcategory will be deleted!",
                                    //   onYesPressed: () async {
                                    //     context
                                    //         .read<CategoryCubit>()
                                    //         .delete(widget.subCategory.id.toString());
                                    //   },
                                    // );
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
                      )),
            ),
            OutlinedButton(
              onPressed: () {
                // showDialog(
                //   context: context,
                //   builder: (context) => AddSubCategoryDialog(
                //     subCategory: SubCategory(mainCategory: widget.mainCatName),
                //   ),
                // );
              },
              child: const Text("Add Categoty Type Name"),
            ),
          ],
        ),
      ),
    );
  }
}
