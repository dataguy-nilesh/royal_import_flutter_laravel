import 'dart:developer';

import 'package:app/constants/image.dart';
import 'package:app/models/product.dart';
import 'package:app/theme/app_theme.dart';
import 'package:app/theme/theme_colors.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gap/gap.dart';

import '../../widgets/generic_action_card.dart';
import '../../widgets/title_widget.dart';

class ViewProductPage extends StatelessWidget {
  const ViewProductPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('View Products'),
      ),
      // floatingActionButton: FloatingActionButton(
      //   child: const Icon(Icons.add),
      //   onPressed: () {
      //     Navigator.push(
      //       context,
      //       MaterialPageRoute(
      //         builder: (context) => const AddUpdateSubCategoryScreen(),
      //       ),
      //     );
      //   },
      // ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('products').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return const Center(child: Text('Error loading Categories'));
          }

          final products = snapshot.data?.docs
                  .map((e) => Product.fromMap(e.data() as Map<String, dynamic>))
                  .toList() ??
              [];

          if (products.isEmpty) {
            return const Center(child: Text('No Products'));
          }

          return ListView.builder(
            itemCount: products.length,
            // padding: const EdgeInsets.only(bottom: 70),
            itemBuilder: (context, index) {
              final product = products[index];

              return GenericActionCard(
                child: Row(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(4.0),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.network(
                          product.image ?? defualtNoImage,
                          height: 80,
                          width: 80,
                          errorBuilder: (context, error, stackTrace) =>
                              const SizedBox(
                            height: 80,
                            width: 80,
                            child: Icon(Icons.image_not_supported_outlined),
                          ),
                          fit: BoxFit.fill,
                        ),
                      ),
                    ),
                    const Gap(10),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CustomeText(
                            text: "${product.brandRef} ${product.name}",
                            color: black,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                          const Gap(5),
                          CustomeText(
                            text: "${product.subCategoryRef} ",
                            color: black,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                onDeleteConfirm: () async =>
                    await _deleteCategory(product, context),
                // onEdit: () async => await _deleteCategory(product),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _deleteCategory(Product product, BuildContext context) async {
    log("delete ${product.id}");
    final prodRef = FirebaseFirestore.instance
        .collection('products')
        .doc(product.id.toString());
    prodRef.delete();
    // .then(
    //       (value) => Navigator.pop(context),
    //     );
  }
}

class AddCategoryDialog extends StatefulWidget {
  const AddCategoryDialog({
    super.key,
  });

  @override
  State<AddCategoryDialog> createState() => _AddCategoryDialogState();
}

class _AddCategoryDialogState extends State<AddCategoryDialog> {
  final _controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "Add Category",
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
                          _addCategory(_controller.text.trim());
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Error! Add Category Name!"),
                            ),
                          );
                        }
                      },
                      style: OutlinedButton.styleFrom().copyWith(
                        backgroundColor:
                            const MaterialStatePropertyAll(kPrimaryColor),
                        foregroundColor: const MaterialStatePropertyAll(white),
                      ),
                      child: const Text("Add"),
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

  Future<void> _addCategory(String categoryName) async {
    final appConfigRef =
        FirebaseFirestore.instance.collection('app_config').doc('data');

    final document = await appConfigRef.get();
    final slider = document.data()?['category'] as List<dynamic>? ?? [];

    final categories = [...slider, categoryName];

    await appConfigRef.update({'category': categories.toSet().toList()});

    if (mounted) Navigator.pop(context);
  }
}
