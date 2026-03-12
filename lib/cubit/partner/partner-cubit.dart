import 'dart:io';

import 'package:app/cubit/partner/partner-state.dart';
import 'package:app/models/delete-partner.dart';
import 'package:app/models/partner-add.dart';
import 'package:app/models/partner-list.dart';
import 'package:app/models/partner-update.dart';
import 'package:app/repository/partner.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class PartnerCubit extends Cubit<PartnerState> {
  PartnerAPI partnerAPI;
  PartnerCubit(this.partnerAPI) : super(PartnerInitial());

  get(String id) async {
    try {
      emit(PartnerLoading());
      PartnerListModel partnerListModel = await partnerAPI.list(id);
      emit(PartnerLoaded(partnerListModel: partnerListModel));
    } catch (e) {
      emit(PartnerError());
    }
  }

  add(
      String resId,
      String partnerName,
      String contactNo,
      File? idProof,
      File? signature,
      String licenseNo,
      String address,
      String sub,
      String postcode,
      String state) async {
    try {
      emit(AddPartnerLoading());
      PartnerAddModel partnerAddModel = await partnerAPI.add(
          resId,
          partnerName,
          contactNo,
          idProof,
          signature,
          licenseNo,
          address,
          sub,
          postcode,
          state);
      emit(AddPartnerLoaded(partnerAddModel: partnerAddModel));
    } catch (e) {
      emit(AddPartnerError());
    }
  }

  updateList(String id) async {
    try {
      emit(PartnerInitial());
      PartnerListModel partnerListModel = await partnerAPI.list(id);
      emit(PartnerLoaded(partnerListModel: partnerListModel));
    } catch (e) {
      emit(PartnerError());
    }
  }

  update(
      String partnerId,
      String resId,
      String partnerName,
      String contactNo,
      File? idProof,
      File? signature,
      String licenseNo,
      String address,
      String sub,
      String postcode,
      String state) async {
    try {
      emit(UpdatePartnerLoading());
      PartnerUpdateModel partnerUpdateModel = await partnerAPI.update(
          partnerId,
          resId,
          partnerName,
          contactNo,
          idProof,
          signature,
          address,
          licenseNo,
          sub,
          postcode,
          state);
      emit(UpdatePartnerLoaded(partnerUpdateModel: partnerUpdateModel));
    } catch (e) {
      emit(UpdatePartnerError());
    }
  }

  delete(String id) async {
    try {
      emit(DeletePartnerLoading());
      DeletePartnerModel deletePartnerModel = await partnerAPI.delete(id);
      emit(DeletePartnerLoaded(deletePartnerModel: deletePartnerModel));
    } catch (e) {
      emit(DeletePartnerError());
    }
  }
}
