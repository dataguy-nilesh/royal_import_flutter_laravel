import 'package:app/constants/size_config.dart';
import 'package:app/models/check_login_status.dart';
import 'package:app/models/login.dart';
import 'package:app/repository/auth.dart';
import 'package:app/screens/admin/admin_home_screen.dart';
import 'package:app/screens/login_screen.dart';
import 'package:app/screens/manager/manager_home_screen.dart';
import 'package:app/screens/view_products_screen.dart';
import 'package:flutter/material.dart';

import '../utils/session_manager.dart';

// Replace with your login screen file

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    navigateToLogin();
  }

  void navigateToLogin() async {
    try {
      CheckLoginStatusModel checkLoginStatusModel =
          await AuthAPI().checkStatus();

      if (checkLoginStatusModel.status == true) {
        LoginModel loginModel = await SessionManager().getUser();

        if (loginModel != null) {
          SessionManager().setUserId(loginModel.data?.id.toString() ?? '');
          if (mounted) {
            Navigator.pushAndRemoveUntil(context,
                MaterialPageRoute(builder: (_) {
              switch (loginModel.data?.type?.toLowerCase()) {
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
          }
        } else {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const LoginScreen()),
            (route) => false,
          );
        }
      }
    } catch (e) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig.init(context);
    return Scaffold(
      body: Center(
        child: Image.asset(
          'assets/images/logo.png',
          width: 250,
        ),
      ),
    );
  }
}
