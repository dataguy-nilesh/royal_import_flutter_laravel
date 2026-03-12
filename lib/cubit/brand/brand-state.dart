import 'package:app/models/add_product.dart';
import 'package:app/models/brand-add.dart';
import 'package:app/models/brand-delete.dart';
import 'package:app/models/brand-update.dart';
import 'package:app/models/product-delete.dart';
import 'package:app/models/updae-product.dart';

abstract class BrandState {}

class BrandInitial extends BrandState {}

class AddBrandLoading extends BrandState {}

class AddBrandLoaded extends BrandState {
  AddBrandModel addBrandModel;
  AddBrandLoaded({required this.addBrandModel});
}

class AddBrandError extends BrandState {}

class SelectBrandMenu extends BrandState {
  int index;
  SelectBrandMenu({required this.index});
}

class UpdateBrandLoading extends BrandState {}

class UpdateBrandLoaded extends BrandState {
  UpdateBrandModel updateBrandModel;
  UpdateBrandLoaded({required this.updateBrandModel});
}

class UpdateBrandError extends BrandState {}

class DeleteBrandLoading extends BrandState {}

class DeleteBrandLoaded extends BrandState {
  DeleteBrandModel deleteBrandModel;
  DeleteBrandLoaded({required this.deleteBrandModel});
}

class DeleteBrandError extends BrandState {}

class AddProductLoading extends BrandState {}

class AddProductLoaded extends BrandState {
  final AddProductModel addProductModel;
  AddProductLoaded({required this.addProductModel});
}

class AddProductError extends BrandState {}

class DeleteProductLoading extends BrandState {}

class DeleteProductLoaded extends BrandState {
  final ProductDeleteModel productDeleteModel;
  DeleteProductLoaded({required this.productDeleteModel});
}

class DeleteProductError extends BrandState {}

class ExpandProduct extends BrandState {
  final int index;
  final bool expand;
  ExpandProduct({required this.index, required this.expand});
}

class UpdateProductLoading extends BrandState {}

class UpdateProductLoaded extends BrandState {
  final UpdateProductModel updateProductModel;
  UpdateProductLoaded({required this.updateProductModel});
}

class UpdateProductError extends BrandState {}
