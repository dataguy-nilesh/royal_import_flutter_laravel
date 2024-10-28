import 'package:app/constants/image.dart';
import 'package:app/cubit/auth/ath-state.dart';
import 'package:app/cubit/auth/auth-cubit.dart';
import 'package:app/screens/admin/admin_home_screen.dart';
import 'package:app/screens/manager/manager_home_screen.dart';
import 'package:app/screens/register_screen.dart';
import 'package:app/screens/reset_password_screen.dart';
import 'package:app/screens/view_products_screen.dart';
import 'package:app/utils/session_manager.dart';
import 'package:app/widgets/loading.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';

import '../theme/theme_colors.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  bool rememberMe = false;
  bool passSecure = true;
  bool isLoading = false;
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  var superadminEmail = "";
  var superadminPassword = "";

  Future<void> loginUser() async {
    if (_formKey.currentState!.validate()) {
      // showDialog(
      //   context: context,
      //   builder: (_) => const LoadingWidget(),
      //   useSafeArea: true,
      //   barrierDismissible: false,
      // );
      FocusScope.of(context).unfocus();
      Map<String, dynamic> req = {
        'userinfo': _emailController.text,
        'password': _passwordController.text
      };
      if (rememberMe) {
        SessionManager.instance.setRemmberUser({
          "email": _emailController.text.trim(),
          "password": _passwordController.text,
        });
      }
      context.read<AuthCubit>().login(req);
    }
  }

  @override
  void initState() {
    getRememberUser();
    super.initState();
  }

  getRememberUser() async {
    Map<String, dynamic> isRemember = await SessionManager().getRemmberUser();
    if (isRemember.isNotEmpty) {
      _emailController.text = isRemember['email'];
      _passwordController.text = isRemember['password'];
      rememberMe = true;
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(15.0),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                Image.asset(
                  imageLogo,
                  width: 150,
                  fit: BoxFit.fill,
                ),
                const Gap(30),
                Image.asset(
                  loginImg,
                  width: 250,
                  height: 220,
                  fit: BoxFit.fill,
                ),
                const Gap(20),
                Text(
                  "Log In",
                  style: Theme.of(context).textTheme.displayMedium,
                ),
                const Gap(20),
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
                const Gap(10),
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
                      return 'Please enter a value password (Min 6 Character)';
                    }
                    return null;
                  },
                ),
                Row(
                  children: [
                    Checkbox(
                      value: rememberMe,
                      onChanged: (value) {
                        setState(() {
                          rememberMe = value ?? false;
                        });
                        // rememberMe.value = value ?? false;
                      },
                    ),
                    const Text('Remember Me'),
                    const Spacer(),
                    TextButton(
                      onPressed: () {
                        // Implement your "Forgot Password" logic

                        Navigator.of(context).push(MaterialPageRoute(
                            builder: (_) => const ForgetPasswordScreen()));
                      },
                      child: Text(
                        'Forgot Password?',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ),
                  ],
                ),
                // TextButton(
                //   onPressed: () => Navigator.of(context).push(
                //       MaterialPageRoute(builder: (_) => const RegisterPage())),
                //   child: const Text("Register"),
                // )
                const Gap(10),
                BlocConsumer<AuthCubit, AuthState>(listener: (context, state) {
                  if (state is LoginLoading) {
                    showDialog(
                      context: context,
                      builder: (_) => const LoadingWidget(),
                      useSafeArea: true,
                      barrierDismissible: false,
                    );
                  } else if (state is LoginLoaded) {
                    Navigator.pop(context);
                    if (state.loginModel.success!) {
                      SessionManager.instance.saveUser(state.loginModel);
                      SessionManager().setUserId(
                          state.loginModel.data?.id.toString() ?? '');
                      SessionManager()
                          .setAPIToken(state.loginModel.data?.token ?? '');
                      Navigator.pushAndRemoveUntil(context,
                          MaterialPageRoute(builder: (_) {
                        switch (state.loginModel.data?.type?.toLowerCase()) {
                          case 'admin':
                            return const AdminDashboard();
                          case 'retail shop':
                            return const ProductsListScreen();
                          case 'restaurant':
                            return const ProductsListScreen();
                          case 'wholesaler':
                            return const ProductsListScreen();
                          case 'driver':
                            return const ManagerDashboard();
                          default:
                            throw Exception('Unknown employee type');
                        }
                      }), (route) => false);
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text(state.loginModel.message.toString())));
                    }
                  } else if (state is LoginError) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                        content: Text('Login failed. Please try again!')));
                  }
                }, builder: (context, state) {
                  return ElevatedButton(
                    onPressed: isLoading ? null : loginUser,
                    child: const Text('Login'),
                  );
                }),
                const Gap(16.0),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(
                              builder: (_) => const RegisterPage())),
                      child: RichText(
                        text: const TextSpan(
                          text: 'New user?  ',
                          style: TextStyle(
                            color: darkGrey,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                          children: [
                            TextSpan(
                              text: 'Create an Account',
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
      // floatingActionButton: FloatingActionButton(
      //   onPressed: loginUser,
      //   child: const Icon(Icons.check),
      // ),
    );
  }
}
