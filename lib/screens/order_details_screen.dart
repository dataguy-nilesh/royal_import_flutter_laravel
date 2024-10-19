import 'dart:developer';
import 'dart:io';
import 'package:app/models/main_category_list.dart';
import 'package:app/models/restaurant-list.dart';
import 'package:app/repository/main_category.dart';
import 'package:app/screens/update_order_screen.dart';
import 'package:app/screens/view_resturant_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:app/constants/strings.dart';
import 'package:app/cubit/order/order-cubit.dart';
import 'package:app/cubit/order/order-state.dart';
import 'package:app/models/change-order-status.dart';
import 'package:app/models/delete-category%20copy.dart';
import 'package:app/models/login.dart';
import 'package:app/models/order-list.dart';
import 'package:app/repository/order.dart';
import 'package:app/screens/view_receipt_page.dart';
import 'package:app/utils/invoice_pdf_export.dart';
import 'package:app/utils/pdf_export_utils.dart';
import 'package:app/widgets/loading.dart';
import 'package:app/widgets/status_card.dart';
import 'package:app/widgets/title_widget.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:gap/gap.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import '../constants/enums.dart';
import '../theme/theme_colors.dart';
import 'package:open_filex/open_filex.dart';
import '../utils/session_manager.dart';

class OrderDetailsScreen extends StatefulWidget {
  final OrderData order;
  const OrderDetailsScreen({
    super.key,
    required this.order,
  });

  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  String? type, uid;

  @override
  void initState() {
    getUserType();
    super.initState();
  }

  getUserType() async {
    LoginModel loginModel = await SessionManager().getUser();
    type = loginModel.data!.type;
    uid = loginModel.data!.id.toString();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 1,
        title: const Text("Order Details"),
        actions: [
          if (type?.toLowerCase() ==
              EmpType.admin.getStringValue().toLowerCase())
            IconButton(
              tooltip: "Download & Print Receipt",
              onPressed: () =>
                  // (widget.order?.recieptUrl != null)
                  //     ? _downloadReceipt(context, true)
                  //     :
                  _printReceipt(context),
              icon: const Icon(Icons.receipt),
            )
        ],
      ),
      body: Column(
        children: [
          Card(
            child: InkWell(
              onTap: () async {
                if (type?.toLowerCase() ==
                    EmpType.importer.getStringValue().toLowerCase()) {
                  ResturantDetailsData data = ResturantDetailsData(
                      abnAcn: widget.order.orders?.first.user?.withRestaurant
                          ?.first.abnAcn,
                      address: widget.order.orders?.first.user?.withRestaurant
                          ?.first.address,
                      bImage: widget.order.orders?.first.user?.withRestaurant
                          ?.first.bImage,
                      bYear: widget.order.orders?.first.user?.withRestaurant
                          ?.first.bYear,
                      businessName: widget.order.orders?.first.user
                          ?.withRestaurant?.first.businessName,
                      businessType: widget.order.orders?.first.user
                          ?.withRestaurant?.first.businessType,
                      contractUrl: widget.order.orders?.first.user
                          ?.withRestaurant?.first.contracturl,
                      createdAt: widget.order.orders?.first.user?.withRestaurant
                          ?.first.createdAt,
                      deletedAt: widget.order.orders?.first.user?.withRestaurant
                          ?.first.deletedAt,
                      estMonthlyReq: widget.order.orders?.first.user
                          ?.withRestaurant?.first.estMonthlyReq,
                      id: widget.order.orders?.first.user?.withRestaurant?.first.id,
                      status: widget.order.orders?.first.user?.withRestaurant?.first.status,
                      tradingName: widget.order.orders?.first.user?.withRestaurant?.first.tradingName,
                      updatedAt: widget.order.orders?.first.user?.withRestaurant?.first.updatedAt,
                      userId: widget.order.orders?.first.user?.withRestaurant?.first.userId);

                  Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => RestaurantViewPage(
                          restaurantData: data,
                        ),
                      ));
                }
              },
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Container(
                      // width: SizeConfig.screenWidth * 0.25,
                      // height: SizeConfig.screenHeight * 0.14,
                      margin: const EdgeInsets.all(4),
                      padding: const EdgeInsets.all(10),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                          color: kPrimaryColor,
                          borderRadius: BorderRadius.circular(10)),
                      child: CustomeText(
                        text: DateFormat('dd MMM,\nyyy').format(DateTime.parse(
                            widget.order.orders!.first.createdAt.toString())),
                        color: white,
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const Gap(5),
                    type != null
                        ? Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (type?.toLowerCase() ==
                                        EmpType.admin
                                            .getStringValue()
                                            .toLowerCase() ||
                                    type?.toLowerCase() ==
                                        EmpType.driver
                                            .getStringValue()
                                            .toLowerCase())
                                  // if (order.restaurant?.businessName != null)
                                  CustomeText(
                                    // text: widget.order.orders!.first.user!
                                    //         .withRestaurant!.isNotEmpty
                                    //     ? widget.order.orders!.first.user!
                                    //         .withRestaurant!.first.businessName
                                    //     : '',
                                    text: widget.order.orders!.first.user!
                                            .withRestaurant!.isNotEmpty
                                        ? widget.order.orders!.first.user!
                                            .withRestaurant!.first.businessName
                                            .toString()
                                        : 'NA',
                                    color: darkGrey,
                                    textOverflow: TextOverflow.ellipsis,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w500,
                                  ),
                                const CustomeText(
                                  text: "Order No:",
                                  color: kPrimaryColor,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                                CustomeText(
                                  text: "#${widget.order.receiptNo}",
                                  color: darkGrey,
                                  fontSize: 15,
                                ),
                              ],
                            ),
                          )
                        : const SizedBox(),
                    setStatus(widget.order.orders?.first.status ?? ""),
                    const Gap(10),
                  ],
                ),
              ),
            ),
          ),
          const Gap(10),
          widget.order.orders == null
              ? const SizedBox()
              : Expanded(
                  child: ListView.builder(
                      itemCount: widget.order.orders?.length,
                      itemBuilder: (context, index) {
                        final product = widget.order.orders?[index];
                        return Card(
                          margin: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 5),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8.0),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(4.0),
                            child: Row(
                              children: [
                                // Padding(
                                //   padding: const EdgeInsets.all(4.0),
                                //   child: ClipRRect(
                                //     borderRadius: BorderRadius.circular(10),
                                //     child: Image.network(
                                //       product?.withProducts?.image != null
                                //           ? '${APIConst.productImage}${product?.withProducts?.image?.replaceAll('"', "")}'
                                //           : defualtNoImage,
                                //       height: 80,
                                //       width: 80,
                                //       fit: BoxFit.fill,
                                //       errorBuilder:
                                //           (context, error, stackTrace) =>
                                //               const SizedBox(
                                //         height: 80,
                                //         width: 80,
                                //         child: Icon(
                                //             Icons.image_not_supported_outlined),
                                //       ),
                                //     ),
                                //   ),
                                // ),
                                // const Gap(10),
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.all(5.0),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        CustomeText(
                                          text:
                                              "${product?.withProducts?.withCategory?.brand} ${product?.withProducts?.desc} ${product?.withProducts?.category?.categoryName} (${product?.withProducts?.mainCategory?.mainCategoryName})",
                                          color: black,
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                        ),
                                        // const Gap(5),
                                        // CustomeText(
                                        //   text:
                                        //       "${product?.withProducts?.category?.categoryName} (${product?.withProducts?.category?.categoryType})",
                                        //   color: black,
                                        //   fontSize: 15,
                                        //   fontWeight: FontWeight.w700,
                                        // ),
                                        const Gap(5),
                                        CustomeText(
                                          text: "Qty ${product?.qty}",
                                          color: black,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                        )
                                      ],
                                    ),
                                  ),
                                ),
                                const Gap(10),
                              ],
                            ),
                          ),
                        );
                      }),
                ),
          if (widget.order.orders?.first.status != "Canceled") ...[
            Container(
              padding: const EdgeInsets.all(15),
              color: white,
              child: Column(
                children: [
                  if (type?.toLowerCase() ==
                          EmpType.restaurant.getStringValue().toLowerCase() ||
                      type?.replaceAll(' ', "").toLowerCase() ==
                          EmpType.retailShop.getStringValue().toLowerCase() ||
                      type?.toLowerCase() ==
                          EmpType.wholesaler.getStringValue().toLowerCase())
                    Row(
                      children: (widget.order.orders?.first.status != 'Pending')
                          ? [
                              _printReceiptButton(context),
                            ]
                          : [
                              _cancelOrderButton(context, widget.order),
                              const Gap(10),
                              _editButton(context, widget.order)
                            ],
                    ),
                  if (type?.toLowerCase() ==
                      EmpType.driver.getStringValue().toLowerCase())
                    Row(
                      children: [
                        _printReceiptButton(context),
                      ],
                    ),
                  const Gap(10),
                  if (type?.toLowerCase() ==
                      EmpType.admin.getStringValue().toLowerCase())
                    MyStatusUpdateWidget(
                      order: widget.order,
                    ),
                ],
              ),
            ),
          ]
        ],
      ),
    );
  }

  Expanded _editButton(BuildContext context, OrderData order) {
    return Expanded(
        child: ElevatedButton(
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => UpdateOrderScreen(order: order),
          ),
        );
      },
      child: const Text("Edit Order"),
    ));
  }

  _cancelOrderButton(BuildContext context, OrderData order) {
    return BlocListener<OrderCubit, OrderState>(
      listener: (context, state) {
        if (state is CancelOrderStatusLoading) {
          showLoadingWidget(context);
        } else if (state is CancelOrderStatusLoaded) {
          hideLoadingWidget(context);
          if (state.orderStatusModel.success == true) {
            Navigator.pop(context);
            context.read<OrderCubit>().updateEmpOrderList();
          }
        } else if (state is CanceleOrderStatusError) {
          hideLoadingWidget(context);
          ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Order not canceled..')));
        }
      },
      child: Expanded(
        child: OutlinedButton(
          onPressed: () {
            showDialog(
              context: context,
              builder: (BuildContext context) {
                return AlertDialog(
                  title: const Text('Cancel Order'),
                  content: const Text('Are you sure you want to Cancel Order!'),
                  actions: [
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                      child: const Text('No'),
                    ),
                    TextButton(
                      onPressed: () async {
                        Navigator.pop(context);
                        context.read<OrderCubit>().cancelOrder({
                          'receipt_no': widget.order.receiptNo.toString(),
                          'status': 'Canceled'
                        });
                        // showLoadingWidget(context);
                        // ChangeOrderStatusModel orderStatusModel = await OrderAPI()
                        //     .change({
                        //   'receipt_no': widget.order.receiptNo.toString(),
                        //   'status': 'Canceled'
                        // });
                        // if (mounted) {}
                        // try {
                        //   hideLoadingWidget(context);
                        //   if (orderStatusModel.success == true) {
                        //     Navigator.pop(context);
                        //     context.read<OrderCubit>().updateEmpOrderList();
                        //   }
                        // } catch (e) {
                        //   hideLoadingWidget(context);
                        //   ScaffoldMessenger.of(context).showSnackBar(
                        //       const SnackBar(
                        //           content: Text('Order not canceled..')));
                        // }
                      },
                      child: const Text('Yes'),
                    ),
                  ],
                );
              },
            );
          },
          child: const Text("Cancel"),
        ),
      ),
    );
  }

  _downloadReceipt(context, [bool printR = false]) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const LoadingWidget(),
    );

    if (widget.order.orders?.first.receiptUrl != null) {
      String? path = await download(
          '${APIConst.receipt}${widget.order.orders?.first.receiptUrl}', "pdf");

      Navigator.pop(context);

      if (path == null) {
        Fluttertoast.showToast(msg: "Error");
        return;
      } else {
        OpenFilex.open(path);
        Fluttertoast.showToast(msg: "Receipt Downloaded in folder $path");
      }

      if (printR) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ViewReceiptPage(url: path),
          ),
        );
      }
    }
  }

  _printReceipt(context) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const LoadingWidget(),
    );

    MainCategoryListModel mainCategoryListModel =
        await MainCategoryAPI().list();

    if (mainCategoryListModel.success == true) {
      log("Length : ${mainCategoryListModel.data!.length}");
      var file = await generateInvoice(
        Invoice(
            products: widget.order.orders ?? [],
            customerName: widget.order.orders?.first.user?.fullname ?? '',
            customerAddress: widget
                    .order.orders!.first.user!.withRestaurant!.isNotEmpty
                ? widget.order.orders!.first.user!.withRestaurant!.first.address
                    .toString()
                : '',
            invoiceNumber: widget.order.receiptNo.toString(),
            tax: 0,
            paymentInfo:
                "7 Longitude Ave, Nearabup W.A. 6031 \nPH: (08) 93039443 FAX:(08) 93039443",
            baseColor: PdfColors.grey800,
            accentColor: PdfColors.amber,
            acceptedBy:
                widget.order.orders?.first.acceptedByUser?.fullname ?? '',
            mainCategoryList: mainCategoryListModel.data!,
            acceptedAt: type?.toLowerCase() ==
                    EmpType.driver.getStringValue().toLowerCase()
                ? widget.order.orders?.first.acceptedAt == null
                    ? DateTime.now().toString()
                    : widget.order.orders?.first.acceptedAt.toString()
                : widget.order.orders?.first.status == 'Pending'
                    ? ''
                    : widget.order.orders?.first.acceptedAt == null
                        ? DateTime.now().toString()
                        : widget.order.orders?.first.acceptedAt.toString()),
      );
      print("File : ${file?.path}");
      log("Receipt URL ======> ${widget.order.orders?.first.receiptUrl}");
      try {
        hideLoadingWidget(context);
        if (widget.order.orders?.first.receiptUrl != null) {
          Navigator.pop(context);
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ViewReceiptPage(url: file!.path),
            ),
          );
        } else {
          AddReceiptUrlModel addReceiptUrlModel = await OrderAPI()
              .addReceiptUrl(widget.order.receiptNo.toString(), file);
          if (addReceiptUrlModel.success == true) {
            log(type.toString());
            if (type?.toLowerCase() ==
                    EmpType.driver.getStringValue().toLowerCase() ||
                (type?.toLowerCase() ==
                        EmpType.admin.getStringValue().toLowerCase() &&
                    widget.order.orders?.first.status == 'Confirmed')) {
              ChangeOrderStatusModel orderStatusModel =
                  await OrderAPI().change({
                'receipt_no': widget.order.receiptNo.toString(),
                'status': 'Confirmed',
                'accepted_by': uid.toString()
              });
              log("Call ===================> ${orderStatusModel.toJson()}");
              if (orderStatusModel.success == true) {
                Navigator.pop(context);

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ViewReceiptPage(url: file!.path),
                  ),
                );
              }
            } else {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ViewReceiptPage(url: file!.path),
                ),
              );
            }
          }
        }
      } catch (e) {
        hideLoadingWidget(context);
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Receipt Not downloaded')));
      }
    } else {
      Fluttertoast.showToast(msg: 'Something went wrong. Please try again!');
    }
  }

  Expanded _printReceiptButton(
    BuildContext context,
  ) {
    return Expanded(
      child: (widget.order.orders?.first.receiptUrl != null)
          ? Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _downloadReceipt(context),
                    child: const Text("Download Receipt"),
                  ),
                ),
                const Gap(10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _printReceipt(context),
                    child: const Text("Print Receipt"),
                  ),
                ),
              ],
            )
          : ElevatedButton(
              onPressed: () => _printReceipt(context),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Text('Print Receipt'),
                  Gap(10),
                  Icon(
                    Icons.file_download_outlined,
                    size: 25,
                  )
                ],
              ),
            ),
    );
  }

  Future<String> _uploadInvoiceToFirebase(File? imageFile) async {
    if (imageFile == null) return "";

    final reference = FirebaseStorage.instance.ref().child(
        'partners/${DateTime.now().millisecondsSinceEpoch.toString()}.pdf');
    await reference.putFile(imageFile);
    final downloadUrl = await reference.getDownloadURL();
    return downloadUrl;
  }
}

class MyStatusUpdateWidget extends StatefulWidget {
  final OrderData order;
  const MyStatusUpdateWidget({super.key, required this.order});

  @override
  State<MyStatusUpdateWidget> createState() => _MyStatusUpdateWidgetState();
}

class _MyStatusUpdateWidgetState extends State<MyStatusUpdateWidget> {
  late String status;

  @override
  void initState() {
    status = widget.order.orders?.first.status ?? "Pending";
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        children: [
          Expanded(
            child: DropdownButtonFormField<String>(
              value: status,
              items: ["Pending", "Confirmed", "Canceled"]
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
                status = value ?? "Pending";
              },
            ),
          ),
          const Gap(10),
          BlocListener<OrderCubit, OrderState>(
            listener: (context, state) {
              log(state.toString());
              if (state is ChangeOrderStatusLoading) {
                showLoadingWidget(context);
              } else if (state is ChangeOrderStatusLoaded) {
                hideLoadingWidget(context);
                if (state.orderStatusModel.success == true) {
                  Navigator.pop(context);
                  context.read<OrderCubit>().updateOrderList();
                }
              } else if (state is ChangeOrderStatusError) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text('Status not change. Please try again!')));
              }
            },
            child: FloatingActionButton(
              onPressed: () {
                context.read<OrderCubit>().changeStatus({
                  'receipt_no': widget.order.receiptNo.toString(),
                  'status': status
                });
              },
              child: const Icon(Icons.check),
            ),
          )
        ],
      ),
    );
  }
}
