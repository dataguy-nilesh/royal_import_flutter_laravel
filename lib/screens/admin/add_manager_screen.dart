import 'package:app/constants/enums.dart';
import 'package:app/cubit/user/user-cubit.dart';
import 'package:app/cubit/user/user-state.dart';
import 'package:app/models/login.dart';
import 'package:app/models/user-list.dart';
import 'package:app/utils/extensions.dart';
import 'package:app/widgets/loading.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

import '../../theme/theme_colors.dart';
import '../../utils/session_manager.dart';

class AddManagerScreen extends StatefulWidget {
  final UserData? user;
  final bool isDriver;
  const AddManagerScreen({super.key, this.user, required this.isDriver});

  @override
  State createState() => _AddManagerScreenState();
}

class _AddManagerScreenState extends State<AddManagerScreen> {
  final _formKey = GlobalKey<FormState>();
  LoginModel? loginUserModel;
  bool rememberMe = false;
  bool passSecure = true;
  bool confirmPassSecure = true;
  EmpType loginType = EmpType.driver;
  Status status = Status.in_verification;
  bool isLoading = false;

  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _contactNoController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  @override
  void initState() {
    if (widget.user != null) {
      _usernameController.text = widget.user?.fullname ?? "";
      _emailController.text = widget.user?.email ?? "";
      _contactNoController.text = widget.user?.contactNo ?? "";
      loginType = widget.user!.type != null
          ? getEmpTypeFromString(widget.user!.type!)
          : widget.isDriver
              ? EmpType.driver
              : EmpType.restaurant;
      status = widget.user!.status != null
          ? getStatusFromString(widget.user!.status!)
          : Status.in_verification;
    } else {
      loginType = widget.isDriver ? EmpType.driver : EmpType.restaurant;
    }
    getUserData();
    super.initState();
  }

  getUserData() async {
    loginUserModel = await SessionManager().getUser();
    setState(() {});
  }

  Future<void> registerUser() async {
    if (_formKey.currentState?.validate() ?? false) {
      if (widget.user == null) {
        context.read<UserCubit>().add({
          'fullname': _usernameController.text,
          'type': loginType.getStringValue().toLowerCase(),
          'email': _emailController.text,
          'contactNo': _contactNoController.text,
          'password': _passwordController.text,
          'status': status.getStringValue().toLowerCase()
        });
      } else {
        context.read<UserCubit>().updateUser(widget.user!.id.toString(), {
          'fullname': _usernameController.text,
          'type': loginType.getStringValue().toLowerCase(),
          'email': _emailController.text,
          'contactNo': _contactNoController.text,
          'status': status.getStringValue().toLowerCase()
        });
      }
      // try {
      //   showDialog(
      //       context: context,
      //       useSafeArea: true,
      //       barrierDismissible: false,
      //       builder: (_) => const LoadingWidget());

      // } catch (e) {
      //   // Handle registration errors
      //   print('Registration error: $e');
      //   if (mounted) Navigator.pop(context);

      //   // Show an error message to the user
      //   ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      //     content: Text('Registration failed. Please try again.  $e'),
      //   ));
      // }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: widget.isDriver
            ? Text("${widget.user == null ? 'Add' : 'Edit'} User")
            : Text(
                "${widget.user == null ? 'Add' : "Edit"} Customer",
              ),
      ),
      body: SafeArea(
        child: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    const Gap(20),
                    TextFormField(
                      controller: _emailController,
                      enabled: widget.user == null,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp('[a-z0-9@.]')),
                      ],
                      decoration: const InputDecoration(labelText: 'Email'),
                      validator: (value) {
                        if (value?.isEmpty ?? true) {
                          return 'Please enter an email';
                        }
                        return null;
                      },
                    ),
                    const Gap(10),
                    TextFormField(
                      controller: _usernameController,
                      decoration: const InputDecoration(labelText: 'Username'),
                      validator: (value) {
                        if (value?.isEmpty ?? true) {
                          return 'Please enter a username';
                        }
                        return null;
                      },
                    ),
                    const Gap(10),
                    TextFormField(
                      controller: _contactNoController,
                      keyboardType: TextInputType.phone,
                      decoration:
                          const InputDecoration(labelText: 'Contact Number'),
                      validator: (value) {
                        if (value?.isEmpty ?? true) {
                          return 'Please enter a contact number';
                        }
                        return null;
                      },
                    ),
                    const Gap(10),
                    if (widget.user == null) ...[
                      TextFormField(
                        controller: _passwordController,
                        decoration: InputDecoration(
                          labelText: 'Password',
                          suffixIcon: GestureDetector(
                            onTap: () {
                              setState(() {
                                passSecure = !passSecure;
                              });
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 15),
                              child: Icon(
                                Icons.remove_red_eye,
                                color: passSecure ? kPrimaryColor : Colors.grey,
                              ),
                            ),
                          ),
                        ),
                        obscureText: passSecure,
                        validator: (value) {
                          if ((value?.length ?? 0) < 6) {
                            return 'Please enter a valid password (Min 6 Character)';
                          }
                          return null;
                        },
                      ),
                      const Gap(10),
                      TextFormField(
                        controller: _confirmPasswordController,
                        decoration: InputDecoration(
                          labelText: 'Confirm Password',
                          suffixIcon: GestureDetector(
                            onTap: () {
                              setState(() {
                                confirmPassSecure = !confirmPassSecure;
                              });
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 15),
                              child: Icon(
                                Icons.remove_red_eye,
                                color: confirmPassSecure
                                    ? kPrimaryColor
                                    : Colors.grey,
                              ),
                            ),
                          ),
                        ),
                        obscureText: confirmPassSecure,
                        validator: (value) {
                          if ((value?.length ?? 0) < 6) {
                            return 'Please confirm your password (Min 6 Character)';
                          }
                          if (value != _passwordController.text) {
                            return 'Passwords do not match';
                          }
                          return null;
                        },
                      ),
                      const Gap(5),
                    ],
                    const Gap(10),
                    if (loginUserModel?.data?.type?.toLowerCase() ==
                        EmpType.admin.getStringValue().toLowerCase()) ...[
                      DropdownButtonFormField<EmpType>(
                        value: loginType,
                        items: widget.isDriver
                            ? EmpType.values
                                .where((element) => element == EmpType.driver)
                                .map((e) => DropdownMenuItem(
                                      value: e,
                                      child: Text(
                                          e.getStringValue().toCapitalized()),
                                    ))
                                .toList()
                            : EmpType.values
                                .where((e) =>
                                    e != EmpType.admin &&
                                    e != EmpType.importer &&
                                    e != EmpType.driver)
                                .map((e) => DropdownMenuItem(
                                      value: e,
                                      child: Text(
                                          e.getStringValue().toCapitalized()),
                                    ))
                                .toList(),
                        style: const TextStyle(fontSize: 16, color: black),
                        decoration: InputDecoration(
                          labelText: widget.isDriver
                              ? 'Select Type'
                              : 'Select Customer Type',
                          contentPadding:
                              const EdgeInsets.symmetric(horizontal: 10),
                        ),
                        onChanged: (value) {
                          loginType = value ?? EmpType.driver;
                        },
                      ),
                      const Gap(20),
                      DropdownButtonFormField<Status>(
                        value: status,
                        items: Status.values
                            .map((e) => DropdownMenuItem(
                                  value: e,
                                  child: Text(e.getStringValue()),
                                ))
                            .toList(),
                        style: const TextStyle(fontSize: 16, color: black),
                        decoration: const InputDecoration(
                          labelText: 'Select Status',
                          contentPadding: EdgeInsets.symmetric(horizontal: 10),
                        ),
                        onChanged: (value) {
                          status = value ?? Status.in_verification;
                        },
                      ),
                      const Gap(20),
                    ],
                    BlocListener<UserCubit, UserState>(
                      listener: (context, state) {
                        if (state is AddUserLoading) {
                          showLoadingWidget(context);
                        } else if (state is AddUserLoaded) {
                          Navigator.pop(context);
                          if (state.addUserModel.success!) {
                            Navigator.pop(context);
                            context.read<UserCubit>().updateList();
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                content: Text(
                                    state.addUserModel.message.toString())));
                          }
                        } else if (state is AddUserError) {
                          ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text(
                                      'Add user failed. Please try again!')));
                        }
                        if (state is UpdateUserLoading) {
                          showLoadingWidget(context);
                        } else if (state is UpdateUserLoaded) {
                          Navigator.pop(context);
                          if (state.updateUserModel.success!) {
                            Navigator.pop(context);
                            context.read<UserCubit>().updateList();
                            context.read<UserCubit>().details(
                                state.updateUserModel.data!.id.toString());
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                content: Text(
                                    state.updateUserModel.message.toString())));
                          }
                        } else if (state is UpdateUserError) {
                          ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text(
                                      'Add user failed. Please try again!')));
                        }
                      },
                      child: ElevatedButton(
                        onPressed: registerUser,
                        child: Text(widget.user == null ? 'Add' : "Update"),
                      ),
                    ),
                    const Gap(16.0),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
