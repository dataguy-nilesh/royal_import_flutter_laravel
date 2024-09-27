// import 'dart:io';

// import 'package:app/constants/size_config.dart';
// import 'package:app/utils/extensions.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_storage/firebase_storage.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_hooks/flutter_hooks.dart';
// import 'package:fluttertoast/fluttertoast.dart';
// import 'package:gap/gap.dart';
// import 'package:hooks_riverpod/hooks_riverpod.dart';
// import 'package:image_picker/image_picker.dart';

// import '../../constants/image.dart';
// import '../../models/product.dart';
// import '../../theme/theme_colors.dart';

// class AddUpdateSubCategoryScreen extends HookConsumerWidget {
//   final SubCategory? subCategory;
//   const AddUpdateSubCategoryScreen({
//     super.key,
//     this.subCategory,
//   });

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final subCategoryTitleController = useTextEditingController();
//     final subcategories = useState<SubCategory>(
//         SubCategory(name: "", mainCategory: "", brands: []));
//     final listOfBrands = useState<List<Brands>>([]);
//     final selectedMainCategory = useState<String?>(null);

//     final isLoading = useState<bool>(false);

//     useEffect(() {
//       if (subCategory != null) {
//         selectedMainCategory.value = subCategory?.mainCategory ?? "";
//         subCategoryTitleController.text = subCategory?.name ?? "";

//         Future.delayed(Duration.zero, () async {
//           List<Brands> brands = [];

//           for (var brand in subCategory?.brands ?? []) {
//             List<Product> products = [];
//             for (var element in brand.productIds) {
//               final doc = await element.get();
//               if (doc.data() != null) {
//                 products
//                     .add(Product.fromMap(doc.data() as Map<String, dynamic>));
//               }
//             }
//             brand.products = products;
//             brands.add(brand);
//           }
//           subcategories.value = subCategory!;
//           listOfBrands.value = brands;
//         });
//       }
//       return null;
//     }, []);

//     Future addBrandsInList({Brands? brand, int? index}) {
//       return showModalBottomSheet(
//         context: context,
//         isScrollControlled: true,
//         useSafeArea: true,
//         constraints: BoxConstraints.expand(
//           height: MediaQuery.of(context).size.height * 0.8,
//         ),
//         builder: (context) => NewBrandWidget(
//           brand: brand,
//           onNewBrandAdd: (newQuestion) {
//             // if (index == null) {
//             //   listOfBrands.value = [...listOfBrands.value, newQuestion];
//             // } else {
//             listOfBrands.value.remove(brand);
//             listOfBrands.value = [newQuestion, ...listOfBrands.value];
//             // }
//             subcategories.value.brands = listOfBrands.value;
//           },
//         ),
//       );
//     }

//     return Scaffold(
//       appBar: AppBar(
//         title:
//             Text(subCategory != null ? 'Edit SubCategory' : 'Add SubCategory'),
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
//               future: FirebaseFirestore.instance
//                   .collection('app_config')
//                   .doc('data')
//                   .get(),
//               builder: (context, snapshot) {
//                 if (!snapshot.hasData) {}
//                 final data =
//                     (snapshot.data?.data())?["category"] as List<dynamic>? ??
//                         <String>[];

//                 return DropdownButtonFormField<String>(
//                   value: selectedMainCategory.value,
//                   items: data
//                       .map((e) => e.toString())
//                       .map(
//                         (e) => DropdownMenuItem(
//                           value: e,
//                           child: Text(e),
//                         ),
//                       )
//                       .toList(),
//                   decoration: const InputDecoration(
//                     labelText: 'Main Category Name',
//                   ),
//                   onChanged: (value) {
//                     selectedMainCategory.value = value;
//                   },
//                 );
//               },
//             ),
//             const Gap(10),
//             TextField(
//               controller: subCategoryTitleController,
//               decoration: const InputDecoration(
//                 labelText: 'SubCategory Name',
//               ),
//             ),
//             const SizedBox(height: 16.0),
//             Row(
//               children: [
//                 const Text('Add New Brands'),
//                 const Spacer(),
//                 IconButton(
//                   onPressed: () => addBrandsInList(),
//                   icon: const Icon(
//                     Icons.add,
//                   ),
//                 )
//               ],
//             ),
//             Expanded(
//               child: ListView.builder(
//                 physics: const BouncingScrollPhysics(),
//                 itemCount: listOfBrands.value.length,
//                 itemBuilder: (context, index) => BrandsCard(
//                   listOfBrands.value[index],
//                   index: index,
//                   onDelete: () {
//                     listOfBrands.value.removeAt(index);
//                     listOfBrands.value = [...listOfBrands.value];
//                   },
//                   onEdit: () {
//                     addBrandsInList(
//                       brand: listOfBrands.value[index],
//                       index: index,
//                     );
//                   },
//                 ),
//               ),
//             ),
//             ElevatedButton(
//               onPressed: isLoading.value
//                   ? null
//                   : () async {
//                       // Product Collection

//                       if ((selectedMainCategory.value ?? "").isEmpty) {
//                         Fluttertoast.showToast(msg: "Select MainCategory");
//                         return;
//                       }

//                       if ((subCategoryTitleController.text).isEmpty) {
//                         Fluttertoast.showToast(msg: "Add Subcategory Text");
//                         return;
//                       }

//                       isLoading.value = true;

//                       final productCollection =
//                           FirebaseFirestore.instance.collection("products");

//                       // SubCategory Collection
//                       final subCategoryCollection = FirebaseFirestore.instance
//                           .collection("sub_categories");

//                       for (var brands in subcategories.value.brands) {
//                         for (var element in brands.productIds) {
//                           await element.delete();
//                         }
//                       }

//                       for (var brand in listOfBrands.value) {
//                         final prodRef = <DocumentReference>[];

//                         for (var product in brand.products) {
//                           var productImageUrl = product.image ?? defualtNoImage;

//                           if (product.file != null) {
//                             try {
//                               final imageName = DateTime.now()
//                                   .millisecondsSinceEpoch
//                                   .toString();
//                               final storageRef = FirebaseStorage.instance
//                                   .ref()
//                                   .child('images/$imageName');
//                               final uploadTask =
//                                   storageRef.putFile(product.file!);
//                               final snapshot =
//                                   await uploadTask.whenComplete(() {});

//                               // Get the download URL of the uploaded image
//                               final downloadUrl =
//                                   await snapshot.ref.getDownloadURL();
//                               productImageUrl = downloadUrl;
//                             } catch (e) {
//                               isLoading.value = false;

//                               ScaffoldMessenger.of(context).showSnackBar(
//                                 const SnackBar(
//                                     content: Text("Failed to Upload Image!")),
//                               );
//                               return;
//                             }
//                           }

//                           product.id = DateTime.now().millisecondsSinceEpoch;
//                           product.image = productImageUrl;
//                           product.brandName = brand.name;
//                           product.subCategoryName =
//                               subCategoryTitleController.text;
//                           product.mainCategoryName =
//                               selectedMainCategory.value ?? "";

//                           final ref =
//                               productCollection.doc(product.id.toString());
//                           await ref.set(product.toMap());
//                           prodRef.add(ref);
//                         }
//                         listOfBrands.value[listOfBrands.value.indexOf(brand)]
//                             .productIds = prodRef;
//                       }
//                       subcategories.value.mainCategory =
//                           selectedMainCategory.value ?? "";
//                       subcategories.value.name =
//                           subCategoryTitleController.text;

//                       subcategories.value.brands = listOfBrands.value;

//                       await subCategoryCollection
//                           .doc(subcategories.value.name)
//                           .set(subcategories.value.toMap(),
//                               SetOptions(merge: true));
//                       isLoading.value = false;
//                     },
//               child: isLoading.value
//                   ? Row(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         const Text(
//                           'Loading',
//                           style: TextStyle(color: white),
//                         ),
//                         Padding(
//                           padding: const EdgeInsets.only(left: 15),
//                           child: SizedBox(
//                             height: SizeConfig.screenHeight * 0.03,
//                             width: SizeConfig.screenWidth * 0.06,
//                             child: const CircularProgressIndicator(
//                               color: Colors.white,
//                             ),
//                           ),
//                         )
//                       ],
//                     )
//                   : const Text('Save Products'),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// class NewBrandWidget extends StatefulWidget {
//   final Brands? brand;
//   final bool isUpdate;
//   final Function(Brands newQuestion) onNewBrandAdd;

//   const NewBrandWidget({
//     super.key,
//     this.brand,
//     this.isUpdate = false,
//     required this.onNewBrandAdd,
//   });

//   @override
//   State<NewBrandWidget> createState() => _NewBrandWidgetState();
// }

// class _NewBrandWidgetState extends State<NewBrandWidget> {
//   late Brands brand;
//   final brandTEC = TextEditingController();

//   final _key = GlobalKey<FormState>();
//   List<Product> products = [];

//   @override
//   void initState() {
//     brand = widget.brand ?? Brands(name: '', products: []);
//     brandTEC.text = brand.name;
//     products.addAll(brand.products);
//     if (products.isEmpty) {
//       products.add(Product(
//           name: "", subCategoryName: "", mainCategoryName: "", brandName: ""));
//     }
//     super.initState();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         automaticallyImplyLeading: false,
//         backgroundColor: white,
//         title: Text(
//           "${widget.isUpdate ? "New" : "Update"} Brand",
//           style: const TextStyle(color: black),
//         ),
//         actions: [
//           IconButton(
//             onPressed: Navigator.of(context).pop,
//             icon: const Icon(
//               Icons.close,
//               color: black,
//             ),
//           )
//         ],
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(12.0),
//         child: Form(
//           key: _key,
//           autovalidateMode: AutovalidateMode.onUserInteraction,
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               TextFormField(
//                 validator: (value) =>
//                     value?.isEmpty ?? true ? "New Brand Name" : null,
//                 decoration: const InputDecoration(
//                   label: Text("Brand Name"),
//                 ),
//                 controller: brandTEC,
//               ),
//               const Gap(10),
//               Row(
//                 children: [
//                   const Text("Add Products"),
//                   const Spacer(),
//                   IconButton(
//                     onPressed: () {
//                       setState(() {
//                         products.add(Product(
//                             name: "",
//                             subCategoryName: "",
//                             mainCategoryName: "",
//                             brandName: ""));
//                       });
//                     },
//                     icon: const Icon(Icons.add),
//                   )
//                 ],
//               ),
//               Expanded(
//                   child: ListView(children: [
//                 ...products.map(
//                   (e) {
//                     final index = products.indexOf(e);

//                     return Padding(
//                       padding: const EdgeInsets.symmetric(
//                           horizontal: 4, vertical: 6),
//                       child: Row(
//                         children: [
//                           CircleAvatar(
//                             radius: 15,
//                             child: Text("${index + 1}"),
//                           ),
//                           const Gap(10),
//                           Expanded(
//                             child: TextFormField(
//                               initialValue: products[index].name,
//                               validator: (value) =>
//                                   value?.isEmpty ?? true ? "New Product" : null,
//                               decoration: const InputDecoration(
//                                   label: Text("New Product")),
//                               onChanged: (value) => setState(() {
//                                 products[index].name = value;
//                               }),
//                             ),
//                           ),
//                         ],
//                       ),
//                     );
//                   },
//                 ).toList(),
//                 if (products.length > 1)
//                   OutlinedButton.icon(
//                     onPressed: () {
//                       products.removeLast();
//                       setState(() {});
//                     },
//                     icon: const Icon(
//                       Icons.delete,
//                       color: kPrimaryColor,
//                     ),
//                     label: const Text("Remove Last"),
//                   )
//               ])),
//               ElevatedButton(
//                 onPressed: () {
//                   if ((_key.currentState?.validate() ?? false) &&
//                       products.isNotEmpty) {
//                     brand.name = brandTEC.text;
//                     brand.products = products;
//                     setState(() {});
//                     widget.onNewBrandAdd(brand);
//                     Navigator.of(context).pop();
//                   } else {
//                     ScaffoldMessenger.of(context).showSnackBar(
//                       const SnackBar(
//                         content:
//                             Text("Please Add Correct Question Answers Details"),
//                       ),
//                     );
//                     return;
//                   }
//                 },
//                 child: Text(widget.isUpdate ? "Add" : "Update"),
//               )
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

// class BrandsCard extends StatefulWidget {
//   final int index;
//   final Brands brand;
//   final VoidCallback? onDelete;
//   final VoidCallback? onEdit;
//   const BrandsCard(
//     this.brand, {
//     required this.index,
//     this.onDelete,
//     this.onEdit,
//     super.key,
//   });

//   @override
//   State<BrandsCard> createState() => _BrandsCardState();
// }

// class _BrandsCardState extends State<BrandsCard> {
//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Row(
//           children: [
//             const Gap(10),
//             Text("${widget.index + 1}. ${widget.brand.name}"),
//             const Spacer(),
//             if (widget.onEdit != null)
//               IconButton(
//                 onPressed: widget.onEdit,
//                 icon: const Icon(
//                   Icons.edit,
//                   size: 16,
//                 ),
//               ),
//             if (widget.onDelete != null)
//               IconButton(
//                 onPressed: widget.onDelete,
//                 icon: const Icon(
//                   Icons.delete,
//                   size: 16,
//                 ),
//               )
//           ],
//         ),
//         SingleChildScrollView(
//           scrollDirection: Axis.horizontal,
//           child: Row(
//             children: widget.brand.products
//                 .map(
//                   (e) => Card(
//                     child: SizedBox(
//                       width: SizeConfig.screenWidth * 0.3,
//                       child: Column(
//                         mainAxisSize: MainAxisSize.min,
//                         children: [
//                           InkWell(
//                             onTap: () async {
//                               final xFile = await ImagePicker()
//                                   .pickImage(source: ImageSource.gallery);

//                               setState(() {
//                                 if (xFile?.path.isNotEmpty ?? false) {
//                                   e.file = File(xFile!.path);
//                                 }
//                               });
//                             },
//                             child: Container(
//                               margin: const EdgeInsets.all(4),
//                               decoration: BoxDecoration(
//                                 color: e.file == null && e.image == null
//                                     ? kPrimaryColor
//                                     : null,
//                                 image: e.file != null
//                                     ? DecorationImage(
//                                         image: FileImage(e.file!),
//                                         fit: BoxFit.cover)
//                                     : DecorationImage(
//                                         image: NetworkImage(
//                                             (e.image?.isNotEmpty ?? false)
//                                                 ? e.image!
//                                                 : defualtNoImage),
//                                         fit: BoxFit.cover,
//                                       ),
//                                 borderRadius: BorderRadius.circular(8),
//                               ),
//                               width: 100,
//                               height: 100,
//                             ),
//                           ),
//                           const Gap(8),
//                           Padding(
//                             padding: const EdgeInsets.symmetric(
//                                 horizontal: 8, vertical: 4),
//                             child: Text(e.name.toMax(12)),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 )
//                 .toList(),
//           ),
//         ),
//         const Divider(),
//       ],
//     );
//   }
// }
