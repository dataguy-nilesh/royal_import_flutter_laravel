import 'package:app/constants/enums.dart';
import 'package:app/cubit/auth/ath-state.dart';
import 'package:app/cubit/auth/auth-cubit.dart';
import 'package:app/screens/login_screen.dart';
import 'package:app/utils/session_manager.dart';
import 'package:app/widgets/loading.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import '../constants/image.dart';
import '../constants/size_config.dart';

import '../theme/theme_colors.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  EmpType loginType = EmpType.importer;
  bool rememberMe = false;
  bool passSecure = true;
  bool confirmPassSecure = true;
  bool isLoading = false;
  final TextEditingController _businessTypeController =
      TextEditingController(text: "Restaurant");
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _contactNoController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  Future<void> registerUser() async {
    if (_formKey.currentState?.validate() ?? false) {
      FocusScope.of(context).unfocus();
      Map<String, dynamic> req = {
        'fullname': _usernameController.text,
        'email': _emailController.text,
        'contactNo': _contactNoController.text,
        'password': _passwordController.text,
        'type': _businessTypeController.text
      };
      context.read<AuthCubit>().signUp(req);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                Image.asset(
                  imageLogo,
                  width: 150,
                  fit: BoxFit.fill,
                ),
                const Gap(25),
                Text(
                  "Sign Up",
                  style: Theme.of(context).textTheme.displayMedium,
                ),
                const Gap(30),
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
                const Gap(12),
                TextFormField(
                  controller: _emailController,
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
                const Gap(12),
                TextFormField(
                  controller: _contactNoController,
                  maxLength: 15,
                  keyboardType: TextInputType.phone,
                  decoration:
                      const InputDecoration(labelText: 'Contact Number'),
                  validator: (value) {
                    if ((value?.length ?? 0) < 6) {
                      return 'Please enter a contact number';
                    }
                    return null;
                  },
                ),
                const Gap(12),
                // DropdownButtonFormField<EmpType>(
                //   value: loginType,
                //   items: EmpType.values
                //       .where((e) => e != EmpType.admin)
                //       .map((e) => DropdownMenuItem(
                //             value: e,
                //             child: Text(e.getStringValue()),
                //           ))
                //       .toList(),
                //   style: const TextStyle(fontSize: 16, color: black),
                //   decoration: const InputDecoration(
                //     labelText: 'Select Type',
                //     contentPadding: EdgeInsets.symmetric(horizontal: 10),
                //   ),
                //   onChanged: (value) {
                //     loginType = value ?? EmpType.driver;
                //   },
                // ),
                DropdownButtonFormField<String>(
                  value: _businessTypeController.text,
                  items: ["Restaurant", "Retail Shop", "Wholesaler"]
                      .map((e) => DropdownMenuItem(
                            value: e,
                            child: Text(e),
                          ))
                      .toList(),
                  style: const TextStyle(fontSize: 16, color: black),
                  decoration: const InputDecoration(
                    labelText: 'Select Type',
                    contentPadding: EdgeInsets.symmetric(horizontal: 10),
                  ),
                  onChanged: (value) {
                    _businessTypeController.text = value ?? "Pending";
                  },
                ),
                const Gap(12),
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
                      return 'Please enter a password (Min 6 Character)';
                    }
                    return null;
                  },
                ),
                const Gap(12),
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
                          color:
                              confirmPassSecure ? kPrimaryColor : Colors.grey,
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
                // Row(
                //   children: [
                //     Checkbox(
                //       value: rememberMe,
                //       onChanged: (value) {
                //         setState(() {
                //           rememberMe = value ?? false;
                //         });
                //         // rememberMe.value = value ?? false;
                //       },
                //     ),
                //     const Text('Remember Me'),
                //   ],
                // ),
                const Gap(30),
                BlocConsumer<AuthCubit, AuthState>(listener: (context, state) {
                  if (state is SignUpLoading) {
                    showDialog(
                        context: context,
                        useSafeArea: true,
                        barrierDismissible: false,
                        builder: (_) => const LoadingWidget());
                  } else if (state is SignUpLoaded) {
                    Navigator.pop(context);

                    if (state.registrationModel.success!) {
                      SessionManager().setUserId(
                          state.registrationModel.data!.id.toString());
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const LoginScreen()),
                        (route) => false,
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text(
                              state.registrationModel.message.toString())));
                    }
                  } else if (state is SignUpError) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                        content:
                            Text('Registration failed. Please try again!')));
                  }
                }, builder: (context, state) {
                  return ElevatedButton(
                    onPressed: isLoading ? null : registerUser,
                    child: isLoading
                        ? Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text(
                                'Loading',
                                style: TextStyle(color: white),
                              ),
                              Padding(
                                padding: const EdgeInsets.only(left: 15),
                                child: SizedBox(
                                  height: SizeConfig.screenHeight * 0.03,
                                  width: SizeConfig.screenWidth * 0.06,
                                  child: const CircularProgressIndicator(
                                    color: Colors.white,
                                  ),
                                ),
                              )
                            ],
                          )
                        : const Text('Sign Up'),
                  );
                }),
                const Gap(20.0),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(
                              builder: (_) => const LoginScreen())),
                      child: RichText(
                        text: const TextSpan(
                          text: 'Already a member?  ',
                          style: TextStyle(
                            color: darkGrey,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                          children: [
                            TextSpan(
                              text: 'Log In',
                              style: TextStyle(
                                color: kPrimaryColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            )
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
