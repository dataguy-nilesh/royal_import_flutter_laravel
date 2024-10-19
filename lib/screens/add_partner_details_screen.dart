import 'dart:io';
import 'dart:typed_data';

import 'package:app/constants/size_config.dart';
import 'package:app/constants/strings.dart';
import 'package:app/cubit/partner/partner-cubit.dart';
import 'package:app/cubit/partner/partner-state.dart';
import 'package:app/models/partner-list.dart';
import 'package:app/models/restaurant-list.dart';
import 'package:app/widgets/loading.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:gap/gap.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:signature/signature.dart';

import '../theme/theme_colors.dart';
import '../widgets/title_widget.dart';

class PartnersAddUpdateDetailsPage extends StatefulWidget {
  final PartnerData? partnerDetails;
  final ResturantDetailsData restaurantData;

  const PartnersAddUpdateDetailsPage(
      {super.key, required this.restaurantData, this.partnerDetails});

  @override
  State createState() => _PartnersAddUpdateDetailsPageState();
}

class _PartnersAddUpdateDetailsPageState
    extends State<PartnersAddUpdateDetailsPage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _contactNoController = TextEditingController(),
      licenseNo = TextEditingController(),
      contactNo = TextEditingController(),
      address = TextEditingController(),
      sub = TextEditingController(),
      postcode = TextEditingController(),
      state = TextEditingController();
  File? _image;
  File? _sign;
  final _formKey = GlobalKey<FormState>();
  String? imageUrl;
  String? signUrl;
  final picker = ImagePicker();

  final SignatureController controller = SignatureController(
    penStrokeWidth: 2,
    penColor: Colors.red,
  );
  Uint8List? signature;

  @override
  void initState() {
    if (widget.partnerDetails != null) {
      _nameController.text = widget.partnerDetails!.partnerName ?? '';
      _contactNoController.text = widget.partnerDetails!.contactNo ?? '';
      licenseNo.text = widget.partnerDetails!.licenseNo ?? '';
      address.text = widget.partnerDetails!.address ?? '';
      sub.text = widget.partnerDetails!.suburb ?? '';
      postcode.text = widget.partnerDetails!.postcode ?? '';
      state.text = widget.partnerDetails!.state ?? '';
      imageUrl = '${APIConst.idProof}${widget.partnerDetails?.idProof}';
      signUrl = '${APIConst.signature}${widget.partnerDetails?.signature}';
      print("imageUrl init : $signUrl ");
    }
    super.initState();
  }

  Future<File> download(Uint8List image) async {
    Directory dirDownload = await getTemporaryDirectory();

    String tempPath = dirDownload.path;
    var filePath = '$tempPath/${DateTime.now().microsecondsSinceEpoch}.png';
    //

    return File(filePath).writeAsBytes(image);
  }

  Future<void> _pickImage(ImageSource source) async {
    final pickedFile = await picker.pickImage(source: source);

    if (pickedFile != null) {
      final imageFile = File(pickedFile.path);

      setState(() {
        _image = imageFile;
      });
    }
  }

  Future<void> _savePartnerDetails() async {
    //
    if (widget.partnerDetails != null) {
      context.read<PartnerCubit>().update(
          widget.partnerDetails!.id.toString(),
          widget.restaurantData.id.toString(),
          _nameController.text,
          _contactNoController.text,
          _image,
          _sign,
          licenseNo.text,
          address.text,
          sub.text,
          postcode.text,
          state.text);
    } else {
      context.read<PartnerCubit>().add(
          widget.restaurantData.id.toString(),
          _nameController.text,
          _contactNoController.text,
          _image,
          _sign,
          licenseNo.text,
          address.text,
          sub.text,
          postcode.text,
          state.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.partnerDetails != null
            ? 'Update Partner Details'
            : 'Add Partner Details'),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16.0),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Partner Name'),
                validator: (value) {
                  if (value?.isEmpty ?? true) {
                    return 'Please enter partner name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16.0),
              TextFormField(
                controller: _contactNoController,
                maxLength: 15,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Contact Number'),
                validator: (value) {
                  if (value?.isEmpty ?? true) {
                    return 'Please enter contact number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16.0),
              TextFormField(
                controller: licenseNo,
                keyboardType: TextInputType.number,
                decoration:
                    const InputDecoration(labelText: 'Driver License Number'),
                validator: (value) {
                  if (value?.isEmpty ?? true) {
                    return 'Please enter the license number';
                  }
                  return null;
                },
              ),
              const Gap(10),
              TextFormField(
                controller: address,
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
                controller: sub,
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
                controller: postcode,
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
                controller: state,
                decoration: const InputDecoration(labelText: 'State'),
                validator: (value) {
                  if (value?.isEmpty ?? true) {
                    return 'Please enter the state';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16.0),
              const Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: EdgeInsets.all(8.0),
                  child: Text("ID Proof"),
                ),
              ),
              GestureDetector(
                onTap: () => _pickImage(ImageSource.gallery),
                child: Container(
                  height: 120.0,
                  width: SizeConfig.screenWidth,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                  child: _image != null
                      ? Image.file(_image!)
                      : imageUrl != null
                          ? Image.network(
                              imageUrl!,
                              errorBuilder: (context, error, stackTrace) =>
                                  const SizedBox(
                                height: 80,
                                width: 80,
                                child: Icon(Icons.image_not_supported_outlined),
                              ),
                            )
                          : const Icon(Icons.add_a_photo),
                ),
              ),
              const Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: EdgeInsets.all(8.0),
                  child: Text("Signature"),
                ),
              ),
              GestureDetector(
                // onTap: () => _pickImage(ImageSource.gallery, 'sign'),
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (BuildContext context) {
                      return Dialog(
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20)),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Gap(8),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 10),
                              child: Row(
                                children: [
                                  const CustomeText(
                                    text: 'Signature',
                                    color: black,
                                    fontSize: 20,
                                    fontWeight: FontWeight.w700,
                                  ),
                                  const Spacer(),
                                  IconButton(
                                      onPressed: () {
                                        controller.clear();
                                        Navigator.of(context).pop();
                                      },
                                      icon: const Icon(
                                        Icons.close_rounded,
                                        color: kPrimaryColor,
                                        size: 25,
                                      )),
                                ],
                              ),
                            ),
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 10),
                              child: CustomeText(
                                text:
                                    "Once you have done sign,  please wait for \n2 seconds",
                                color: darkGrey,
                                fontSize: 13,
                                textAlign: TextAlign.center,
                              ),
                            ),
                            const Gap(10),
                            Signature(
                                controller: controller,
                                backgroundColor: Colors.grey.shade50,
                                height: 200,
                                width: SizeConfig.screenWidth),
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: SizedBox(
                                      height: 40,
                                      child: OutlinedButton(
                                        onPressed: () {
                                          controller.clear();
                                        },
                                        child: const Text("Clear"),
                                      ),
                                    ),
                                  ),
                                  const Gap(10),
                                  Expanded(
                                    child: SizedBox(
                                      height: 40,
                                      child: ElevatedButton(
                                        onPressed: () async {
                                          signature = await exportSignature();
                                          controller.clear();
                                          setState(() {});
                                          // log("signature image $signature");
                                          if (mounted) {
                                            Navigator.of(context).pop();
                                          }
                                        },
                                        child: const Text("Done"),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            )
                          ],
                        ),
                      );
                    },
                  );
                },
                child: Container(
                  width: SizeConfig.screenWidth,
                  height: 120.0,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                  child: signature != null
                      ? Image.memory(signature!)
                      : signUrl != null
                          ? Image.network(
                              signUrl!,
                              errorBuilder: (context, error, stackTrace) =>
                                  const SizedBox(
                                height: 80,
                                width: 80,
                                child: Icon(Icons.image_not_supported_outlined),
                              ),
                            )
                          : Center(
                              child: Image.asset(
                                'assets/images/signature.png',
                                width: 30,
                                height: 30,
                              ),
                            ),
                ),
              ),
              const SizedBox(height: 16.0),
              BlocListener<PartnerCubit, PartnerState>(
                listener: (context, state) {
                  if (state is AddPartnerLoading) {
                    showLoadingWidget(context);
                  } else if (state is AddPartnerLoaded) {
                    hideLoadingWidget(context);
                    if (state.partnerAddModel.success == true) {
                      context
                          .read<PartnerCubit>()
                          .updateList(widget.restaurantData.id.toString());
                      Navigator.pop(context);
                    } else {
                      Fluttertoast.showToast(
                          msg: state.partnerAddModel.message.toString());
                    }
                  } else if (state is AddPartnerError) {
                    hideLoadingWidget(context);
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                        content: Text('Parner Add Error. Please try again!')));
                  } else if (state is UpdatePartnerLoading) {
                    showLoadingWidget(context);
                  } else if (state is UpdatePartnerLoaded) {
                    hideLoadingWidget(context);
                    if (state.partnerUpdateModel.success == true) {
                      context
                          .read<PartnerCubit>()
                          .updateList(widget.restaurantData.id.toString());
                      Navigator.pop(context);
                    } else {
                      Fluttertoast.showToast(
                          msg: state.partnerUpdateModel.message.toString());
                    }
                  } else if (state is UpdatePartnerError) {
                    hideLoadingWidget(context);
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                        content: Text('Parner Add Error. Please try again!')));
                  }
                },
                child: ElevatedButton(
                  onPressed: () async {
                    FocusScope.of(context).unfocus();
                    if (_formKey.currentState!.validate()) {
                      if ((imageUrl?.isEmpty ?? true) && _image == null) {
                        Fluttertoast.showToast(
                            msg: "Add Partner Id Card Document");
                        return;
                      }
                      if ((signUrl?.isEmpty ?? true) && signature == null) {
                        Fluttertoast.showToast(msg: "Add Partner Sign");
                        return;
                      }

                      showDialog(
                        context: context,
                        barrierDismissible: false,
                        builder: (context) => const LoadingWidget(),
                      );

                      if (signature != null) _sign = await download(signature!);

                      await _savePartnerDetails();
                      if (mounted) Navigator.of(context).pop();
                    }
                  },
                  child: const Text('Save'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<Uint8List> exportSignature() async {
    final exportController = SignatureController(
        penStrokeWidth: 2,
        penColor: Colors.red,
        exportBackgroundColor: Colors.grey.shade50,
        points: controller.points);

    final signature = await exportController.toPngBytes();
    exportController.dispose();

    return signature!;
  }
}
