import 'dart:convert';
import 'package:armaan_mini_market/widgets/custom_network_image.dart';
import 'package:flutter/material.dart';
import 'package:armaan_mini_market/constants/app_colors.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../../data/apiClient/api.dart';
import '../../data/models/my_orderview_model.dart';
import '../Language Selection/language_controller.dart';
import '../replace/replace.dart';
import 'my_order_controller.dart';

class OrderViewPage extends StatelessWidget {
  final String orderId;

  OrderViewPage({required this.orderId});

  @override
  Widget build(BuildContext context) {
    final MyOrderController myordercontroller = Get.put(MyOrderController());
    final WelcomeController languagecontroller = Get.put(WelcomeController());

    return Scaffold(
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
          languagecontroller.orderText,
          style: const TextStyle(
              fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: AppColors.primary,
      ),
      body: FutureBuilder<Orderview>(
        future: myordercontroller.fetchOrderview(orderId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return const Center(child: Text('No orders found.'));
          } else if (snapshot.hasData) {
            final order = snapshot.data!.data;

            return SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Order ID: ${order.orderId}",
                        style: const TextStyle(fontSize: 18)),
                    Text("Total Amount: ${order.totalAmount}"),
                    Text("Delivery Date: ${order.deliveryDate ?? 'N/A'}"),
                    Text("Payment Method: ${order.paymentMethod}"),
                    Text("Payment Change: ${order.paymentChange ?? 'N/A'}"),
                    const SizedBox(height: 16),
                    const Text("Items:", style: TextStyle(fontSize: 18)),
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: order.items.length,
                      itemBuilder: (context, index) {
                        final item = order.items[index];
                        return Card(
                          color: Colors.white,
                          elevation: 4,
                          child: Column(
                            children: [
                              ListTile(
                                leading: CustomNetworkImage(
                                  imageUrl:
                                      '${Api.ImageUrl}/products/thumbs/${item.product.image}',
                                  width: 50,
                                  height: 50,
                                  fit: BoxFit.cover,
                                  errorWidget: Icon(
                                    Icons.image_not_supported_outlined,
                                    size: 40.w,
                                    color: Colors.grey.shade400,
                                  ),
                                ),
                                title: Text(
                                  item.product.name,
                                  style: TextStyle(fontSize: 12.sp),
                                ),
                                subtitle: order.type == "laundry"
                                    ? Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          ...item.services.map((service) {
                                            return Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                Text("${service.service.name} ",
                                                    style: TextStyle(
                                                        fontSize: 10.sp,
                                                        fontWeight:
                                                            FontWeight.w500)),
                                                Text(" \AED ${service.price}",
                                                    style: TextStyle(
                                                        fontSize: 10.sp,
                                                        fontWeight:
                                                            FontWeight.w500)),
                                              ],
                                            );
                                          }).toList(),
                                        ],
                                      )
                                    : Text(
                                        "Price: \AED ${item.product.price}",
                                        style: TextStyle(
                                            fontSize: 12.sp,
                                            fontWeight: FontWeight.w500),
                                      ),
                                trailing: order.type != "laundry"
                                    ? Text(
                                        "Qty: ${item.quantity}",
                                        style: const TextStyle(
                                            color: AppColors.primary),
                                      )
                                    : const Text(''),
                              ),
                              // Show "View Replacements" button only if not laundry
                              if (order.type != "laundry" &&
                                  item.replaceItems.isNotEmpty)
                                TextButton(
                                  onPressed: () {
                                    Get.off(
                                      MissingItemPage(
                                        itemId: item.id,
                                      ),
                                    );
                                  },
                                  child: const Text(
                                    "View Replacements",
                                    style: TextStyle(color: AppColors.primary),
                                  ),
                                ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            );
          } else {
            return const Center(child: Text('No data found'));
          }
        },
      ),
    );
  }
}
