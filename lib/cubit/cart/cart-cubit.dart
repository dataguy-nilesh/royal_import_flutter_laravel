import 'package:app/cubit/cart/cart-state.dart';
import 'package:app/models/cart-delete.dart';
import 'package:app/repository/cart.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CartCubit extends Cubit<CartState> {
  CartAPI cartAPI;
  CartCubit(this.cartAPI) : super(CartInitial());

  deleteCart(String cartId) async {
    try {
      emit(DeleteCartItemLoading());
      DeleteCartModel deleteCartModel = await cartAPI.delete(cartId);
      emit(DeleteCartItemLoaded(deleteCartModel: deleteCartModel));
    } catch (e) {
      emit(DeleteCartItemError());
    }
  }
}
