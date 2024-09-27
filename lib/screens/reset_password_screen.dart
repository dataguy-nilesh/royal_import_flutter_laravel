import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:gap/gap.dart';

import '../constants/image.dart';
import '../constants/size_config.dart';
import '../theme/theme_colors.dart';
import '../widgets/loading.dart';
import 'login_screen.dart';

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  State createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  bool _isResettingPassword = false;

  Future<void> resetPassword() async {
    if (_formKey.currentState?.validate() ?? false) {
      showDialog(
          context: context,
          useSafeArea: true,
          barrierDismissible: false,
          builder: (_) => const LoadingWidget());
      try {
        await FirebaseAuth.instance
            .sendPasswordResetEmail(email: _emailController.text.trim());

        // Show success message to the user
        if (mounted) {
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Reset Password'),
              content: const Text('Password reset email has been sent.'),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.pop(context);
                    Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const LoginScreen(),
                        ),
                        (route) => false);
                  },
                  child: const Text('OK'),
                ),
              ],
            ),
          );
        }
      } catch (e) {
        print('Reset password error: $e');
        Navigator.pop(context);

        // Show an error message to the user
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Reset Password'),
            content: const Text(
                'Failed to send password reset email. Please try again.'),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }

      setState(() {
        _isResettingPassword = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                        }
                        return null;
                      },
                    ),
                    const Gap(30),
                    ElevatedButton(
                      onPressed: _isResettingPassword ? null : resetPassword,
                      child: _isResettingPassword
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
                          : const Text('Reset Password'),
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
