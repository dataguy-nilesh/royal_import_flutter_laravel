import 'package:app/models/contract-add.dart';
import 'package:app/models/contract-update.dart';
import 'package:app/models/contract_details.dart';

abstract class ContractState {}

class ContractInitial extends ContractState {}

class ContractLoading extends ContractState {}

class ContractLoaded extends ContractState {
  ContractModel contractModel;
  ContractLoaded({required this.contractModel});
}

class ContractError extends ContractState {}

class AddContractLoading extends ContractState {}

class AddContractLoaded extends ContractState {
  ContractAddModel contractAddModel;
  AddContractLoaded({required this.contractAddModel});
}

class AddContractError extends ContractState {}

class UpdateContractLoading extends ContractState {}

class UpdateContractLoaded extends ContractState {
  ContractUpdateModel contractUpdateModel;
  UpdateContractLoaded({required this.contractUpdateModel});
}

class UpdateContractError extends ContractState {}
