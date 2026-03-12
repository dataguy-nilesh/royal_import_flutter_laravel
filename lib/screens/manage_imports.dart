import 'package:app/constants/enums.dart';
import 'package:app/cubit/user/user-cubit.dart';
import 'package:app/cubit/user/user-state.dart';
import 'package:app/models/user-list.dart';
import 'package:app/screens/admin/add_manager_screen.dart';
import 'package:app/theme/theme_colors.dart';
import 'package:app/utils/extensions.dart';
import 'package:app/widgets/generic_action_card.dart';
import 'package:app/widgets/loading.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ManageImportsScreen extends StatefulWidget {
  const ManageImportsScreen({super.key});

  @override
  State<ManageImportsScreen> createState() => _ManageImportsScreenState();
}

class _ManageImportsScreenState extends State<ManageImportsScreen> {
  List<UserData> list = [];

  @override
  void initState() {
    context.read<UserCubit>().list();
    super.initState();
  }

  Future<void> _onRefresh() async {
    await context.read<UserCubit>().list();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          elevation: 1,
          title: const Text("Manage Customer"),
        ),
        floatingActionButton: FloatingActionButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AddManagerScreen(
                    isDriver: false,
                  ),
                ),
              );
            },
            child: const Icon(Icons.add)),
        body: BlocConsumer<UserCubit, UserState>(listener: (context, state) {
          if (state is UserListLoaded) {
            if (state.userListModel.success!) {
              list = state.userListModel.data!;
            } else {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text('Something went wrong. Please try again!')));
            }
          } else if (state is UserListError) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                content: Text('Something went wrong. Please try again!')));
          } else if (state is DeleteUserLoading) {
            showLoadingWidget(context);
          } else if (state is DeleteUserLoaded) {
            Navigator.pop(context);
            if (state.deleteUserModel.success!) {
              context.read<UserCubit>().updateList();
            } else {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text('Something went wrong. Please try again!')));
            }
          } else if (state is DeleteUserError) {
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                content: Text('Something went wrong. Please try again!')));
          }
        }, builder: (context, state) {
          if (state is UserListLoading) {
            return const LoadingWidget();
          }
          return RefreshIndicator(
            onRefresh: _onRefresh,
            child: list.isEmpty
                ? const Center(child: Text('No Data'))
                : ListView.builder(
                    itemCount: list
                        .where((user) =>
                            user.type?.toLowerCase() !=
                                EmpType.driver.getStringValue() &&
                            user.type?.toLowerCase() !=
                                EmpType.admin.getStringValue())
                        .length,
                    itemBuilder: (context, index) {
                      final user = list
                          .where((user) =>
                              user.type?.toLowerCase() !=
                                  EmpType.driver.getStringValue() &&
                              user.type?.toLowerCase() !=
                                  EmpType.admin.getStringValue())
                          .toList()[index];
                      Status? status =
                          statusFromString(user.status!.toLowerCase());
                      return GenericActionCard(
                        onEdit: () =>
                            Navigator.of(context).push(MaterialPageRoute(
                          builder: (context) => AddManagerScreen(
                            user: user,
                            isDriver: false,
                          ),
                        )),
                        onDeleteConfirm: () async {
                          context
                              .read<UserCubit>()
                              .deleteUser(user.id.toString());
                        },
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            minRadius: 25,
                            maxRadius: 25,
                            child: Text(
                              user.fullname![0].toCapitalized(),
                              style: const TextStyle(
                                fontSize: 20,
                                color: white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          title: Text(user.fullname!.toCapitalized()),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(user.contactNo ?? ''),
                              Text(
                                '${user.type!.toCapitalized()} (${user.withRestaurant!.isEmpty ? 'NA' : user.withRestaurant!.first.businessName.toString()})',
                              ),
                            ],
                          ),
                          trailing: getUserStatus(status!),
                        ),
                      );
                    },
                  ),
          );
        }));
  }

  getUserStatus(Status status) {
    switch (status) {
      case Status.in_verification:
        return Text(status.getStringValue().toCapitalized(),
            style: const TextStyle(
                color: Colors.blue, fontWeight: FontWeight.w700));
      case Status.active:
        return Text(status.getStringValue().toCapitalized(),
            style: const TextStyle(
                color: Colors.green, fontWeight: FontWeight.w700));
      case Status.inactive:
        return Text(status.getStringValue().toCapitalized(),
            style: const TextStyle(
                color: Colors.orange, fontWeight: FontWeight.w700));
      case Status.rejected:
        return Text(status.getStringValue().toCapitalized(),
            style: const TextStyle(
                color: Colors.red, fontWeight: FontWeight.w700));
    }
  }

  Status? statusFromString(String statusString) {
    switch (statusString.toLowerCase()) {
      case 'in_verification':
        return Status.in_verification;
      case 'active':
        return Status.active;
      case 'inactive':
        return Status.inactive;
      case 'rejected':
        return Status.rejected;
      default:
        return null; // Handle invalid status
    }
  }
}
