import 'package:app/theme/app_theme.dart';
import 'package:app/theme/theme_colors.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gap/gap.dart';

class ViewCategoryPage extends StatelessWidget {
  const ViewCategoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('View Categories'),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showDialog(
            context: context,
            builder: (context) => const AddCategoryDialog(),
          );
        },
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection('app_config')
            .doc('data')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return const Center(child: Text('Error loading Categories'));
          }

          final categories = ((snapshot.data?.data()
                  as Map<String, dynamic>?)?['category'] as List<dynamic>?) ??
              [];

          if (categories.isEmpty) {
            return const Center(child: Text('No Categories'));
          }

          return ListView.builder(
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final categoryName = categories[index] as String;

              return Card(
                child: ListTile(
                  title: Text(categoryName),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () async {
                      await _deleteCategory(categoryName);
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _deleteCategory(String categoryName) async {
    final appConfigRef =
        FirebaseFirestore.instance.collection('app_config').doc('data');

    final document = await appConfigRef.get();
    final categories = document.data()?['category'] as List<dynamic>;

    final updatedCategories = List<String>.from(categories)
      ..remove(categoryName);

    // // Delete the image from Firebase Storage
    // await FirebaseStorage.instance.refFromURL(imageUrl).delete();

    // Update the slider array in Firestore
    await appConfigRef.update({'category': updatedCategories});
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
