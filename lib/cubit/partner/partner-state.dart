import 'package:app/models/delete-partner.dart';
import 'package:app/models/partner-add.dart';
import 'package:app/models/partner-list.dart';
import 'package:app/models/partner-update.dart';

abstract class PartnerState {}

class PartnerInitial extends PartnerState {}

class PartnerLoading extends PartnerState {}

class PartnerLoaded extends PartnerState {
  PartnerListModel partnerListModel;
  PartnerLoaded({required this.partnerListModel});
}

class PartnerError extends PartnerState {}

class AddPartnerLoading extends PartnerState {}

class AddPartnerLoaded extends PartnerState {
  PartnerAddModel partnerAddModel;
  AddPartnerLoaded({required this.partnerAddModel});
}

class AddPartnerError extends PartnerState {}

class UpdatePartnerLoading extends PartnerState {}

class UpdatePartnerLoaded extends PartnerState {
  PartnerUpdateModel partnerUpdateModel;
  UpdatePartnerLoaded({required this.partnerUpdateModel});
}

class UpdatePartnerError extends PartnerState {}

class DeletePartnerLoading extends PartnerState {}

class DeletePartnerLoaded extends PartnerState {
  DeletePartnerModel deletePartnerModel;
  DeletePartnerLoaded({required this.deletePartnerModel});
}

class DeletePartnerError extends PartnerState {}
