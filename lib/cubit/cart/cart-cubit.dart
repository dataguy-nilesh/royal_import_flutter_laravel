import 'dart:developer';

import 'package:app/cubit/cart/cart-state.dart';
import 'package:app/models/cart-add.dart';
import 'package:app/models/cart-delete.dart';
import 'package:app/models/cart-list.dart';
import 'package:app/models/cart-remove.dart';
import 'package:app/models/login.dart';
import 'package:app/repository/cart.dart';
import 'package:app/utils/session_manager.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CartCubit extends Cubit<CartState> {
  CartAPI cartAPI;
  Map<String, bool> selectedProducts = {};
  CartCubit(this.cartAPI) : super(CartInitial());

  deleteCart(String cartId, String productId) async {
    try {
      emit(DeleteCartItemLoading());
      // checkProductInCart(productId);
      DeleteCartModel deleteCartModel = await cartAPI.delete(cartId);
      emit(DeleteCartItemLoaded(deleteCartModel: deleteCartModel));
      checkProductInCart(productId);
    } catch (e) {
      emit(DeleteCartItemError());
    }
  }

  // Future<void> checkProductInCart(String productId) async {
  //   LoginModel loginModel = await SessionManager().getUser();
  //   String uid = loginModel.data!.id.toString();
  //   CartListModel cartListModel = await CartAPI().list();
  //   if (cartListModel.success == true && cartListModel.data != null) {
  //     bool isInCart = cartListModel.data!.any((element) =>
  //         element.userId.toString() == uid &&
  //         element.productId.toString() == productId);
  //     selectedProducts[productId] = isInCart;
  //     emit(CartUpdated(isProductSelected: isInCart));
  //   } else {
  //     emit(CartUpdated(isProductSelected: false));
  //   }
  // }

  // // Add product to cart
  // Future<void> addProductToCart(String productId, String mainCategoryId) async {
  //   emit(CartLoading());
  //   try {
  //     LoginModel loginModel = await SessionManager().getUser();
  //     String uid = loginModel.data!.id.toString();
  //     AddCartModel addCartModel = await CartAPI()
  //         .add(uid.toString(), productId.toString(), mainCategoryId.toString());
  //     if (addCartModel.success == true) {
  //       selectedProducts[productId] = true;
  //       checkProductInCart(productId);
  //     } else {
  //       emit(CartUpdated(isProductSelected: false));
  //     }
  //   } catch (e) {
  //     emit(CartUpdated(isProductSelected: false));
  //   }
  // }

  // // Remove product from cart
  // Future<void> removeProductFromCart(String productId) async {
  //   emit(CartLoading());
  //   try {
  //     RemoveCartModel removeCartModel =
  //         await CartAPI().remove(productId.toString());
  //     if (removeCartModel.success == true) {
  //       selectedProducts[productId] = false;
  //       checkProductInCart(productId);
  //     } else {
  //       emit(CartUpdated(
  //           isProductSelected: false)); // Still selected if removal failed
  //     }
  //   } catch (e) {
  //     emit(CartUpdated(isProductSelected: false));
  //   }
  // }

  Future<void> checkProductInCart(String productId) async {
    LoginModel loginModel = await SessionManager().getUser();
    String uid = loginModel.data!.id.toString();
    CartListModel cartListModel = await CartAPI().list();
    log("=============> ${productId.toString()}");
    if (cartListModel.success == true && cartListModel.data != null) {
      // Check if the product is already in the cart
      bool isInCart = cartListModel.data!.any((element) =>
          element.userId.toString() == uid &&
          element.productId.toString() == productId);

      selectedProducts[productId] = isInCart;
      emit(CartUpdated(productId, isInCart));
    } else {
      selectedProducts[productId] = false;
      emit(CartUpdated(productId, false));
    }
  }

  // Add product to cart
  Future<void> addProductToCart(String productId, String mainCategoryId) async {
    emit(CartLoading(productId));
    try {
      LoginModel loginModel = await SessionManager().getUser();
      String uid = loginModel.data!.id.toString();
      AddCartModel addCartModel = await CartAPI()
          .add(uid.toString(), productId.toString(), mainCategoryId.toString());

      if (addCartModel.success == true) {
        selectedProducts[productId] = true;
        checkProductInCart(productId);
      } else {
        emit(CartUpdated(productId, false));
      }
    } catch (e) {
      emit(CartUpdated(productId, false));
    }
  }

  // Remove product from cart
  Future<void> removeProductFromCart(String productId) async {
    emit(CartLoading(productId));
    try {
      RemoveCartModel removeCartModel =
          await CartAPI().remove(productId.toString());

      if (removeCartModel.success == true) {
        selectedProducts[productId] = false;
        //  checkProductInCart(productId);
        emit(CartUpdated(productId, false)); // Sti
      } else {
        emit(CartUpdated(productId, true)); // Still selected if removal failed
      }
    } catch (e) {
      emit(CartUpdated(productId, true));
    }
  }

  // Check if a specific product is selected
  bool isProductSelected(String productId) {
    return selectedProducts[productId] ?? false;
  }
}
