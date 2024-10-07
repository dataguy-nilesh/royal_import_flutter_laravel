import 'dart:developer';

import 'package:app/cubit/cart/cart-cubit.dart';
import 'package:app/cubit/cart/cart-state.dart';
import 'package:app/cubit/order/order-cubit.dart';
import 'package:app/cubit/order/order-state.dart';
import 'package:app/models/add-remove-qty.dart';
import 'package:app/models/product.dart';
import 'package:app/models/regular_order_list.dart';
import 'package:app/repository/order.dart';
import 'package:app/screens/view_products_screen.dart';
import 'package:app/widgets/loading.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:gap/gap.dart';

import '../constants/image.dart';
import '../models/order.dart';
import '../theme/theme_colors.dart';
import '../widgets/title_widget.dart';

class AddUpdateOrderScreen extends StatefulWidget {
  final Order? order;

  const AddUpdateOrderScreen({super.key, this.order});

  @override
  State<AddUpdateOrderScreen> createState() => _AddUpdateOrderScreenState();
}

class _AddUpdateOrderScreenState extends State<AddUpdateOrderScreen> {
  List<RegularOrderData> cartList = [];

  final _scrollController = ScrollController();

  @override
  void initState() {
    context.read<OrderCubit>().regularOrder();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 1,
        title: Text("${widget.order != null ? "Edit" : ""} Regular Order"),
      ),
      body: BlocConsumer<OrderCubit, OrderState>(listener: (context, state) {
        if (state is RegularOrderLoaded) {
          cartList.clear();
          if (state.regularOrderListModel.success == true) {
            cartList = state.regularOrderListModel.data!;
            log(cartList.length.toString());
          } else {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                content: Text('Something went wrong. Please try again!')));
          }
        } else if (state is RegularOrderError) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
              content: Text('Something went wrong. Please try again!')));
        }
      }, builder: (context, state) {
        if (state is RegularOrderLoading) {
          return const LoadingWidget();
        }
        return Column(
          children: [
            Expanded(
                child: BlocListener<CartCubit, CartState>(
              listener: (context, state) {
                if (state is DeleteCartItemLoading) {
                  showLoadingWidget(context);
                } else if (state is DeleteCartItemLoaded) {
                  hideLoadingWidget(context);
                  if (state.deleteCartModel.success == true) {
                    context.read<OrderCubit>().updateRegularOrderList();
                  } else {
                    Fluttertoast.showToast(
                        msg: state.deleteCartModel.message.toString());
                  }
                } else if (state is DeleteCartItemError) {
                  ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Item not deleted')));
                }
              },
              child: ListView.builder(
                itemCount: cartList.length,
                itemBuilder: (context, index) {
                  return ProductWRef(
                    cartList[index],
                    onChange: (p0) {
                      cartList[index].qty = p0.qty.toString();
                      print(cartList[index].qty);
                      setState(() {});
                    },
                    onRemove: (p0) {},
                  );
                },
              ),
            )),
            BlocListener<OrderCubit, OrderState>(
              listener: (context, state) {
                if (state is AddOrderLoading) {
                  showLoadingWidget(context);
                } else if (state is AddOrderLoaded) {
                  hideLoadingWidget(context);
                  if (state.addOrderModel.success == true) {
                    log(state.addOrderModel.toJson().toString());
                    successfulOrderPlaced(context);
                  }
                } else if (state is AddOrderError) {
                  hideLoadingWidget(context);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content:
                          Text('Something went wrong. Please try again!')));
                }
              },
              child: Container(
                padding: const EdgeInsets.all(15),
                color: white,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ElevatedButton(
                      onPressed: () async {
                        if (cartList.isNotEmpty) {
                          List<Map<String, dynamic>> simplifiedList =
                              cartList.map((cart) {
                            return {
                              'product_id': cart.productId.toString(),
                              'user_id': cart.userId.toString(),
                              'qty': cart.qty.toString(),
                              'receipt_no': DateTime.now()
                                  .millisecondsSinceEpoch
                                  .toString()
                            };
                          }).toList();
                          log(simplifiedList.toList().toString());
                          context.read<OrderCubit>().addOrder(simplifiedList);
                        }
                        // log(cartList.map((e) => e.toJson()).toList().toString());
                        // log(jsonEncode(cartList));
                      },
                      child: Text(
                          '${widget.order != null ? "Save" : "Create"} Order'),
                    ),
                  ],
                ),
              ),
            )
          ],
        );
      }),
      // body: Column(
      //   children: [
      //     Expanded(
      //       child: FutureBuilder<QuerySnapshot<Map<String, dynamic>>>(
      //           future: FirebaseFirestore.instance
      //               .collection('users')
      //               .doc(SessionManager.userId)
      //               .collection("cart")
      //               .get(),
      //           builder: (context, snapshot) {
      //             //
      //             if (!snapshot.hasData) {
      //               return const Center(child: CircularProgressIndicator());
      //             }
      //             //
      //             if (snapshot.data?.docs.isEmpty ?? true) {
      //               return const Center(
      //                 child: Text(
      //                   "Please select your favourite items from All products",
      //                 ),
      //               );
      //             }

      //             final cartItemsRef = (snapshot.data?.docs ?? []);

      //             return ListView(
      //               controller: _scrollController,
      //               children: cartItemsRef
      //                   .map((e) => ProductWRef(
      //                         order: widget.order,
      //                         e,
      //                         onChange: (cartItem) {
      //                           if (cartList.contains(cartItem)) {
      //                             cartList.remove(cartItem);
      //                           }
      //                           cartList.add(cartItem);
      //                         },
      //                         onRemove: (cartItem) {
      //                           cartList.remove(cartItem);
      //                           setState(() {});
      //                         },
      //                         key: UniqueKey(),
      //                       ))
      //                   .toList(),
      //           }),
      //     ),
      //     Container(
      //       padding: const EdgeInsets.all(15),
      //       color: white,
      //       child: Column(
      //         mainAxisSize: MainAxisSize.min,
      //         children: [
      //           ElevatedButton(
      //             onPressed: () async {
      //               showDialog(
      //                 context: context,
      //                 builder: (context) => const LoadingWidget(),
      //                 useSafeArea: true,
      //                 barrierDismissible: false,
      //               );

      //               cartList.removeWhere((element) => element.qty == 0);

      //               final resData = RestaurantData.fromJson(
      //                   (await FirebaseFirestore.instance
      //                           .collection('restaurants')
      //                           .doc(SessionManager.userId)
      //                           .get())
      //                       .data()!);
      //               if (widget.order == null) {
      //                 int id = DateTime.now().millisecondsSinceEpoch;
      //                 FirebaseFirestore.instance
      //                     .collection('orders')
      //                     .doc(id.toString())
      //                     .set(
      //                       Order(
      //                         orderDate: DateTime.now().toIso8601String(),
      //                         receiptNo: id,
      //                         status: "Pending",
      //                         cart: cartList,
      //                         restaurant: resData,
      //                       ).toJson(),
      //                     )
      //                     .then((value) {
      //                   Navigator.pop(context);
      //                   successfulOrderPlaced(context);
      //                 });
      //               } else {
      //                 FirebaseFirestore.instance
      //                     .collection('orders')
      //                     .doc(widget.order!.receiptNo!.toString())
      //                     .update(
      //                         widget.order!.copyWith(cart: cartList).toJson())
      //                     .then((value) {
      //                   Navigator.pop(context);
      //                   successfulOrderEdited(context);
      //                 });
      //               }
      //             },
      //             child:
      //                 Text('${widget.order != null ? "Save" : "Create"} Order'),
      //           ),
      //         ],
      //       ),
      //     )
      //   ],
      // ),
    );
  }

  Future<dynamic> successfulOrderEdited(BuildContext context) {
    return showDialog(
      context: context,
      builder: (context) => Dialog(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CustomeText(
                text: "Success!",
                fontSize: 22,
              ),
              const Gap(10),
              const Icon(
                Icons.check_circle_outline_rounded,
                color: kPrimaryColor,
                size: 80,
              ),
              const Gap(10),
              const Text("Your Order Successfully Edited!"),
              const Gap(10),
              OutlinedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).pop();
                },
                child: const Text("Thanks!"),
              )
            ],
          ),
        ),
      ),
    );
  }

  Future<dynamic> successfulOrderPlaced(BuildContext context) {
    return showDialog(
      context: context,
      builder: (context) => Dialog(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CustomeText(
                text: "Congratulations!",
                fontSize: 22,
              ),
              const Gap(10),
              const Icon(
                Icons.check_circle_outline_rounded,
                color: kPrimaryColor,
                size: 80,
              ),
              const Gap(10),
              const Text("Your Order Placed Successfully!"),
              const Gap(10),
              OutlinedButton(
                onPressed: () => Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(
                    builder: (context) => const ProductsListScreen(),
                  ),
                  (route) => false,
                ),
                child: const Text("Thanks!"),
              )
            ],
          ),
        ),
      ),
    );
  }
}

class ProductW extends StatefulWidget {
  final CartItem product;

  final void Function() remove;
  const ProductW(
    this.product, {
    super.key,
    required this.remove,
  });

  @override
  State<ProductW> createState() => _ProductWState();
}

class _ProductWState extends State<ProductW> {
  var count = 0;

  @override
  void initState() {
    count = widget.product.qty;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      color: count == 0 ? Colors.grey.shade100 : white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8.0),
      ),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.network(
                widget.product.image ?? defualtNoImage,
                height: 80,
                width: 80,
                errorBuilder: (context, error, stackTrace) => const SizedBox(
                  height: 80,
                  width: 80,
                  child: Icon(Icons.image_not_supported_outlined),
                ),
                fit: BoxFit.fill,
              ),
            ),
            const Gap(10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomeText(
                    text: "${widget.product.brand} ${widget.product.name}",
                    color: black,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                  CustomeText(
                    text:
                        "${widget.product.subCategory} (${widget.product.mainCategory}) ",
                    color: black,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                  const Gap(10),
                  Row(
                    children: [
                      const CustomeText(
                        text: "Qty",
                        color: black,
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                      ),
                      const Gap(10),
                      InkWell(
                        onTap: () => setState(() {
                          if (count > 0) {
                            count--;
                          }
                          widget.product.qty = count;
                        }),
                        child: Container(
                          alignment: Alignment.center,
                          height: 30,
                          width: 30,
                          decoration: BoxDecoration(
                            color: count > 0 ? kPrimaryColor : darkGrey,
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: const CustomeText(
                            text: "-",
                            fontSize: 20,
                            color: white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const Gap(10),
                      CustomeText(
                        text: count.toString(),
                        color: black,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                      const Gap(10),
                      InkWell(
                        onTap: () => setState(() {
                          count++;
                          widget.product.qty = count;
                        }),
                        child: Container(
                          alignment: Alignment.center,
                          height: 30,
                          width: 30,
                          decoration: BoxDecoration(
                              color: count > 0 ? kPrimaryColor : darkGrey,
                              borderRadius: BorderRadius.circular(5)),
                          child: const CustomeText(
                            text: "+",
                            color: white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            InkWell(
              onTap: widget.remove,
              child: const CircleAvatar(
                radius: 12,
                child: Icon(Icons.close, size: 15, color: white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProductWRef extends StatefulWidget {
  final RegularOrderData cart;

  final void Function(RegularOrderData) onChange;
  final Order? order;
  final void Function(CartItem) onRemove;
  const ProductWRef(
    this.cart, {
    super.key,
    this.order,
    required this.onChange,
    required this.onRemove,
  });

  @override
  State<ProductWRef> createState() => _ProductWStateRef();
}

class _ProductWStateRef extends State<ProductWRef> {
  var count = 1;
  Product? product;
  SubCategory? subCategory;
  Brand? brand;

  @override
  void initState() {
    count = widget.cart.qty;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      color: count == 0 ? Colors.grey.shade100 : white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8.0),
      ),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ClipRRect(
            //   borderRadius: BorderRadius.circular(10),
            //   child: Image.network(
            //     widget.cart.withProducts != null
            //         ? '${APIConst.productImage}${widget.cart.withProducts?.image}'
            //         : defualtNoImage,
            //     height: 80,
            //     width: 80,
            //     errorBuilder: (context, error, stackTrace) => const SizedBox(
            //       height: 80,
            //       width: 80,
            //       child: Icon(Icons.image_not_supported_outlined),
            //     ),
            //     fit: BoxFit.fill,
            //   ),
            // ),
            // const Gap(10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomeText(
                    // text: "",
                    text:
                        "${widget.cart.withProducts?.withCategory?.brand ?? ""} ${widget.cart.withProducts?.desc ?? ""}",
                    color: black,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                  CustomeText(
                    // text: "",
                    text:
                        "${widget.cart.withProducts?.category?.categoryName} (${widget.cart.withProducts?.withCategory?.mainCategory?.mainCategoryName ?? ''}) ",
                    color: black,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                  const Gap(10),
                  Row(
                    children: [
                      const CustomeText(
                        text: "Qty",
                        color: black,
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                      ),
                      const Gap(10),
                      InkWell(
                        // onTap: () => setState(() {
                        //   if (count > 0) {
                        //     count--;
                        //   }
                        //   product?.qty = count;
                        //   widget.onChange(
                        //     CartItem(
                        //       brand: brand?.name ?? "",
                        //       mainCategory: subCategory?.mainCategory ?? "",
                        //       subCategory: subCategory?.name ?? "",
                        //       name: product?.name ?? "",
                        //       id: product?.id ?? "",
                        //       image: product?.image ?? "",
                        //       qty: count,
                        //     ),
                        //   );

                        // }),

                        onTap: () async {
                          if (count == 0) {
                          } else {
                            int qty = --count;
                            AddRemoveQtyModel addRemoveQtyModel =
                                await OrderAPI().addRemove({
                              'id': widget.cart.id.toString(),
                              'qty': qty.toString()
                            });
                            if (addRemoveQtyModel.success == true) {
                              widget.onChange(RegularOrderData(
                                id: widget.cart.id,
                                qty: count,
                                // Include any other required fields
                              ));
                              count = addRemoveQtyModel.data!.qty!;
                              setState(() {});
                            }
                          }

                          // if (count == 0) {
                          // } else {
                          //   int qty = --count;
                          //   widget.onChange(RegularOrderData(
                          //     id: widget.cart.id,
                          //     qty: count,
                          //     // Include any other required fields
                          //   ));
                          //   count = qty;
                          //   setState(() {});
                          // }
                        },
                        child: Container(
                          alignment: Alignment.center,
                          height: 30,
                          width: 30,
                          decoration: BoxDecoration(
                            color: count > 0 ? kPrimaryColor : darkGrey,
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: const CustomeText(
                            text: "-",
                            fontSize: 20,
                            color: white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const Gap(10),
                      CustomeText(
                        text: count.toString(),
                        color: black,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                      const Gap(10),
                      InkWell(
                        onTap: () async {
                          int qty = ++count;
                          AddRemoveQtyModel addRemoveQtyModel = await OrderAPI()
                              .addRemove({
                            'id': widget.cart.id.toString(),
                            'qty': qty.toString()
                          });
                          if (addRemoveQtyModel.success == true) {
                            widget.onChange(RegularOrderData(
                              id: widget.cart.id,
                              qty: count,
                              // Include any other required fields
                            ));
                            count = addRemoveQtyModel.data!.qty!;
                            setState(() {});
                          }

                          // int qty = ++count;

                          // widget.onChange(RegularOrderData(
                          //   id: widget.cart.id,
                          //   qty: count,
                          //   // Include any other required fields
                          // ));
                          // count = qty;
                          // setState(() {});
                        },
                        child: Container(
                          alignment: Alignment.center,
                          height: 30,
                          width: 30,
                          decoration: BoxDecoration(
                              color: count > 0 ? kPrimaryColor : darkGrey,
                              borderRadius: BorderRadius.circular(5)),
                          child: const CustomeText(
                            text: "+",
                            color: white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            InkWell(
              onTap: () {
                context.read<CartCubit>().deleteCart(widget.cart.id.toString());
              },
              child: const CircleAvatar(
                radius: 12,
                child: Icon(Icons.close, size: 15, color: white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
