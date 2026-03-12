import 'package:app/constants/image.dart';
import 'package:app/cubit/auth/ath-state.dart';
import 'package:app/cubit/auth/auth-cubit.dart';
import 'package:app/screens/login_screen.dart';
import 'package:app/theme/theme_colors.dart';
import 'package:app/widgets/loading_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:gap/gap.dart';

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final formKey = GlobalKey<FormState>();
  final otpController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  bool showpsw = true, showconfpsw = true;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    // mainAxisSize: MainAxisSize.min,
                    // crossAxisAlignment: CrossAxisAlignment.stretch,
                    // mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset(
                        imageLogo,
                        width: 150,
                        fit: BoxFit.fill,
                      ),
                      const Gap(20),
                      Text(
                        'Reset Your Password',
                        style: Theme.of(context).textTheme.displayMedium,
                      ),
                      const Gap(16.0),
                      Text(
                        'To reset your password, enter the OTP code sent to your email, and set a new password below.',
                        style: Theme.of(context).textTheme.labelSmall,
                        textAlign: TextAlign.center,
                      ),
                      const Gap(20),
                      TextFormField(
                        controller: otpController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'OTP'),
                        validator: (value) {
                          if (value!.isEmpty) {
                            return 'Please enter the OTP';
                          }
                          // Add OTP validation logic if needed
                          return null;
                        },
                      ),
                      const Gap(16.0),
                      TextFormField(
                        controller: passwordController,
                        decoration: InputDecoration(
                          labelText: 'Password',
                          suffixIcon: Padding(
                            padding: const EdgeInsets.all(15),
                            child: GestureDetector(
                              onTap: () {
                                showpsw = !showpsw;
                                setState(() {});
                              },
                              child: Icon(
                                Icons.remove_red_eye,
                                color: showpsw ? kPrimaryColor : Colors.grey,
                              ),
                            ),
                          ),
                        ),
                        obscureText: showpsw,
                        validator: (value) {
                          if (value!.isEmpty) {
                            return 'Please enter a password';
                          }
                          // Add password validation logic if needed
                          return null;
                        },
                      ),
                      const Gap(16.0),

                      // Confirm Password Input
                      TextFormField(
                        controller: confirmPasswordController,
                        decoration: InputDecoration(
                          labelText: 'Confirm Password',
                          suffixIcon: Padding(
                            padding: const EdgeInsets.all(15),
                            child: GestureDetector(
                              onTap: () {
                                setState(() {
                                  showconfpsw = !showconfpsw;
                                });
                              },
                              child: Icon(
                                Icons.remove_red_eye,
                                color:
                                    showconfpsw ? kPrimaryColor : Colors.grey,
                              ),
                            ),
                          ),
                        ),
                        obscureText: showconfpsw,
                        validator: (value) {
                          if (value!.isEmpty) {
                            return 'Please confirm your password';
                          }
                          if (value != passwordController.text) {
                            return 'Passwords do not match';
                          }
                          return null;
                        },
                      ),
                      const Gap(30),

                      // Reset Button
                      BlocListener<AuthCubit, AuthState>(
                        listener: (context, state) {
                          if (state is ResetPswLoading) {
                            showLoadingDialog(context: context);
                          } else if (state is ResetPswLoaded) {
                            Navigator.pop(context);
                            if (state.resetPswModel.success == true) {
                              Fluttertoast.showToast(
                                  msg: state.resetPswModel.message.toString());
                              Navigator.pushAndRemoveUntil(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const LoginScreen(),
                                  ),
                                  (route) => false);
                            } else {
                              Fluttertoast.showToast(
                                  msg: state.resetPswModel.message.toString());
                            }
                          } else if (state is ResetPswError) {
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text(
                                        'Something went wrong. Please try again.')));
                          }
                        },
                        child: ElevatedButton(
                          onPressed: () {
                            if (formKey.currentState!.validate()) {
                              // Clear the form fields

                              context.read<AuthCubit>().reset(
                                  otpController.text,
                                  passwordController.text,
                                  confirmPasswordController.text);
                              FocusScope.of(context).unfocus();
                            }
                          },
                          child: const Text('Reset'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
