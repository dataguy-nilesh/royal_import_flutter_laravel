import 'package:app/models/cart-delete.dart';

abstract class CartState {}

class CartInitial extends CartState {}

class DeleteCartItemLoading extends CartState {}

class DeleteCartItemLoaded extends CartState {
  DeleteCartModel deleteCartModel;
  DeleteCartItemLoaded({required this.deleteCartModel});
}

class DeleteCartItemError extends CartState {}

class CartLoading extends CartState {}

class CartUpdated extends CartState {
  final bool isProductSelected;

  CartUpdated({required this.isProductSelected});
}
