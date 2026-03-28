import 'package:armaan_mini_market/constants/app_colors.dart';
import 'package:armaan_mini_market/data/apiClient/api.dart';
import 'package:armaan_mini_market/presentation/Categories/categories_detail.dart';
import 'package:armaan_mini_market/presentation/Categories/see%20all_page.dart';
import 'package:armaan_mini_market/presentation/Language%20Selection/language_controller.dart';
import 'package:armaan_mini_market/presentation/home_screen/controller/home_controller.dart';
import 'package:armaan_mini_market/widgets/custom_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:shimmer/shimmer.dart';

class CategoriesPage extends StatelessWidget {
  final HomeController categoryController = Get.put(HomeController());
  final WelcomeController languagecontroller = Get.put(WelcomeController());

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // 🔹 Header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                languagecontroller.categoriesText,
                style:   TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.black),
              ),
              GestureDetector(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const SeeAllPage()),
                  );
                },
                child: Text(
                  languagecontroller.seeallText,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                     fontSize: 16,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
        ),

        // 🔹 Grid
        FutureBuilder(
          future: categoryController.fetchCategories(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {

              return GridView.builder(
                padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 5.h),
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 10.w,
                  mainAxisSpacing: 10.h,
                  childAspectRatio: 0.7,
                ),
                itemCount: 12,
                itemBuilder: (context, index) {
                  return Shimmer.fromColors(
                    baseColor: Colors.grey[300]!,
                    highlightColor: Colors.grey[100]!,
                    child: Column(
                      children: [
                        AspectRatio(
                          aspectRatio: 1,
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10.r),
                            ),
                          ),
                        ),
                        SizedBox(height: 5.h),
                        Container(
                          height: 10.h,
                          margin: EdgeInsets.symmetric(horizontal: 8.w),
                          color: Colors.white,
                        ),
                      ],
                    ),
                  );
                },
              );
         
            }

            if (snapshot.hasError) {
              return const Text("Error loading categories");
            }

            final categories = categoryController.categories.take(12).toList();

            return GridView.builder(
              padding: const EdgeInsets.all(12),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: categories.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 0.8, 
              ),
              itemBuilder: (context, index) {
                final category = categories[index];

                return GestureDetector(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => DetailPage(
                          categoryId: category.id.toString(),
                          categoryName: category.name,
                        ),
                      ),
                    );
                  },
                  child: Column(
                    children: [
                      // 🔹 Image
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: CustomNetworkImage(
                            imageUrl: category.image == 'default_image.png'
                                ? '${Api.ImageUrl}/default.jpg'
                                : '${Api.ImageUrl}/categories/thumbs/${category.image}',
                            fit: BoxFit.cover,
                            width: double.infinity,
                          ),
                        ),
                      ),

                      const SizedBox(height: 6),

                      // 🔹 Text
                      Text(
                        category.name,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }
}
