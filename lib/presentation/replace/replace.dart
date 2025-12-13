import 'package:flutter/material.dart';
import 'package:armaan_mini_market/widgets/custom_network_image.dart';
import 'package:armaan_mini_market/constants/app_colors.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:armaan_mini_market/presentation/replace/replace_controller.dart';
import 'package:armaan_mini_market/widgets/button/button.dart';

import '../../data/apiClient/api.dart';
import '../../data/models/replace_model.dart';
import 'add_to_basket.dart';

class MissingItemPage extends StatelessWidget {
  final int itemId;

  MissingItemPage({required this.itemId});

  @override
  Widget build(BuildContext context) {
    final MissingItemController controller =
        Get.put(MissingItemController(itemId));

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        title: Text(
          'Missing Item',
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: FutureBuilder<ReplaceOrder?>(
          future: controller.fetchOrder(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(child: CircularProgressIndicator());
            } else if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            } else if (!snapshot.hasData || snapshot.data == null) {
              return Center(child: Text('No order details found.'));
            } else {
              final order = snapshot.data!;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Product details
                  Column(
                    children: [
                      CustomNetworkImage(
                        imageUrl:
                            '${Api.ImageUrl}/products/${order.product.image}',
                        height: 100.h,
                      ),
                      SizedBox(height: 8.h),
                      Text(
                        order.product.name,
                        style: TextStyle(
                            fontSize: 18.sp, fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center,
                      ),
                      Text(
                        'AED ${order.product.price}',
                        style:
                            TextStyle(fontSize: 16.sp, color: Colors.grey[800]),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 8.h),
                        child: Text(
                          'No quantity available out of ${order.quantity} ordered',
                          style: TextStyle(
                              color: Colors.orange,
                              fontWeight: FontWeight.w500),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 20.h),

                  // Substitute items
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Select a substitute',
                      style: TextStyle(
                          fontSize: 16.sp, fontWeight: FontWeight.w600),
                    ),
                  ),
                  SizedBox(height: 10.h),

                  Expanded(
                    child: GridView.builder(
                      scrollDirection: Axis.vertical,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing:
                              GetStorage().read('selectedButton') == 'laundry'
                                  ? 18
                                  : 18,
                          mainAxisSpacing:
                              GetStorage().read('selectedButton') == 'laundry'
                                  ? 20
                                  : 20,
                          //crossAxisSpacing: 10.w,
                          mainAxisExtent: ScreenUtil().screenHeight < 1024
                              ? GetStorage().read('selectedButton') == 'laundry'
                                  ? 290
                                  : 254
                              : GetStorage().read('selectedButton') == 'grocery'
                                  ? ScreenUtil().screenWidth > 1024
                                      ? 266
                                      : 500
                                  : ScreenUtil().screenWidth > 1024
                                      ? 300
                                      : 600),
                      itemCount: order.replaceItems.length,
                      itemBuilder: (context, index) {
                        final replacementItem = order.replaceItems[index];
                        return GestureDetector(
                          onTap: () {
                            Get.off(
                              ProductDetailPage(
                                id: order.id,
                                itemId: replacementItem.product.id,
                                itemName: replacementItem.product.name,
                                itemImage:
                                    '${Api.ImageUrl}/products/${replacementItem.product.image}',
                                itemPrice: double.tryParse(
                                        replacementItem.product.price) ??
                                    0.0, // Convert to double safely
                                orderProductName: order.product.name,
                              ),
                            );
                          },
                          child: IntrinsicHeight(
                            child: Container(
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey.shade300),
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                              child: Padding(
                                padding: EdgeInsets.symmetric(horizontal: 8.w),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Center(
                                        child: CustomNetworkImage(
                                          imageUrl:
                                              '${Api.ImageUrl}/products/${replacementItem.product.image}',
                                          height: 80.h,
                                          width: 80.w,
                                          fit: BoxFit.contain,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      replacementItem.product.name,
                                      textAlign: TextAlign.start,
                                      style: TextStyle(
                                          fontSize: 10.sp,
                                          fontWeight: FontWeight.w500),
                                    ),
                                    Text(
                                      replacementItem.product.packaging,
                                      textAlign: TextAlign.start,
                                      style: TextStyle(
                                          fontSize: 10.sp,
                                          fontWeight: FontWeight.w500,
                                          color: Colors.grey),
                                    ),
                                    SizedBox(height: 8.h),
                                    Text(
                                      'AED ${replacementItem.product.price}',
                                      style: TextStyle(
                                          fontSize: 14.sp,
                                          color: Colors.black,
                                          fontWeight: FontWeight.w500),
                                    ),
                                    SizedBox(
                                      height: 10.h,
                                    )
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              );
            }
          },
        ),
      ),
    );
  }
}
