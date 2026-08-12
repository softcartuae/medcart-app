import 'package:flutter/material.dart';
import 'package:armaan_mini_market/constants/app_colors.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../order_details/my_orders_view.dart';
import 'notification_controller.dart';

class NotificationPage extends StatelessWidget {
  final NotificationController notificationController =
      Get.put(NotificationController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        leading: IconButton(
          icon: Container(
            height: 22.h,
            width: 26.w,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(30.r),
            ),
            child: Center(
              child: Icon(
                Icons.arrow_back_ios_rounded,
                color: AppColors.primary,
                size: 20.sp,
              ),
            ),
          ),
          onPressed: () {
            Get.back();
          },
        ),
        title: Text(
          "Notifications",
          style: TextStyle(
            color: Colors.white,
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          Obx(() {
            if (notificationController.notifications.isNotEmpty) {
              return IconButton(
                onPressed: () async {
                  Get.dialog(
                    Center(
                        child: CircularProgressIndicator(
                            color: AppColors.primary)),
                    barrierDismissible: false,
                    barrierColor: Colors.black.withOpacity(0.2),
                  );
                  await notificationController.clearAllNotifications();
                  await notificationController.fetchNotifications();
                  Get.back();
                },
                icon: Icon(Icons.delete, color: Colors.white),
              );
            }
            return SizedBox.shrink();
          }),
        ],
        elevation: 0,
      ),
      body: Obx(() {
        if (notificationController.notifications.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.notifications_off_outlined,
                    size: 60.sp, color: Colors.grey[400]),
                SizedBox(height: 10.h),
                Text(
                  "No Notifications Available",
                  style: TextStyle(fontSize: 12.sp, color: Colors.grey[600]),
                ),
              ],
            ),
          );
        }

        return Padding(
          padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 10.h),
          child: ListView.builder(
            itemCount: notificationController.notifications.length,
            itemBuilder: (context, index) {
              final notification = notificationController.notifications[index];
              final isUnread = !notification.isRead;

              return GestureDetector(
                onTap: () {
                  print(notification.orderId);
                  notificationController
                      .markNotificationAsRead(notification.id);
                  if (notification.orderId != null) {
                    Get.to(() => OrderViewPage(orderId: notification.orderId!));
                  }
                },
                child: Container(
                  margin: EdgeInsets.only(bottom: 12.h),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15.r),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.1),
                        blurRadius: 5,
                        spreadRadius: 2,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(15.r),
                    clipBehavior: Clip.antiAlias,
                    child: ListTile(
                    contentPadding: EdgeInsets.all(15.w),
                    leading: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        CircleAvatar(
                          backgroundColor: notification.isRead
                              ? Colors.grey.shade400
                              : AppColors.primary,
                          radius: 25.r,
                          child: Icon(
                            Icons.notifications_active_outlined,
                            color: Colors.white,
                            size: 24.sp,
                          ),
                        ),
                        if (isUnread)
                          Positioned(
                            top: -2,
                            right: -2,
                            child: Container(
                              width: 12.w,
                              height: 12.w,
                              decoration: BoxDecoration(
                                color: Colors.green,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                      ],
                    ),
                    title: Text(
                      notification.message,
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                        color: notification.isRead
                            ? Colors.grey.shade400
                            : Colors.black87,
                      ),
                    ),
                    subtitle: Padding(
                      padding: EdgeInsets.only(top: 5.h),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            notification.datetime,
                            style: TextStyle(
                              fontSize: 14.sp,
                              color: notification.isRead
                                  ? Colors.grey.shade400
                                  : Colors.grey[600],
                            ),
                          ),
                          // Text(
                          //   notification.isRead? "Read" : "New", // Check the value of `read`
                          //   style: TextStyle(
                          //     fontSize: 12.sp,
                          //     fontWeight: FontWeight.bold,
                          //     color: notification.isRead? Colors.grey.shade400 : Colors.green, // Set color based on `read`
                          //   ),
                          // ),
                        ],
                      ),
                    ),
                    trailing: Icon(
                      Icons.arrow_forward_ios,
                      size: 18.sp,
                      color: Colors.grey[400],
                    ),
                  ),
                ),
              ),
            );
            },
          ),
        );
      }),
    );
  }
}
