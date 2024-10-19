import 'dart:developer';
import 'dart:io';
import 'package:app/cubit/user/user-cubit.dart';
import 'package:app/models/login.dart';
import 'package:app/models/restaurant-list.dart';
import 'package:app/cubit/restaurant/restaurant-cubit.dart';
import 'package:app/cubit/restaurant/restaurant-state.dart';
import 'package:app/screens/view_products_screen.dart';
import 'package:app/theme/theme_colors.dart';
import 'package:app/utils/session_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:gap/gap.dart';
import 'package:image_picker/image_picker.dart';

import '../widgets/loading.dart';

class AddRestaurantDetailsScreen extends StatefulWidget {
  final ResturantDetailsData? data;
  const AddRestaurantDetailsScreen({
    super.key,
    this.data,
  });

  @override
  State createState() => _AddRestaurantDetailsScreenState();
}

class _AddRestaurantDetailsScreenState
    extends State<AddRestaurantDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _businessTypeController = TextEditingController();
  final TextEditingController _tradingNameController = TextEditingController();
  final TextEditingController _businessNameController = TextEditingController();
  final TextEditingController _abnOrAcnController = TextEditingController();

  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _subController = TextEditingController();
  final TextEditingController _postCodeController = TextEditingController();
  final TextEditingController _stateController = TextEditingController();
  final TextEditingController _estMonthlyRequirementController =
      TextEditingController();
  final TextEditingController _businessYearController = TextEditingController();
  String? id;

  File? _restaurantImage;
  final ImagePicker _imagePicker = ImagePicker();

  @override
  void initState() {
    Future.delayed(Duration.zero, () async {
      // _restaurantImage = File(
      //     '${APIConst.restaurantImage}${widget.data?.restaurantImage.replaceAll('""', "")}');
      setState(() {});
    });
    getData();
    //  Future.delayed(Duration.zero, () async {
    // _businessTypeController.text =
    //     widget.data?.businessType.toUpperCase() ?? "Restaurant";
    // _businessTypeController.text = [
    //   "Restaurant",
    //   "Retail Shop",
    //   "Wholesale",
    //   "Others"
    // ].contains(_businessTypeController.text)
    //     ? _businessTypeController.text
    //     : "Restaurant";
    // _tradingNameController.text = restaurantData?.tradingName ?? "";
    // _businessNameController.text = restaurantData?.businessName ?? "";
    // _abnOrAcnController.text = restaurantData?.abnOrAcn ?? "";
    // // _emailController.text = restaurantData?.owner ?? "";
    // // _contactNoController.text = restaurantData?.contactNo ?? "";
    // _addressController.text = restaurantData?.address ?? "";
    // _estMonthlyRequirementController.text =
    //     restaurantData?.estMonthlyRequirement ?? "";
    // _businessYearController.text = restaurantData?.businessYear ?? "";
    // setState(() {});
    // });

    super.initState();
  }

  getData() async {
    _businessTypeController.text = widget.data?.businessType ?? "Restaurant";

    _businessTypeController.text = [
      "Restaurant",
      "Retail Shop",
      "Wholesale",
      "Others"
    ].contains(_businessTypeController.text)
        ? _businessTypeController.text
        : "Restaurant";
    _tradingNameController.text = widget.data?.tradingName ?? "";
    _businessNameController.text = widget.data?.businessName ?? "";
    _abnOrAcnController.text = widget.data?.abnAcn.toString() ?? "";
    // _emailController.text = restaurantData?.owner ?? "";
    // _contactNoController.text = restaurantData?.contactNo ?? "";
    _addressController.text = widget.data?.address ?? "";
    _estMonthlyRequirementController.text =
        widget.data?.estMonthlyReq.toString() ?? "";
    _businessYearController.text = widget.data?.bYear ?? "";
    _subController.text = widget.data?.sub ?? '';
    _stateController.text = widget.data?.state ?? '';
    _postCodeController.text = widget.data?.postcode ?? '';
    setState(() {});
  }

  Future<void> pickRestaurantImage() async {
    final pickedImage =
        await _imagePicker.pickImage(source: ImageSource.gallery);
    if (pickedImage != null) {
      setState(() {
        _restaurantImage = File(pickedImage.path);
      });
    }
  }

  Future<void> uploadRestaurantImage() async {
    // if (_restaurantImage == null && (widget.data?.bImage?.isEmpty ?? true)) {
    //   Fluttertoast.showToast(msg: 'Please upload restaurant image.');
    //   return;
    // } else
    if (_tradingNameController.text.isEmpty) {
      Fluttertoast.showToast(msg: 'Please enter trading name');
      return;
    } else if (_businessNameController.text.isEmpty) {
      Fluttertoast.showToast(msg: 'Please enter legal entity name');
      return;
    } else if (_abnOrAcnController.text.isEmpty) {
      Fluttertoast.showToast(msg: 'Please enter ABN or ACN');
      return;
    } else if (_addressController.text.isEmpty) {
      Fluttertoast.showToast(msg: 'Please enter address');
      return;
    } else if (_businessYearController.text.isEmpty) {
      Fluttertoast.showToast(msg: 'Please enter businesss year');
      return;
    }
    LoginModel? loginModel = await SessionManager().getUser();

    if (widget.data == null) {
      context.read<RestaurantCubit>().add(
          _tradingNameController.text,
          _businessTypeController.text,
          _businessNameController.text,
          _abnOrAcnController.text,
          _estMonthlyRequirementController.text,
          _businessYearController.text,
          _restaurantImage,
          _addressController.text,
          loginModel.data!.id.toString(),
          _subController.text,
          _postCodeController.text,
          _stateController.text);
    } else {
      context.read<RestaurantCubit>().update(
          widget.data!.id.toString(),
          _tradingNameController.text,
          _businessTypeController.text,
          _businessNameController.text,
          _abnOrAcnController.text,
          _estMonthlyRequirementController.text,
          _businessYearController.text,
          _restaurantImage,
          _addressController.text,
          widget.data!.userId.toString(),
          _subController.text,
          _postCodeController.text,
          _stateController.text);
    }
    if (mounted) {
      // Navigator.pop(context);
      // ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
      //   content: Text('Restaurant details saved successfully.'),
      // ));

      // if (restaurantData == null) {
      //   Navigator.of(context).pushAndRemoveUntil(
      //     MaterialPageRoute(
      //         builder: (context) => const RestaurantDashboardPage()),
      //     (route) => false,
      //   );
      // } else {
      //   Navigator.of(context).pop();
      // }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Restaurant Details'),
        elevation: 1,
      ),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Form(
              key: _formKey,
              child: ListView(
                children: [
                  const Gap(20),
                  // GestureDetector(
                  //   onTap: pickRestaurantImage,
                  //   child: _restaurantImage != null
                  //       ? ClipRRect(
                  //           borderRadius: BorderRadius.circular(10),
                  //           child: Image.file(
                  //             _restaurantImage!,
                  //             height: 150,
                  //             fit: BoxFit.cover,
                  //           ),
                  //         )
                  //       : widget.data?.bImage != null
                  //           ? ClipRRect(
                  //               borderRadius: BorderRadius.circular(10),
                  //               child: Image.network(
                  //                 '${APIConst.restaurantImage}${widget.data?.bImage?.replaceAll('"', "")}',
                  //                 errorBuilder: (context, error, stackTrace) =>
                  //                     const SizedBox(
                  //                   height: 80,
                  //                   width: 80,
                  //                   child: Icon(
                  //                       Icons.image_not_supported_outlined),
                  //                 ),
                  //                 height: 150,
                  //                 fit: BoxFit.cover,
                  //               ),
                  //             )
                  //           : DottedBorder(
                  //               dashPattern: const [15, 8],
                  //               strokeWidth: 1.5,
                  //               color: darkGrey,
                  //               child: Container(
                  //                 width: double.infinity,
                  //                 height: 150.0,
                  //                 color: Colors.grey[200],
                  //                 child: Icon(
                  //                   Icons.camera_alt,
                  //                   size: 80.0,
                  //                   color: Colors.grey[400],
                  //                 ),
                  //               ),
                  //             ),
                  // ),
                  // const Gap(20),
                  DropdownButtonFormField<String>(
                    value: _businessTypeController.text,
                    items: ["Restaurant", "Retail Shop", "Wholesale", "Others"]
                        .map((e) => DropdownMenuItem(
                              value: e,
                              child: Text(e),
                            ))
                        .toList(),
                    style: const TextStyle(fontSize: 16, color: black),
                    decoration: const InputDecoration(
                      labelText: 'Select Status',
                      contentPadding: EdgeInsets.symmetric(horizontal: 10),
                    ),
                    onChanged: (value) {
                      _businessTypeController.text = value ?? "Pending";
                    },
                  ),
                  const Gap(10),

                  TextFormField(
                    controller: _businessNameController,
                    decoration:
                        const InputDecoration(labelText: 'Legal Entity'),
                    validator: (value) {
                      if (value?.isEmpty ?? true) {
                        return 'Please enter the legal entity name';
                      }
                      return null;
                    },
                  ),
                  const Gap(10),
                  TextFormField(
                    controller: _tradingNameController,
                    decoration:
                        const InputDecoration(labelText: 'Trading Name'),
                    validator: (value) {
                      if (value?.isEmpty ?? true) {
                        return 'Please enter the trading name';
                      }
                      return null;
                    },
                  ),
                  const Gap(10),
                  TextFormField(
                    controller: _abnOrAcnController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'ABN or ACN'),
                    validator: (value) {
                      if (value?.isEmpty ?? true) {
                        return 'Please enter the ABN or ACN';
                      }
                      if (value!.length != 12) {
                        return 'ABN or ACN must be 12 digits long';
                      }
                      return null;
                    },
                  ),
                  const Gap(10),
                  TextFormField(
                    controller: _addressController,
                    decoration: const InputDecoration(labelText: 'Address'),
                    validator: (value) {
                      if (value?.isEmpty ?? true) {
                        return 'Please enter the address';
                      }
                      return null;
                    },
                  ),
                  const Gap(10),
                  TextFormField(
                    controller: _subController,
                    decoration: const InputDecoration(labelText: 'Suburb'),
                    validator: (value) {
                      if (value?.isEmpty ?? true) {
                        return 'Please enter the suburb';
                      }
                      return null;
                    },
                  ),
                  const Gap(10),
                  TextFormField(
                    controller: _postCodeController,
                    decoration: const InputDecoration(labelText: 'Postcode'),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value?.isEmpty ?? true) {
                        return 'Please enter the Postcode';
                      }
                      return null;
                    },
                  ),
                  const Gap(10),
                  TextFormField(
                    controller: _stateController,
                    decoration: const InputDecoration(labelText: 'State'),
                    validator: (value) {
                      if (value?.isEmpty ?? true) {
                        return 'Please enter the state';
                      }
                      return null;
                    },
                  ),
                  const Gap(10),
                  TextFormField(
                    controller: _estMonthlyRequirementController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                        labelText: 'Est Monthly Requirement'),
                    validator: (value) {
                      if (value?.isEmpty ?? true) {
                        return 'Please enter the estimated monthly requirement';
                      }
                      return null;
                    },
                  ),
                  const Gap(10),
                  TextFormField(
                    controller: _businessYearController,
                    keyboardType: TextInputType.number,
                    decoration:
                        const InputDecoration(labelText: 'Business Year'),
                    validator: (value) {
                      if (value?.isEmpty ?? true) {
                        return 'Please enter the business year';
                      }
                      return null;
                    },
                  ),
                  const Gap(85),
                ],
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: BlocListener<RestaurantCubit, RestaurantState>(
              listener: (context, state) {
                log(state.toString());
                if (state is AddRestaurantLoading) {
                  showDialog(
                    context: context,
                    builder: (_) => const LoadingWidget(),
                    useSafeArea: true,
                    barrierDismissible: false,
                  );
                } else if (state is AddRestaurantLoaded) {
                  Navigator.pop(context);
                  if (state.addRestaurantModel.success == true) {
                    // Navigator.of(context).pushAndRemoveUntil(
                    //   MaterialPageRoute(
                    //       builder: (context) =>
                    //           const RestaurantDashboardPage()),
                    //   (route) => false,
                    // );

                    Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const ProductsListScreen()),
                        (route) => false);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content:
                            Text(state.addRestaurantModel.message.toString())));
                  }
                } else if (state is AddRestaurantError) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text(
                          'Restaurant details add failed. Please try again!')));
                } else if (state is UpdateRestaurantLoading) {
                  showDialog(
                    context: context,
                    builder: (_) => const LoadingWidget(),
                    useSafeArea: true,
                    barrierDismissible: false,
                  );
                } else if (state is UpdateRestaurantLoaded) {
                  Navigator.pop(context);

                  if (state.restaurantUpdateModel.success == true) {
                    context.read<RestaurantCubit>().updateList();
                    getUser();
                    Fluttertoast.showToast(
                        msg: state.restaurantUpdateModel.message.toString());
                    Navigator.pop(context);
                    Navigator.pop(context);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text(
                            state.restaurantUpdateModel.message.toString())));
                  }
                } else if (state is UpdateRestaurantError) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text(
                          'Restaurant details add failed. Please try again!')));
                }
              },
              child: Container(
                padding: const EdgeInsets.all(15),
                color: white,
                child: ElevatedButton(
                  onPressed: uploadRestaurantImage,
                  child: const Text('Save'),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  getUser() async {
    LoginModel loginModel = await SessionManager().getUser();
    if (loginModel.success == true) {
      context.read<UserCubit>().getUser(loginModel.data!.id.toString());
    }
  }
}
