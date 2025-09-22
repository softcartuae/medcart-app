import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/root/get_material_app.dart';
import 'package:get_storage/get_storage.dart';
import 'package:armaan_mini_market/presentation/Language%20Selection/TranslationService.dart';
import 'package:armaan_mini_market/presentation/Products/products_controller.dart';
import 'package:armaan_mini_market/presentation/Skip/Skip.dart';
import 'package:armaan_mini_market/presentation/ggg.dart';
import 'package:armaan_mini_market/routes/app_pages.dart';
import 'package:armaan_mini_market/routes/app_routes.dart';
import 'package:armaan_mini_market/tlr.dart';
import 'package:armaan_mini_market/tstts.dart';
import 'Promotion_Single/Promotion_Single.dart';
import 'firebase.dart';
import 'kkk.dart';
import 'l10n/app_localizations.dart';

Future<void> main() async {
  await GetStorage.init();
  final storage = GetStorage();
  storage.remove('selectedButton');
  WidgetsFlutterBinding.ensureInitialized();
  Get.lazyPut(() => ProductsController());
  await Firebase.initializeApp(
      options: FirebaseOptions(
        apiKey: "AIzaSyCz-cOyLCXi6EcdJT9ZVKSO3IBOUnz8LqU",
        appId: "1:923637485364:android:65ee82c180a36893045f61",
        messagingSenderId: "923637485364",
        projectId: "grocery-4a4ff",
      )
  );
  await FirebaseApi().initNotifications();
  await FirebaseAppCheck.instance.activate(
   androidProvider: AndroidProvider.playIntegrity
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(360, 690),
      minTextAdapt: true,
      splitScreenMode: true,
      child: GetMaterialApp(
        translations: TranslationService(),
        locale: Locale('en'),
        fallbackLocale: Locale('en'),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [
          Locale('ar'),
          Locale('en'),
          Locale('es'),
        ],
        title: 'Flutter Demo',
         // home: PrinterPage(),
         initialRoute: AppRoutes.Splash,
         getPages: AppPages.Lists,
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
