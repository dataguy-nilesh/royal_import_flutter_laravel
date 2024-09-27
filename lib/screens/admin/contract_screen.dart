import 'package:app/constants/size_config.dart';
import 'package:app/cubit/contract/contract-cubit.dart';
import 'package:app/cubit/contract/contract-state.dart';
import 'package:app/models/contract_details.dart';
import 'package:app/widgets/loading.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:gap/gap.dart';

class ContractScreen extends StatefulWidget {
  const ContractScreen({super.key});

  @override
  State<ContractScreen> createState() => _ContractScreenState();
}

class _ContractScreenState extends State<ContractScreen> {
  var controller = TextEditingController();
  ContractModel? contractModel;

  @override
  void initState() {
    context.read<ContractCubit>().list();

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Contract Terms"),
      ),
      body: BlocConsumer<ContractCubit, ContractState>(
          listener: (context, state) {
        if (state is AddContractLoading) {
          showLoadingWidget(context);
        } else if (state is AddContractLoaded) {
          hideLoadingWidget(context);
          if (state.contractAddModel.success == true) {
            context.read<ContractCubit>().list();
            Fluttertoast.showToast(
                msg: state.contractAddModel.message.toString());
          } else {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text(state.contractAddModel.message.toString())));
          }
        } else if (state is AddContractError) {
          hideLoadingWidget(context);
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
              content: Text('Something went wrong. Please try again!')));
        } else if (state is UpdateContractLoading) {
          showLoadingWidget(context);
        } else if (state is UpdateContractLoaded) {
          hideLoadingWidget(context);
          if (state.contractUpdateModel.success == true) {
            Fluttertoast.showToast(
                msg: state.contractUpdateModel.message.toString());
          } else {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text(state.contractUpdateModel.message.toString())));
          }
        } else if (state is UpdateContractError) {
          hideLoadingWidget(context);
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
              content: Text('Something went wrong. Please try again!')));
        } else if (state is ContractLoaded) {
          if (state.contractModel.success == true) {
            contractModel = state.contractModel;

            if (contractModel!.data!.isNotEmpty) {
              controller.text = contractModel!.data!.first.contract.toString();
            }
          }
        }
      }, builder: (context, state) {
        return Column(
          children: [
            const Gap(10),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextField(
                  decoration: const InputDecoration(label: Text("Content")),
                  controller: controller,
                  minLines: SizeConfig.screenHeight ~/ 35,
                  maxLines: SizeConfig.screenHeight ~/ 35,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: ElevatedButton(
                onPressed: _deleteCategory,
                child: const Text("Save"),
              ),
            )
          ],
        );
      }),
    );
  }

  _deleteCategory() async {
    FocusScope.of(context).unfocus();
    if (contractModel!.data!.isEmpty) {
      context.read<ContractCubit>().add(controller.text);
    } else {
      context
          .read<ContractCubit>()
          .update(contractModel!.data!.first.id.toString(), controller.text);
    }
  }
}
