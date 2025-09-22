import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'scanner_controller.dart';

class ScannerPage extends StatelessWidget {
  final ScannerController controller = Get.put(ScannerController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // QR Scanner View
          MobileScanner(
            controller: controller.mobileScannerController ?? MobileScannerController(),
            onDetect: controller.onDetect, // Use controller's method directly
          ),


          // Custom scanner overlay
          Align(
            alignment: Alignment.center,
            child: Container(
              width: 250.w,
              height: 250.h,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20.r),
                border: Border.all(color: Colors.white, width: 2.w),
              ),
            ),
          ),

          // Close button
          Positioned(
            top: 50.h,
            left: 20.w,
            child: IconButton(
              icon: Icon(Icons.close, color: Colors.white, size: 30.sp),
              onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
            ),
          ),

          // Flashlight Toggle
          Positioned(
            top: 50.h,
            right: 20.w,
            child: Obx(
                  () => IconButton(
                icon: Icon(
                  controller.isFlashlightOn.value
                      ? Icons.flash_on
                      : Icons.flash_off,
                  color: Colors.white,
                  size: 30.sp,
                ),
                onPressed: () => controller.toggleFlashlight(),
              ),
            ),
          ),

          // Scan status message
          // Positioned(
          //   bottom: 50.h,
          //   left: 0,
          //   right: 0,
          //   child: Obx(
          //         () => Text(
          //       controller.qrText.value.isNotEmpty
          //           ? 'Scanned: ${controller.qrText.value}'
          //           : 'Align QR within frame',
          //       textAlign: TextAlign.center,
          //       style: TextStyle(color: Colors.white, fontSize: 16.sp),
          //     ),
          //   ),
          // ),

          // Loading indicator
          Positioned(
            bottom: 100.h,
            left: 0,
            right: 0,
            child: Obx(
                  () => controller.isLoading.value
                  ? CircularProgressIndicator(color: Colors.white)
                  : SizedBox.shrink(),
            ),
          ),

          // Retry button
          // Retry button (Remove this section)
          // Retry button (REMOVE THIS)
          // Positioned(
          //   bottom: 150.h,
          //   left: 0,
          //   right: 0,
          //   child: Obx(
          //         () => controller.qrText.value.isNotEmpty && !controller.isLoading.value
          //         ? ElevatedButton(
          //       onPressed: () => controller.fetchProductDetails(controller.qrText.value),
          //       child: Text('Retry', style: TextStyle(color: Colors.white)),
          //       style: ElevatedButton.styleFrom(
          //         backgroundColor: Colors.blue,
          //       ),
          //     )
          //         : SizedBox.shrink(),
          //   ),
          // ),



          // Product details display
          // Positioned(
          //   bottom: 200.h,
          //   left: 0,
          //   right: 0,
          //   child: Obx(
          //         () => controller.productDetails.value.isNotEmpty
          //         ? Text(
          //       'Product Details: ${controller.productDetails.value}',
          //       textAlign: TextAlign.center,
          //       style: TextStyle(color: Colors.white, fontSize: 14.sp),
          //     )
          //         : SizedBox.shrink(),
          //   ),
          // ),
        ],
      ),
    );
  }
}