import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../data/apiClient/api.dart';
import '../controller/splash_controller.dart';

class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    final SplashController splashController = Get.put(SplashController());

    return Scaffold(
      backgroundColor: Colors.white,
      body: FutureBuilder(
        future: splashController.fetchSplashImage(),
        builder: (context, snapshot) {
          if (splashController.splashData != null) {
            return CachedNetworkImage(
              imageUrl:
                  '${Api.ImageUrl}/screen_images/${splashController.splashData!.screenImage}',
              width: double.infinity,
              height: double.infinity,
              fit: BoxFit.fill,
              placeholder: (context, url) => const SizedBox(), // No loader
              errorWidget: (context, url, error) =>
                  const SizedBox(), // No error message
            );
          } else {
            return Center(
                child:
                    const CircularProgressIndicator()); // Return empty widget
          }
        },
      ),
    );
  }
}
