// ignore_for_file: non_constant_identifier_names

import 'package:armaan_mini_market/routes/App_Routes.dart';
import 'package:get/get.dart';

import '../presentation/Language Selection/language_selection.dart';
import '../presentation/bottomnav/page/bottom_nav.dart';
import '../presentation/sign_in_screen/page/login_page.dart';
import '../presentation/sign_up_screen/page/signup_page.dart';
import '../presentation/splash_screen/models/splash_page.dart';


class AppPages {
  static var Lists = [
    GetPage(
      name: AppRoutes.Splash,
      page: () => SplashPage(),
    ),
    GetPage(
      name: AppRoutes.Login,
      page: () => LoginPage(),
    ),
    GetPage(
      name: AppRoutes.SignUp,
      page: () => SignupPage(),
    ),
    GetPage(
      name: AppRoutes.BottomNav,
      page: () => CustomBottomNavBar(),
    ),  GetPage(
      name: AppRoutes.Language,
      page: () => WelcomePage(),
    ),
  ];
}
