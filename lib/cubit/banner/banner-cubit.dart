import 'dart:io';

import 'package:app/cubit/banner/banner-state.dart';
import 'package:app/models/banner-add.dart';
import 'package:app/models/banner-delete.dart';
import 'package:app/models/banner-list.dart';
import 'package:app/repository/banner.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class BannerCubit extends Cubit<BannerState> {
  BannerAPI bannerAPI;
  BannerCubit(this.bannerAPI) : super(BannerInitial());

  add(File? image) async {
    try {
      emit(AddBannerLoading());
      AddBannerModel addBannerModel = await bannerAPI.addBanner(image);
      emit(AddBannerLoaded(addBannerModel: addBannerModel));
    } catch (e) {
      emit(AddBannersError());
    }
  }

  list() async {
    try {
      emit(BannerLoading());
      BannerListModel bannerListModel = await bannerAPI.list();

      emit(BannerLoaded(bannerListModel: bannerListModel));
    } catch (e) {
      emit(BannersError());
    }
  }

  updateList() async {
    try {
      emit(BannerInitial());
      BannerListModel bannerListModel = await bannerAPI.list();

      emit(BannerLoaded(bannerListModel: bannerListModel));
    } catch (e) {
      emit(BannersError());
    }
  }

  delete(String id) async {
    try {
      emit(DeleteBannerLoading());
      DeleteBannerModel deleteBannerModel = await bannerAPI.delete(id);

      emit(DeleteBannerLoaded(deleteBannerModel: deleteBannerModel));
    } catch (e) {
      emit(DeleteBannersError());
    }
  }
}
