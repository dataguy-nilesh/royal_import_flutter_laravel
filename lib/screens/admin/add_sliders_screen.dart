import 'dart:io';

import 'package:app/cubit/banner/banner-cubit.dart';
import 'package:app/cubit/banner/banner-state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:image_picker/image_picker.dart';

import '../../widgets/loading.dart';

class AddSliderPage extends StatefulWidget {
  const AddSliderPage({super.key});

  @override
  State createState() => _AddSliderPageState();
}

class _AddSliderPageState extends State<AddSliderPage> {
  File? _image;
  final picker = ImagePicker();

  bool isLoading = false;
  Future<void> _uploadImageToFirebase(File? imageFile) async {
    if (imageFile == null) return;
    context.read<BannerCubit>().add(imageFile);
  }

  // Future<void> _updateSliderImage(String imageUrl) async {
  //   final appConfigRef =
  //       FirebaseFirestore.instance.collection('app_config').doc('data');

  //   final document = await appConfigRef.get();
  //   final slider = document.data()?['slider'] as List<dynamic>;

  //   final updatedSlider = [...slider, imageUrl];

  //   await appConfigRef.update({'slider': updatedSlider});

  //   if (mounted) {
  //     Navigator.pop(context);
  //     Navigator.pop(context);
  //   }
  // }

  Future<void> _pickImage(ImageSource source) async {
    final pickedFile = await picker.pickImage(source: source);

    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Slider Image'),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      body: Stack(
        children: [
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GestureDetector(
                  onTap: () => _pickImage(ImageSource.gallery),
                  child: Container(
                    width: 350.0,
                    height: 200.0,
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    child: _image != null
                        ? Image.file(
                            _image!,
                            fit: BoxFit.cover,
                          )
                        : const Icon(Icons.add_a_photo),
                  ),
                ),
                const SizedBox(height: 16.0),
                BlocListener<BannerCubit, BannerState>(
                  listener: (context, state) {
                    if (state is AddBannerLoading) {
                      showDialog(
                          context: context,
                          useSafeArea: true,
                          barrierDismissible: false,
                          builder: (_) => const LoadingWidget());
                    } else if (state is AddBannerLoaded) {
                      Navigator.pop(context);
                      if (state.addBannerModel.success == true) {
                        context.read<BannerCubit>().updateList();
                        Navigator.pop(context);
                        Fluttertoast.showToast(
                            msg: state.addBannerModel.message.toString());
                      } else {
                        showDialog(
                          context: context,
                          builder: (BuildContext context) {
                            return AlertDialog(
                              title: const Text('Error'),
                              content:
                                  Text(state.addBannerModel.message.toString()),
                              actions: [
                                TextButton(
                                  onPressed: () {
                                    Navigator.of(context).pop();
                                  },
                                  child: const Text('OK'),
                                ),
                              ],
                            );
                          },
                        );
                      }
                    } else if (state is AddBannersError) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                          content: Text(
                              'Failed to upload image. Please try again.')));
                    }
                  },
                  child: SizedBox(
                    width: 250,
                    child: ElevatedButton(
                      onPressed: () => _uploadImageToFirebase(_image),
                      child: const Text('Upload Image'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
