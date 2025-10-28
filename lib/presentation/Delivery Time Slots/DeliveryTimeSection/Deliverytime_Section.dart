import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:armaan_mini_market/constants/app_colors.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../widgets/button/button.dart';
import '../../Cart/cart_controller.dart';
import '../../Language Selection/language_controller.dart';
import '../../order_details/order_details.dart';
import 'delivery_time_controller.dart';

class DeliveryTimeSection extends StatelessWidget {
  final List<dynamic> cartItems;
  final String collectionDay;
  final String collectionTimeSlot;
  const DeliveryTimeSection({
    super.key,
    required this.cartItems,
    required this.collectionDay,
    required this.collectionTimeSlot,
  });

  @override
  Widget build(BuildContext context) {
    final DeliveryTimeController deliveryTimeController =
        Get.put(DeliveryTimeController());
    final WelcomeController languagecontroller = Get.put(WelcomeController());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          languagecontroller.datetimeText,
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15.sp),
        ),
        SizedBox(height: 10.h),
        Row(
          children: [
            // 'Delivery Now' Button
            Obx(() => GestureDetector(
                  onTap: () {
                    deliveryTimeController.updateSelectedIndex(0);
                  },
                  child: Container(
                    width: 110.w,
                    height: 40.h,
                    decoration: BoxDecoration(
                      color: deliveryTimeController.selectedIndex.value == 0
                          ? AppColors.primary
                          : Colors.white,
                      border: Border.all(
                        color: deliveryTimeController.selectedIndex.value == 0
                            ? Colors.transparent
                            : Colors.black,
                      ),
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(height: 2.h),
                        Text(
                          'Delivery Now',
                          style: TextStyle(
                            color:
                                deliveryTimeController.selectedIndex.value == 0
                                    ? Colors.white
                                    : Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ),
                )),
            SizedBox(width: 10.w),
            // 'Schedule' Button
            Obx(() => GestureDetector(
                  onTap: () {
                    deliveryTimeController.updateSelectedIndex(1);
                    deliveryTimeController.selectDateTime(context);
                  },
                  child: Container(
                    width: 110.w,
                    height: 40.h,
                    decoration: BoxDecoration(
                      color: deliveryTimeController.selectedIndex.value == 1
                          ? AppColors.primary
                          : Colors.white,
                      border: Border.all(
                        color: deliveryTimeController.selectedIndex.value == 1
                            ? Colors.transparent
                            : Colors.black,
                      ),
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(height: 2.h),
                        Text(
                          'Schedule',
                          style: TextStyle(
                            color:
                                deliveryTimeController.selectedIndex.value == 1
                                    ? Colors.white
                                    : Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ),
                )),
          ],
        ),
        SizedBox(height: 10.h),
        // Show "Selected Date & Time" only for "Schedule"
        Obx(() {
          if (deliveryTimeController.selectedIndex.value == 1) {
            return Text(
              'Selected Date & Time: ${deliveryTimeController.dateTimeText.value}',
              style: TextStyle(fontSize: 14.sp),
            );
          } else {
            return SizedBox.shrink(); // Hide the text for "Delivery Now"
          }
        }),
        SizedBox(height: 20.h),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Button(
              size: Size(80.w, 44.h),
              color: AppColors.primary,
              text: Text(
                languagecontroller.prevText,
                style: TextStyle(color: Colors.white),
              ),
              ontap: () {
                Get.back();
              },
            ),
            SizedBox(width: 18.w),
            Button(
              size: Size(80.w, 44.h),
              color: AppColors.primary,
              text: Text(
                languagecontroller.nextText,
                style: TextStyle(color: Colors.white),
              ),
              ontap: () {
                deliveryTimeController.goToPaymentSection(context);
              },
            ),
          ],
        ),
      ],
    );
  }
}
