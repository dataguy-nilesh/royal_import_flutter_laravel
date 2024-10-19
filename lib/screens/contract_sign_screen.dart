import 'dart:developer';
import 'dart:io';

import 'package:app/constants/strings.dart';
import 'package:app/cubit/contract/contract-cubit.dart';
import 'package:app/cubit/contract/contract-state.dart';
import 'package:app/cubit/partner/partner-cubit.dart';
import 'package:app/cubit/partner/partner-state.dart';
import 'package:app/cubit/restaurant/restaurant-cubit.dart';
import 'package:app/cubit/restaurant/restaurant-state.dart';
import 'package:app/models/partner-list.dart';
import 'package:app/models/restaurant-list.dart';
import 'package:app/models/user-list.dart';
import 'package:app/screens/home_screen.dart';
import 'package:app/screens/view_products_screen.dart';
import 'package:flutter/material.dart';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';
import 'package:printing/printing.dart';
import 'package:signature/signature.dart';
import 'package:pdf/pdf.dart' as p;

import 'package:app/widgets/title_widget.dart';

import '../constants/image.dart';
import '../models/user.dart';
import '../theme/theme_colors.dart';
import '../utils/pdf_export_utils.dart';
import '../widgets/loading.dart';

class ContractSignScreen extends StatelessWidget {
  final ResturantDetailsData? resDataId;
  final UserData userData;

  const ContractSignScreen({super.key, this.resDataId, required this.userData});

  @override
  Widget build(BuildContext context) {
    GlobalKey key = GlobalKey();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Contract'),
        elevation: 1,
      ),
      body: Contract(key: key, restaurant: resDataId, userData: userData),
    );
  }
}

class Contract extends StatefulWidget {
  final ResturantDetailsData? restaurant;
  final UserData userData;
  const Contract({Key? key, this.restaurant, required this.userData})
      : super(key: key);

  @override
  State<Contract> createState() => _ContractState();
}

class _ContractState extends State<Contract> {
  // RestaurantData? restaurantData;
  final SignatureController controller = SignatureController(
    penStrokeWidth: 2,
    penColor: Colors.red,
  );
  String contract = "";
  User? owner;
  List<PartnerData> partnerData = [];
  bool uploaded = false;
  @override
  void initState() {
    context.read<ContractCubit>().list();
    context.read<PartnerCubit>().updateList(widget.restaurant!.id.toString());
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ContractCubit, ContractState>(
        listener: (context, state) {
      if (state is ContractLoaded) {
        if (state.contractModel.success == true) {
          if (state.contractModel.data!.isNotEmpty) {
            contract = state.contractModel.data!.first.contract!;
          }
        }
      }
    }, builder: (context, state) {
      return BlocConsumer<PartnerCubit, PartnerState>(
          listener: (context, state) {
        if (state is PartnerLoaded) {
          if (state.partnerListModel.success == true) {
            partnerData = state.partnerListModel.data!;
          }
        }
      }, builder: (context, state) {
        return Stack(
          children: [
            ListView(
              padding: const EdgeInsets.all(15),
              children: [
                Image.asset(
                  imageLogo,
                  width: 60,
                  height: 60,
                ),
                const Gap(20),
                const CustomeText(
                  textAlign: TextAlign.center,
                  text:
                      "7 Longitude Ave, Nearabup W.A. 6031 \nPH: (08) 93039443 FAX:(08) 93039443 royal.imports@hotmail.com",
                ),
                const Gap(20),
                Container(
                  height: 50,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    border: Border.all(color: black, width: 1),
                  ),
                  child: const CustomeText(
                    text: "APPLICATION FOR CUSTOMER REGISTRATION",
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Gap(20),
                const CustomeText(
                  text: "Credit terms are strictly net 7 days",
                ),
                const Gap(20),
                Column(
                  children: [
                    buildDetailRow(
                        "Tranding Name", widget.restaurant?.tradingName ?? ""),
                    buildDetailRow("Address of Business",
                        widget.restaurant?.address ?? ""),
                    buildDetailRow(
                        "Business Phone No", widget.userData.contactNo ?? ""),
                    buildDetailRow(
                        "Name of Owner", widget.userData.fullname ?? ""),
                    buildDetailRow(
                        "Business Type", widget.restaurant?.businessType ?? ""),
                    buildDetailRow("Email", widget.userData.email ?? ""),
                    const Gap(20),
                    CustomeText(text: contract.replaceAll("\\n", "\n\n")),
                    const Gap(10),
                    buildDetailRow("Name", widget.userData.fullname ?? ""),
                    buildDetailRow("Date",
                        DateFormat("dd MMM,yyyy").format(DateTime.now())),
                    const CustomeText(text: "Other Partners"),
                    ...(partnerData ?? [])
                        .map(
                          (e) => ListTile(
                            title: Text(e.partnerName ?? ''),
                            trailing: Text(DateFormat("dd MMM,yyyy").format(
                                DateTime.parse(e.updatedAt.toString()))),
                            subtitle: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Gap(10),
                                Image.network(
                                  '${APIConst.signature}${e.signature}',
                                  height: 100,
                                  width: 100,
                                  fit: BoxFit.fill,
                                  errorBuilder: (context, error, stackTrace) =>
                                      const SizedBox(
                                    height: 80,
                                    width: 80,
                                    child: Icon(
                                        Icons.image_not_supported_outlined),
                                  ),
                                )
                              ],
                            ),
                          ),
                        )
                        .toList(),
                    const Gap(60)
                  ],
                )
              ],
            ),
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: BlocConsumer<RestaurantCubit, RestaurantState>(
                  listener: (context, state) {
                if (state is UpdateResturantContractLoading) {
                  showLoadingWidget(context);
                } else if (state is UpdateResturantContractLoaded) {
                  hideLoadingWidget(context);
                  if (state.restaurantUpdateModel.success == true) {
                    uploaded = true;
                    Fluttertoast.showToast(
                        msg: state.restaurantUpdateModel.message.toString());
                    Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const ProductsListScreen()),
                        (route) => false);
                  }
                } else if (state is UpdateResturantContractError) {
                  hideLoadingWidget(context);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text('Contact submission failed.')));
                }
              }, builder: (context, state) {
                return Container(
                  padding: const EdgeInsets.all(15),
                  color: white,
                  child: widget.restaurant?.contractUrl != null || uploaded
                      ? Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () async {
                                  showLoadingWidget(context);

                                  String? path = await download(
                                      '${APIConst.contract}${widget.restaurant!.contractUrl.toString()}',
                                      "pdf");
                                  if (mounted) hideLoadingWidget(context);
                                  Fluttertoast.showToast(
                                      msg:
                                          "Contract Downloaded in local storage : $path");
                                },
                                child: const Text('Download '),
                              ),
                            ),
                            const Gap(10),
                            Expanded(
                              child: ElevatedButton(
                                  onPressed: () async {
                                    showLoadingWidget(context);
                                    final filePath = await download(
                                        '${APIConst.contract}${widget.restaurant!.contractUrl.toString()}',
                                        "pdf");
                                    log(filePath.toString());
                                    if (filePath != null) {
                                      final file = File(filePath);
                                      Uint8List bytes = file.readAsBytesSync();
                                      await Printing.layoutPdf(
                                          onLayout:
                                              (p.PdfPageFormat format) async =>
                                                  bytes);
                                    } else {
                                      Fluttertoast.showToast(
                                          msg:
                                              "Error Openning Document! PLease Try again!");
                                    }
                                    if (mounted) hideLoadingWidget(context);
                                  },
                                  child: const Text("Print")),
                            )
                          ],
                        )
                      : ElevatedButton(
                          onPressed: () async {
                            log(widget.restaurant!.partners.toString());
                            if (widget.restaurant?.partners == null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                      content: Text(
                                          "Make Sure Add Partners with their Signs including you!")));
                              return;
                            }

                            final pdf = await makeContractPdf(
                                contract, widget.userData, widget.restaurant!, partnerData);
                            log(pdf!.path.toString());
                            context.read<RestaurantCubit>().updateContract(
                                widget.restaurant!.id.toString(), pdf);
                          },
                          child: const Text('Submit Contract'),
                        ),
                );
              }),
            )
          ],
        );
      });
    });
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

  Widget buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
          ),
          const Gap(30),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
