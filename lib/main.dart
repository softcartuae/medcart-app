
import 'package:fishing_tackles/routes/App_Pages.dart';
import 'package:fishing_tackles/routes/App_Routes.dart';
import 'package:fishing_tackles/tst.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get_navigation/src/root/get_material_app.dart';
import 'dart:async';
import 'package:flutter/services.dart';

void main() {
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
        title: 'Flutter Demo',
<<<<<<< HEAD
        home: ViewPage(),
        // initialRoute: AppRoutes.Splash,
=======
        // home: ViewPage(),
        initialRoute: AppRoutes.Splash,
>>>>>>> 62550bef9380fb58beec11283df4e252d18c8fc0
        getPages: AppPages.Lists,
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}