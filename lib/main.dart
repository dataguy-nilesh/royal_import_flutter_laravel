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
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:app/repository/order.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await setupFirebaseMessanging();
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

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
      ),
    );
  }
}
