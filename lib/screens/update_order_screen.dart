import 'package:app/cubit/order/order-cubit.dart';
import 'package:app/cubit/order/order-state.dart';
import 'package:app/models/order-list.dart';
import 'package:app/models/product.dart';
import 'package:app/models/regular_order_list.dart';
import 'package:app/widgets/loading.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/order.dart';
import '../theme/theme_colors.dart';
import '../widgets/title_widget.dart';

class UpdateOrderScreen extends StatefulWidget {
  final OrderData? order;

  const UpdateOrderScreen({super.key, this.order});

  @override
  State<UpdateOrderScreen> createState() => _UpdateOrderScreenState();
}

class _UpdateOrderScreenState extends State<UpdateOrderScreen> {
  List<Orders> cartList = [];
  late List<Orders> originalCartList;

  final _scrollController = ScrollController();

  @override
  void initState() {
    if (widget.order != null) {
      originalCartList = List.from(widget.order!.orders!);
      cartList = List.from(originalCartList);
    }

    super.initState();
  }

  void resetOrderList() {
    setState(() {
      cartList = List.from(originalCartList); // Reset to original
    });
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 1,
        title: const Text("Edit Regular Order"),
      ),
      body: Column(
        children: [
          Expanded(
              child: ListView.builder(
            itemCount: cartList.length,
            itemBuilder: (context, index) {
              return UpdateOrder(
                cartList[index],
                onChange: (p0) {
                  cartList[index].qty = p0.qty.toString();
                  print(cartList[index].qty);
                  setState(() {});
                },
                onRemove: (p0) {
                  cartList.removeWhere((cartItem) => cartItem.id == p0);
                  setState(() {});
                },
              );
            },
          )),
          const Gap(15),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 15),
            child: Text(
              "Note :- Add Product will not be possible to update the Order, you may have to place the new order.",
              style: TextStyle(color: Colors.red),
            ),
          ),
          BlocListener<OrderCubit, OrderState>(
            listener: (context, state) {
              if (state is UpdateOrderLoading) {
                showLoadingWidget(context);
              } else if (state is UpdateOrderLoaded) {
                hideLoadingWidget(context);
                if (state.updateOrderModel.success == true) {
                  successfulOrderPlaced(context);
                }
              } else if (state is UpdateOrderError) {
                hideLoadingWidget(context);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text('Something went wrong. Please try again!')));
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
                            'id': cart.id
                          };
                        }).toList();

                        context.read<OrderCubit>().updateOrder(
                            widget.order!.receiptNo.toString(), simplifiedList);
                      }
                      // log(cartList.map((e) => e.toJson()).toList().toString());
                      // log(jsonEncode(cartList));
                    },
                    child: const Text("Update Order"),
                  ),
                ],
              ),
            ),
          )
        ],
      ),

      //   );
      // }),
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
              const Text("Your Order Updated Successfully!"),
              const Gap(10),
              OutlinedButton(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pop(context);
                  Navigator.pop(context);
                  context.read<OrderCubit>().updateEmpOrderList();
                },
                child: const Text("Thanks!"),
              )
            ],
          ),
        ),
      ),
    );
  }
}

class UpdateOrder extends StatefulWidget {
  final Orders cart;

  final void Function(RegularOrderData) onChange;
  final Order? order;
  final void Function(int) onRemove;
  const UpdateOrder(
    this.cart, {
    super.key,
    this.order,
    required this.onChange,
    required this.onRemove,
  });

  @override
  State<UpdateOrder> createState() => _UpdateOrderStateRef();
}

class _UpdateOrderStateRef extends State<UpdateOrder> {
  var count = 1;
  Product? product;
  SubCategory? subCategory;
  Brand? brand;

  @override
  void initState() {
    count = int.parse(widget.cart.qty!);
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
                        "${widget.cart.withProducts?.category?.categoryName} (${widget.cart.withProducts?.mainCategory?.mainCategoryName ?? ''}) ",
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
                            widget.onChange(RegularOrderData(
                              id: widget.cart.id,
                              qty: count,
                              // Include any other required fields
                            ));
                            count = qty;
                            setState(() {});
                          }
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

                          widget.onChange(RegularOrderData(
                            id: widget.cart.id,
                            qty: count,
                            // Include any other required fields
                          ));
                          count = qty;
                          setState(() {});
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
                widget.onRemove(widget.cart.id!);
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
