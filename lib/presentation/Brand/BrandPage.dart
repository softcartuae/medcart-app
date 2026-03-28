import 'package:armaan_mini_market/widgets/custom_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:armaan_mini_market/data/apiClient/api.dart';
import 'package:get_storage/get_storage.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../DiscountProducts/model/Model.dart';
import 'Inner/BrandsInner.dart';

class BrandGridSection extends StatelessWidget {
  final controller = Get.put(BrandProductController());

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

      return Container(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("TOP BRANDS",
                      style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.black)),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 8.w),
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: products.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  crossAxisSpacing: 8.w,
                  mainAxisSpacing: 8.h,
                  childAspectRatio: 1,
                ),
                itemBuilder: (context, index) {
                  final product = products[index];
                  final imageUrl =
                      "${Api.ImageUrl}/brand_products/${product.image}";

                  return GestureDetector(
                    onTap: () {
                      Get.to(() => BrandProductsPage(productId: product.id));
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12.r),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.08),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12.r),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            CustomNetworkImage(
                              imageUrl: imageUrl,
                              fit: BoxFit.cover,
                              width: double.infinity,
                              height: double.infinity,
                              errorWidget: ColoredBox(
                                color: Colors.grey.shade200,
                                child: Center(
                                  child: Icon(
                                    Icons.image_not_supported_outlined,
                                    color: Colors.grey.shade500,
                                    size: 28.sp,
                                  ),
                                ),
                              ),
                            ),
                            // Light scrim so logos read better on busy photos
                            DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.white.withValues(alpha: 0.0),
                                    Colors.black.withValues(alpha: 0.06),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            SizedBox(
              height: 10.h,
            )
          ],
        ),
      );
    });
  }
}

class BrandProductController extends GetxController {
  var isLoading = true.obs;
  var products = <DiscountProduct>[].obs;

  final String? token = GetStorage().read('access_token');
  // '73|jynJkN161pgRV87HqPEAtxyxCgEDyOmPeWhTqxFh609be3bc';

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
        Uri.parse('${Api.BaseUrl}/api/brand-products?shop_id=$shopid'),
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
      // Get.snackbar('Error', 'Something went wrong: $e');
      print("Error fetching discount products: $e");
    } finally {
      isLoading(false);
    }
  }
}
