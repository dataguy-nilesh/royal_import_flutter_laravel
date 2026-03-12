import 'package:app/models/banner-add.dart';
import 'package:app/models/banner-delete.dart';
import 'package:app/models/banner-list.dart';

abstract class BannerState {}

class BannerInitial extends BannerState {}

class AddBannerLoading extends BannerState {}

class AddBannerLoaded extends BannerState {
  final AddBannerModel addBannerModel;
  AddBannerLoaded({required this.addBannerModel});
}

class AddBannersError extends BannerState {}

class BannerLoading extends BannerState {}

class BannerLoaded extends BannerState {
  final BannerListModel bannerListModel;
  BannerLoaded({required this.bannerListModel});
}

class BannersError extends BannerState {}

class DeleteBannerLoading extends BannerState {}

class DeleteBannerLoaded extends BannerState {
  final DeleteBannerModel deleteBannerModel;
  DeleteBannerLoaded({required this.deleteBannerModel});
}

class DeleteBannersError extends BannerState {}
