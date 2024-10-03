import 'package:app/cubit/auth/ath-state.dart';
import 'package:app/cubit/auth/auth-cubit.dart';
import 'package:app/screens/reset_password.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:gap/gap.dart';

import '../constants/image.dart';
import '../theme/theme_colors.dart';
import '../widgets/loading.dart';
import 'login_screen.dart';

class ForgetPasswordScreen extends StatefulWidget {
  const ForgetPasswordScreen({super.key});

  @override
  State createState() => _ForgetPasswordScreenState();
}

class _ForgetPasswordScreenState extends State<ForgetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final bool _isResettingPassword = false;

  Future<void> resetPassword() async {
    if (_formKey.currentState?.validate() ?? false) {
      context.read<AuthCubit>().send(_emailController.text);
      FocusScope.of(context).unfocus(); // showDialog(
      //     context: context,
      //     useSafeArea: true,
      //     barrierDismissible: false,
      //     builder: (_) => const LoadingWidget());
      // try {
      //   await FirebaseAuth.instance
      //       .sendPasswordResetEmail(email: _emailController.text.trim());

      //   // Show success message to the user
      //   if (mounted) {
      //     showDialog(
      //       context: context,
      //       builder: (context) => AlertDialog(
      //         title: const Text('Reset Password'),
      //         content: const Text('Password reset email has been sent.'),
      //         actions: [
      //           TextButton(
      //             onPressed: () {
      //               Navigator.pop(context);
      //               Navigator.pop(context);
      //               Navigator.pushAndRemoveUntil(
      //                   context,
      //                   MaterialPageRoute(
      //                     builder: (context) => const LoginScreen(),
      //                   ),
      //                   (route) => false);
      //             },
      //             child: const Text('OK'),
      //           ),
      //         ],
      //       ),
      //     );
      //   }
      // } catch (e) {
      //   print('Reset password error: $e');
      //   Navigator.pop(context);

      //   // Show an error message to the user
      //   showDialog(
      //     context: context,
      //     builder: (context) => AlertDialog(
      //       title: const Text('Reset Password'),
      //       content: const Text(
      //           'Failed to send password reset email. Please try again.'),
      //       actions: [
      //         TextButton(
      //           onPressed: () {
      //             Navigator.pop(context);
      //           },
      //           child: const Text('OK'),
      //         ),
      //       ],
      //     ),
      //   );
      // }

      // setState(() {
      //   _isResettingPassword = false;
      // });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  // mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      imageLogo,
                      width: 150,
                      fit: BoxFit.fill,
                    ),
                    const Gap(20),
                    Text(
                      "Reset Your Password",
                      style: Theme.of(context).textTheme.displayMedium,
                    ),
                    Text(
                      "Type in your registerd email address to reset password",
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                    const Gap(30),
                    TextFormField(
                      controller: _emailController,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp('[a-z0-9@.]')),
                      ],
                      decoration: const InputDecoration(labelText: 'Email'),
                      validator: (value) {
                        if (value?.isEmpty ?? true) {
                          return 'Please enter an email';
                        } else if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
                            .hasMatch(value ?? "")) {
                          return 'Please enter a valid email address';
                        }
                        return null;
                      },
                    ),
                    const Gap(30),
                    BlocListener<AuthCubit, AuthState>(
                      listener: (context, state) {
                        if (state is ForgetPswLoading) {
                          showLoadingWidget(context);
                        } else if (state is ForgetPswLoaded) {
                          Navigator.pop(context);
                          if (state.emailSendModel.success == true) {
                            Fluttertoast.showToast(
                                msg: state.emailSendModel.message.toString());
                            Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) =>
                                        const ResetPasswordScreen()));
                          } else {
                            Fluttertoast.showToast(
                                msg: state.emailSendModel.message.toString());
                          }
                        } else if (state is ForgetPswError) {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text(
                                      'Something went wrong. Email not send..')));
                        }
                      },
                      child: ElevatedButton(
                        onPressed: resetPassword,
                        child: const Text('Reset Password'),
                      ),
                    ),
                    // const Gap(16.0),
                    const Spacer(),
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
          ],
        ),
      ),
    );
  }
}
