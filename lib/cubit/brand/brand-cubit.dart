import 'dart:io';

import 'package:app/cubit/brand/brand-state.dart';
import 'package:app/models/add_product.dart';
import 'package:app/models/brand-add.dart';
import 'package:app/models/brand-delete.dart';
import 'package:app/models/brand-update.dart';
import 'package:app/models/product-delete.dart';
import 'package:app/models/updae-product.dart';
import 'package:app/repository/category.dart';
import 'package:app/repository/product.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class BrandCubit extends Cubit<BrandState> {
  CategoryAPI categoryAPI;
  ProductAPI productAPI;
  BrandCubit(this.categoryAPI, this.productAPI) : super(BrandInitial());

  add(Map<String, dynamic> req) async {
    try {
      emit(AddBrandLoading());
      AddBrandModel addBrandModel = await categoryAPI.addBrand(req);
      emit(AddBrandLoaded(addBrandModel: addBrandModel));
    } catch (e) {
      emit(AddBrandError());
    }
  }

  select(int value) {
    emit(SelectBrandMenu(index: value));
  }

  update(String id, Map<String, dynamic> req) async {
    try {
      emit(UpdateBrandLoading());
      UpdateBrandModel updateBrandModel =
          await categoryAPI.updateBrand(id, req);
      emit(UpdateBrandLoaded(updateBrandModel: updateBrandModel));
    } catch (e) {
      emit(UpdateBrandError());
    }
  }

  delete(String id) async {
    try {
      emit(DeleteBrandLoading());
      DeleteBrandModel deleteBrandModel = await categoryAPI.deleteBrand(id);
      emit(DeleteBrandLoaded(deleteBrandModel: deleteBrandModel));
    } catch (e) {
      emit(DeleteBrandError());
    }
  }

  addProduct(String catId, String brandId, File? image, String desc,
      String mainCatId) async {
    try {
      emit(AddProductLoading());
      AddProductModel addProductModel =
          await productAPI.add(catId, brandId, image, desc, mainCatId);
      emit(AddProductLoaded(addProductModel: addProductModel));
    } catch (e) {
      emit(AddProductError());
    }
  }

  deleteProduct(String id) async {
    try {
      emit(DeleteProductLoading());
      ProductDeleteModel deleteModel = await productAPI.delete(id);
      emit(DeleteProductLoaded(productDeleteModel: deleteModel));
    } catch (e) {
      emit(DeleteProductError());
    }
  }

  expand(int index, bool expand) {
    emit(BrandInitial());
    emit(ExpandProduct(index: index, expand: expand));
  }

  updateProduct(String id, String catId, String brandId, File? image,
      String desc, String mainCatId) async {
    try {
      emit(UpdateProductLoading());
      UpdateProductModel updateProductModel =
          await productAPI.update(id, catId, brandId, image, desc, mainCatId);
      emit(UpdateProductLoaded(updateProductModel: updateProductModel));
    } catch (e) {
      emit(UpdateProductError());
    }
  }
}
