// discount_product_controller.dart

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:armaan_mini_market/data/apiClient/api.dart';
import 'package:armaan_mini_market/presentation/FeaturedProducts/Inner/FeaturedInner.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/material.dart';
import '../DiscountProducts/model/Model.dart';
import 'package:carousel_slider/carousel_slider.dart';

class FeaturedImageSlider extends StatelessWidget {
  final controller = Get.put(FeaturedProductController());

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
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 12.w),
            child: Text(
              "Featured Products",
              style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w600),
            ),
          ),
          SizedBox(height: 10.h),
          SizedBox(
            height: 120.h,
            child: products.isEmpty
                ? const Center(child: Text('No products found'))
                : CarouselSlider(
                    options: CarouselOptions(
                      height: 120.h,
                      enlargeCenterPage: true,
                      autoPlay: true,
                      aspectRatio: 16 / 9,
                      autoPlayInterval: const Duration(seconds: 3),
                    ),
                    items: products.map((product) {
                      final imageUrl =
                          "${Api.ImageUrl}/featured_products/${product.image}";
                      return Builder(
                        builder: (BuildContext context) {
                          return GestureDetector(
                            onTap: () {
                              Get.to(() =>
                                  FeaturedInnerPage(productId: product.id));
                            },
                            child: Container(
                              margin: EdgeInsets.symmetric(horizontal: 5.w),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8.r),
                                image: DecorationImage(
                                  image: NetworkImage(imageUrl),
                                  fit: BoxFit.fill,
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    }).toList(),
                  ),
          ),
        ],
      );
    });
  }
}

class FeaturedProductController extends GetxController {
  var isLoading = true.obs;
  var products = <DiscountProduct>[].obs;
  final String? token = GetStorage().read('access_token');

  @override
  void onInit() {
    fetchDiscountProducts();
    super.onInit();
  }

  Future<void> fetchDiscountProducts() async {
    try {
      isLoading(true);
      final String shopid = GetStorage().read('selected_shop_id');
      final response = await http.get(
        Uri.parse('${Api.BaseUrl}/api/featured-products?shop_id=$shopid'),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data =
            DiscountProductsResponse.fromJson(json.decode(response.body));
        products.assignAll(data.data);
      } else {
        Get.snackbar('Error', 'Failed to load data');
      }
    } catch (e) {
      // Get.snackbar('Error', 'Something went wrong:');
      print("Error fetching featured products: $e");
    } finally {
      isLoading(false);
    }
  }
}
