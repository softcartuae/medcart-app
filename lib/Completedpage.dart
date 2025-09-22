import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:armaan_mini_market/main.dart';
import 'package:lottie/lottie.dart';
import 'package:armaan_mini_market/presentation/bottomnav/page/bottom_nav.dart';

class Completedpage extends StatelessWidget {
  const Completedpage({super.key});

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        GetStorage().write('status', '0');
        Get.offAll( CustomBottomNavBar());
        return false;
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              GetStorage().write('status', '0');
              Get.offAll( CustomBottomNavBar());
            },
          ),
          title: const Text(''),
          backgroundColor: Colors.white,
          elevation: 0,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 250.w,
                height: 220.h,
                child: Lottie.asset(
                  'assets/ordeerlotty.json',
                  fit: BoxFit.contain,
                  repeat: true,
                  animate: true,
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(Icons.error, color: Colors.red);
                  },
                ),
              )
                  .animate()
                  .fadeIn(duration: 600.ms)
                  .slideY(begin: 1, end: 0, duration: 800.ms),
              const SizedBox(height: 30),
              const Text(
                'Order Confirmed!',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ).animate().fadeIn(duration: 800.ms, delay: 200.ms),
              const SizedBox(height: 10),
              const Text(
                'Thank you for your purchase. Your order has been successfully placed.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.black54),
              ).animate().fadeIn(duration: 900.ms, delay: 400.ms),
            ],
          ),
        ),
      ),
    );
  }
}