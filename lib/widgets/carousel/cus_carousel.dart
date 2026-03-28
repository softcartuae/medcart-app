import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:armaan_mini_market/widgets/custom_network_image.dart';
import 'package:armaan_mini_market/constants/app_colors.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

import '../../data/apiClient/api.dart';
import '../../data/models/promotion_model.dart';
import '../../presentation/Promotions/promotion_product.dart';
import '../../presentation/Promotions/promotion_product_controller.dart';

class CusCarousel extends StatelessWidget {
  const CusCarousel({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final CusCarouselController carouselController =
        Get.put(CusCarouselController());
    final PromoController promotionController = Get.put(PromoController());

    return Column(
      children: [
        Obx(() {
          if (carouselController.isLoading.value) {
            return Center(child: CircularProgressIndicator());
          }

          if (carouselController.activePromotions.isEmpty) {
            return const Center(child: Text(''));
          }

          return Column(
            children: [
              CarouselSlider(
                options: CarouselOptions(
                  height: 150.h,
                  enlargeCenterPage: true,
                  aspectRatio: 16 / 9,
                  viewportFraction: 0.9,
                  onPageChanged: (index, reason) {
                    carouselController.updateIndex(index);
                  },
                ),
                items: carouselController.activePromotions.map((promotion) {
                  return GestureDetector(
                    onTap: () {
                      final selectedPromotionId = promotion.promotionId;
                      GetStorage().write('promotion_id', selectedPromotionId);
                      print('Tapped promotion_id: $selectedPromotionId');
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) =>
                              PromoProductsPage(promotionName: promotion.name),
                        ),
                      );
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        color: Colors.grey.shade200,
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: CustomNetworkImage(
                          imageUrl:
                              '${Api.ImageUrl}/promotions/app/${promotion.banner}',
                          fit: BoxFit.cover,
                          width: double.infinity,
                          height: double.infinity,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              SizedBox(height: 10.h), // Space between the carousel and the dots
              AnimatedSmoothIndicator(
                activeIndex: carouselController.currentIndex.value,
                count: carouselController.activePromotions.length,
                effect: ScrollingDotsEffect(
                  activeDotColor: AppColors.primary,
                  dotColor: Colors.grey.shade200,
                  dotHeight: 5.h,
                  dotWidth: 20.w,
                  spacing: 8.w,
                ),
                onDotClicked: (index) {
                  carouselController.updateIndex(index);
                },
              ),
            ],
          );
        }),
      ],
    );
  }
}

class CusCarouselController extends GetxController {
  var currentIndex = 0.obs;
  var promotionsList = <Promotion>[].obs;
  var activePromotions = <Promotion>[].obs;
  var isLoading = true.obs;
  final now = DateTime.now();
  final dateFormatter = DateFormat('dd/MM/yyyy');

  @override
  void onInit() {
    super.onInit();
    fetchPromotions();
  }

  void updateIndex(int index) {
    currentIndex.value = index;
  }

  Future<void> fetchPromotions() async {
    final String? selectedShopId = GetStorage().read('selected_shop_id');
    try {
      isLoading(true);
      final response = await http.get(
        Uri.parse('${Api.ApiUrl}/promotions?shop_id=$selectedShopId'),
      );

      if (response.statusCode == 200) {
        print(response.request);
        final jsonData = json.decode(response.body);
        if (jsonData['success']) {
          final promotionData = jsonData['data'] as List;
          promotionsList.value =
              promotionData.map((promo) => Promotion.fromJson(promo)).toList();

          // Filter promotions by date
          activePromotions.value = promotionsList.where((promotion) {
            try {
              final endDate = dateFormatter.parse(promotion.end);
              return endDate.isAfter(now);
            } catch (e) {
              print('Invalid date format for promotion: ${promotion.end}');
              return false; // Exclude promotions with invalid dates
            }
          }).toList();
        } else {
          Get.snackbar('Error', 'Failed to fetch promotions');
        }
      } else {
        Get.snackbar('Error', 'Server error: ${response.statusCode}');
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch data: $e');
    } finally {
      isLoading(false);
    }
  }
}
