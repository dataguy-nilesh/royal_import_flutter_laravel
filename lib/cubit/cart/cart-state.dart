import 'package:app/models/cart-delete.dart';

abstract class CartState {}

class CartInitial extends CartState {}

class DeleteCartItemLoading extends CartState {}

class DeleteCartItemLoaded extends CartState {
  DeleteCartModel deleteCartModel;
  DeleteCartItemLoaded({required this.deleteCartModel});
}

class DeleteCartItemError extends CartState {}

class CartLoading extends CartState {
  final String loadingProductId;

  CartLoading(this.loadingProductId);
}

class CartUpdated extends CartState {
  final String productId;
  final bool isProductSelected;

  CartUpdated(this.productId, this.isProductSelected);
}
