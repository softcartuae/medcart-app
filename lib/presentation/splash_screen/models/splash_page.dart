import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../data/apiClient/api.dart';
import '../controller/splash_controller.dart';

class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: GetBuilder<SplashController>(
        init: SplashController(), // Instantiates and registers SplashController
        builder: (splashController) {
          if (splashController.splashData != null) {
            return CachedNetworkImage(
              imageUrl:
                  '${Api.ImageUrl}/screen_images/${splashController.splashData!.screenImage}',
              width: double.infinity,
              height: double.infinity,
              fit: BoxFit.fill,
              placeholder: (context, url) => Center(
                child: Image.asset(
                  'assets/appicon_foreground.png',
                  width: 150.w,
                  height: 150.h,
                ),
              ),
              errorWidget: (context, url, error) => Center(
                child: Image.asset(
                  'assets/appicon_foreground.png',
                  width: 150.w,
                  height: 150.h,
                ),
              ),
            );
          } else {
            return Center(
              child: Image.asset(
                'assets/appicon_foreground.png',
                width: 150.w,
                height: 150.h,
              ),
            );
          }
        },
      ),
    );
  }
}
