import 'dart:async';
import 'package:armaan_mini_market/widgets/custom_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:armaan_mini_market/presentation/Promotions/promotiontimer.dart';
import 'package:intl/intl.dart';
import '../../data/apiClient/api.dart';
import '../home_screen/controller/home_controller.dart';
import 'promotion_product.dart';

class PromotionsPage extends StatelessWidget {
  final HomeController controller = Get.put(HomeController());
  final DateFormat dateFormatter = DateFormat('dd/MM/yyyy');

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Obx(() {
          if (controller.isLoading.value) {
            return const Center(child: const CircularProgressIndicator());
          } else if (controller.promotionsList.isEmpty) {
            return const Center(child: Text('No promotions available'));
          } else {
            // Filter promotions based on the end date
            final now = DateTime.now();
            final activePromotions =
                controller.promotionsList.where((promotion) {
              try {
                final endDate = dateFormatter.parse(promotion.end);
                return endDate.isAfter(now);
              } catch (e) {
                print('Invalid date format for promotion: ${promotion.end}');
                return false; // Exclude promotions with invalid dates
              }
            }).toList();

            if (activePromotions.isEmpty) {
              // return Center(child: Text('No active promotions'));
            }

            return ListView.builder(
              shrinkWrap: true,
              itemCount: activePromotions.length,
              itemBuilder: (context, index) {
                final promotion = activePromotions[index];
                final endDate = dateFormatter.parse(promotion.end);

                return GestureDetector(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            PromoProductsPage(promotionName: promotion.name),
                      ),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Stack(
                      alignment: Alignment.bottomCenter,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: CustomNetworkImage(
                            imageUrl:
                                '${Api.ImageUrl}/promotions/${promotion.banner}',
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),
                        ),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                              vertical: 8.0, horizontal: 12.0),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.6),
                            borderRadius: const BorderRadius.only(
                              bottomLeft: Radius.circular(12),
                              bottomRight: Radius.circular(12),
                            ),
                          ),
                          child: PromotionTimer(endDate: endDate),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          }
        }),
      ],
    );
  }
}
