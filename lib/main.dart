import 'package:app/cubit/auth/auth-cubit.dart';
import 'package:app/cubit/banner/banner-cubit.dart';
import 'package:app/cubit/brand/brand-cubit.dart';
import 'package:app/cubit/cart/cart-cubit.dart';
import 'package:app/cubit/category/categry-cubit.dart';
import 'package:app/cubit/contract/contract-cubit.dart';
import 'package:app/cubit/main_category.dart/categry-cubit.dart';
import 'package:app/cubit/order/order-cubit.dart';
import 'package:app/cubit/partner/partner-cubit.dart';
import 'package:app/cubit/restaurant/restaurant-cubit.dart';
import 'package:app/cubit/user/user-cubit.dart';
import 'package:app/repository/auth.dart';
import 'package:app/repository/banner.dart';
import 'package:app/repository/cart.dart';
import 'package:app/repository/category.dart';
import 'package:app/repository/contract.dart';
import 'package:app/repository/main_category.dart';
import 'package:app/repository/partner.dart';
import 'package:app/repository/product.dart';
import 'package:app/repository/restaurant.dart';
import 'package:app/repository/user.dart';
import 'package:app/screens/splash_screen.dart';
import 'package:app/theme/app_theme.dart';
import 'package:app/utils/notification_utils.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:app/repository/order.dart';
import 'package:app/utils/check_internet.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await setupFirebaseMessanging();
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  ConnectivityService? connectivityService;
  ConnectivityResult? _previousResult;

  @override
  void initState() {
    connectivityService = ConnectivityService();

    // navigate();
    super.initState();
  }

  @override
  void dispose() {
    connectivityService?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthCubit>(create: (_) => AuthCubit(AuthAPI())),
        BlocProvider<CategoryCubit>(
            create: (_) => CategoryCubit(CategoryAPI())),
        BlocProvider<BrandCubit>(
            create: (_) => BrandCubit(CategoryAPI(), ProductAPI())),
        BlocProvider<BannerCubit>(create: (_) => BannerCubit(BannerAPI())),
        BlocProvider<UserCubit>(create: (_) => UserCubit(UserAPI())),
        BlocProvider<RestaurantCubit>(
            create: (_) => RestaurantCubit(RestaurantAPI())),
        BlocProvider<ContractCubit>(
            create: (_) => ContractCubit(ContractAPI())),
        BlocProvider<PartnerCubit>(create: (_) => PartnerCubit(PartnerAPI())),
        BlocProvider<OrderCubit>(create: (_) => OrderCubit(OrderAPI())),
        BlocProvider<CartCubit>(create: (_) => CartCubit(CartAPI())),
        BlocProvider<MainCategoryCubit>(
            create: (_) => MainCategoryCubit(MainCategoryAPI())),
      ],
      child: MaterialApp(
          title: 'Royal Imports',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          home: const SplashScreen(),
          builder: (context, child) {
            return StreamBuilder<ConnectivityResult>(
              stream: connectivityService?.connectionStatusStream,
              builder: (context, snapshot) {
                if (snapshot.hasData &&
                    snapshot.data == ConnectivityResult.none) {
                  // No internet connection: show a SnackBar
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('No Internet Connection'),
                        duration: Duration(
                            seconds: 2), // Long duration for persistent message
                        // behavior: SnackBarBehavior.floating,
                        // action: SnackBarAction(
                        //   label: 'Dismiss',
                        //   onPressed: () {
                        //     ScaffoldMessenger.of(context).hideCurrentSnackBar();
                        //   },
                        // ),
                      ),
                    );
                  });
                } else if (snapshot.hasData &&
                    snapshot.data != ConnectivityResult.none) {
                  // Internet connection restored: hide the SnackBar
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    ScaffoldMessenger.of(context).hideCurrentSnackBar();
                  });
                }

                return child!;
              },
            );
          }),
    );
  }
}
