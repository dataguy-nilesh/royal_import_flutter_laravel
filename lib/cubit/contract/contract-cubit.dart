import 'package:app/cubit/contract/contract-state.dart';
import 'package:app/models/contract-add.dart';
import 'package:app/models/contract-update.dart';
import 'package:app/models/contract_details.dart';
import 'package:app/repository/contract.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ContractCubit extends Cubit<ContractState> {
  ContractAPI contractAPI;
  ContractCubit(this.contractAPI) : super(ContractInitial());

  add(String text) async {
    try {
      emit(AddContractLoading());
      ContractAddModel contractAddModel = await contractAPI.add(text);
      emit(AddContractLoaded(contractAddModel: contractAddModel));
    } catch (e) {
      emit(AddContractError());
    }
  }

  update(String id, String text) async {
    try {
      emit(UpdateContractLoading());
      ContractUpdateModel contractUpdateModel =
          await contractAPI.update(id, text);
      emit(UpdateContractLoaded(contractUpdateModel: contractUpdateModel));
    } catch (e) {
      emit(UpdateContractError());
    }
  }

  list() async {
    try {
      emit(ContractLoading());
      ContractModel contractModel = await contractAPI.details();
      emit(ContractLoaded(contractModel: contractModel));
    } catch (e) {
      emit(ContractError());
    }
  }
}
