import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';
import 'package:armaan_mini_market/widgets/custom_network_image.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:armaan_mini_market/data/apiClient/api.dart';
import 'package:armaan_mini_market/presentation/DiscountProducts/Inner/DiscountInner.dart';

import 'model/Model.dart';

class DiscountImageSlider extends StatelessWidget {
  final DiscountProductController controller =
      Get.put(DiscountProductController());

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }

      final products = controller.products
          .where(
              (product) => product.image != null && product.image!.isNotEmpty)
          .toList();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            decoration: BoxDecoration(color: Colors.white),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 10.h,
                ),
                Padding(
                  padding:
                      EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                  child: Text(
                    "Top Discount Products",
                    style:
                        TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.black),
                  ),
                ),
                SizedBox(
                  height: 5.h,
                ),
                SizedBox(
                  height: 120.h,
                  child: products.isEmpty
                      ? const Center(child: Text('No products found'))
                      : ListView.builder(
                          controller: controller.scrollController,
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          itemCount: products.length,
                          itemBuilder: (context, index) {
                            final product = products[index];
                            final imageUrl =
                                "${Api.ImageUrl}/discount_products/${product.image}";
                            return GestureDetector(
                              onTap: () {
                                Get.to(() =>
                                    DiscountInnerPage(productId: product.id));
                              },
                              child: Container(
                                width: 140.w,
                                margin: EdgeInsets.symmetric(horizontal: 8.w),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12.r),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Colors.black26,
                                      blurRadius: 4,
                                      offset: Offset(2, 2),
                                    )
                                  ],
                                  color: Colors.white,
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(12.r),
                                  child: CustomNetworkImage(
                                    imageUrl: imageUrl,
                                    fit: BoxFit.cover,
                                    width: 140.w,
                                    height: double.infinity,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
                SizedBox(
                  height: 10.h,
                ),
              ],
            ),
          ),
        ],
      );
    });
  }
}

class DiscountProductController extends GetxController {
  var isLoading = true.obs;
  var products = <DiscountProduct>[].obs;
  final scrollController = ScrollController();
  late Timer _autoScrollTimer;

  final String? token = GetStorage().read('access_token');

  @override
  void onInit() {
    fetchDiscountProducts();
    _startAutoScroll();
    super.onInit();
  }

  @override
  void onClose() {
    _autoScrollTimer.cancel();
    scrollController.dispose();
    super.onClose();
  }

  void _startAutoScroll() {
    _autoScrollTimer = Timer.periodic(Duration(seconds: 3), (timer) {
      if (scrollController.hasClients && products.isNotEmpty) {
        final maxScroll = scrollController.position.maxScrollExtent;
        final itemWidth = 150.w; // adjust to container width + margin
        double newOffset = scrollController.offset + itemWidth;

        if (newOffset >= maxScroll) {
          scrollController.jumpTo(0);
        } else {
          scrollController.animateTo(
            newOffset,
            duration: Duration(milliseconds: 500),
            curve: Curves.easeOut,
          );
        }
      }
    });
  }

  Future<void> fetchDiscountProducts() async {
    try {
      isLoading(true);
      final String shopId = GetStorage().read('selected_shop_id');
      final response = await http.get(
        Uri.parse('${Api.BaseUrl}/api/discount-products?shop_id=$shopId'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        print(response.request);
        print(token);
        final data =
            DiscountProductsResponse.fromJson(json.decode(response.body));
        products.assignAll(data.data);
      } else {
        Get.snackbar('Error', 'Failed to load discount products');
      }
    } catch (e) {
      // Get.snackbar('Error', 'Something went wrong: $e');
      print("Error fetching discount products: $e");
    } finally {
      isLoading(false);
    }
  }
}
