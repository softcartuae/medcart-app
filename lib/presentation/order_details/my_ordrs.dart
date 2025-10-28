import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:armaan_mini_market/constants/app_colors.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:armaan_mini_market/presentation/order_details/my_orders_view.dart';
import 'package:http/http.dart' as http;

import '../../data/apiClient/api.dart';
import '../../data/models/my_order_model.dart';
import '../Language Selection/language_controller.dart';
import 'my_order_controller.dart';

class OrderPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final WelcomeController languagecontroller = Get.put(WelcomeController());
    final MyOrderController myordercontroller = Get.put(MyOrderController());

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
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
          iconTheme: const IconThemeData(color: Colors.white),
          title: Text(
            languagecontroller.myOrdersText,
            style: const TextStyle(
                fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          backgroundColor: AppColors.primary,
        ),
        body: FutureBuilder<List<myOrder>>(
          future: myordercontroller.fetchOrder(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            } else if (snapshot.hasData && snapshot.data!.isEmpty) {
              return const Center(
                  child:
                      Text('No orders found.', style: TextStyle(fontSize: 16)));
            } else {
              final orders = snapshot.data!;
              return SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Order items',
                          style: TextStyle(
                              fontSize: 20.sp, fontWeight: FontWeight.w500)),
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: orders.length,
                        itemBuilder: (context, index) {
                          final order = orders[index];
                          return GestureDetector(
                            onTap: () {
                              Get.to(OrderViewPage(orderId: order.orderId));
                            },
                            child: Card(
                              color: Colors.white,
                              margin: const EdgeInsets.symmetric(vertical: 10),
                              elevation: 4,
                              child: Column(
                                children: [
                                  ListTile(
                                    leading: const CircleAvatar(
                                      backgroundColor: AppColors.primary,
                                      child: Icon(
                                        Icons.shopping_bag,
                                        color: Colors.white,
                                      ),
                                    ),
                                    title: Text(
                                      'Order ID: ${order.orderId}',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w500,
                                        fontSize: 16.sp,
                                      ),
                                    ),
                                    subtitle: Text(
                                      'Status: ${order.status}',
                                      style: TextStyle(
                                        color: Colors.grey[600],
                                        fontSize: 14.sp,
                                      ),
                                    ),
                                    trailing: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        if (order.status == 'Unassigned')
                                          GestureDetector(
                                            onTap: () {
                                              _showCancelDialog(
                                                  context,
                                                  order.orderId,
                                                  myordercontroller);
                                            },
                                            child: Text(
                                              'Cancel',
                                              style: TextStyle(
                                                  color: AppColors.primary,
                                                  fontSize: 14.sp,
                                                  fontWeight: FontWeight.w600),
                                            ),
                                          ),
                                        const Icon(
                                          Icons.arrow_forward_ios,
                                          size: 16,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              );
            }
          },
        ),
      ),
    );
  }

  void _showCancelDialog(BuildContext context, String orderId,
      MyOrderController myordercontroller) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Cancel Order'),
          content: const Text('Are you sure you want to cancel this order?'),
          actions: [
            TextButton(
              child: const Text('No', style: TextStyle(color: Colors.black)),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child:
                  const Text('Yes', style: TextStyle(color: AppColors.primary)),
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog
                myordercontroller.cancelOrder(orderId);
                // Call the cancel function
              },
            ),
          ],
        );
      },
    );
  }
}
