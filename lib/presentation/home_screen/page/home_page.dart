import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:armaan_mini_market/constants/app_colors.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_storage/get_storage.dart';
import 'package:armaan_mini_market/presentation/Categories/categories_page.dart';
import 'package:armaan_mini_market/presentation/Categories/laundry_categories.dart';
import 'package:armaan_mini_market/presentation/Most%20Popular/most_popular_page.dart';
import 'package:armaan_mini_market/presentation/Scanner/scanner_page.dart';
import 'package:armaan_mini_market/widgets/carousel/cus_carousel.dart';
import 'package:get/get.dart';
import '../../../data/apiClient/api.dart';
import '../../../widgets/app_bar/appbar.dart';
import '../../../widgets/drawer/cus_drawer.dart';
import '../../AJ.dart';
import '../../Brand/BrandPage.dart';
import '../../Cart/cart_controller.dart';
import '../../DiscountProducts/DiscountProductsPage.dart';
import '../../FeaturedProducts/FeaturedProductsPage.dart';
import '../../Language Selection/language_controller.dart';
import '../../Promotions/promotion_product.dart';
import '../../Promotions/promotion_product_controller.dart';
import '../../Promotions/promotions_page.dart';
import '../../Search/search_controller.dart';
import '../../Search/search_page.dart';

import '../controller/home_controller.dart';

class HomePage extends StatelessWidget {
  HomePage({super.key});
  final WelcomeController languageController = Get.put(WelcomeController());
  final HomeController controller = Get.put(HomeController());
  final CartController cartController = Get.put(CartController());
  final PromoController promotionController = Get.put(PromoController());
  final SearchPoductController searchController =
      Get.put(SearchPoductController());
  final CusCarouselController carouselController =
      Get.put(CusCarouselController());

  @override
  Widget build(BuildContext context) {
    promotionController.fetchPromotion();
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Scaffold(
        // drawer: CusDrawer(),
        backgroundColor: Colors.white,
        appBar: CustomAppBar(toolbarHeight: 100.h),
        body: Obx(() {
          if (controller.isLoading.value) {
            // Loading logic here
            return const Center(
                child: CircularProgressIndicator(color: AppColors.primary));
          }
          // if (controller.promotionsList.isEmpty) {
          //   // Handle case when promotions list is empty
          //   return Center(
          //     child: Text('No promotions available'),
          //   );
          // };
          return RefreshIndicator(
            color: AppColors.primary,
            backgroundColor: Colors.white,
            onRefresh: controller.refreshData,
            child: Stack(
              children: [
                ListView(
                  children: [
                    SizedBox(height: 10.h),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 10.w),
                      child: Row(
                        children: [
                          GestureDetector(
                            onTap: () {
                              controller.toggleMenu();
                            },
                            child: Container(
                                height: 45.h,
                                width: 45.w,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10.r),
                                  color: Colors.grey.shade100,
                                ),
                                child: Icon(
                                  Icons.menu,
                                  color: AppColors.primary,
                                  size: 26.sp,
                                )),
                          ),
                          SizedBox(
                            width: 10.w,
                          ),
                          Expanded(
                            child: TextField(
                              controller: searchController.searchTextController,
                              decoration: InputDecoration(
                                hintText: languageController.searchText,
                                hintStyle: TextStyle(
                                    fontSize: 16.sp, color: Colors.grey),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10.r),
                                  borderSide: BorderSide.none,
                                ),
                                suffixIcon: IconButton(
                                  icon: const Icon(Icons.search,

                                      color: AppColors.primary),
                                  onPressed: () {
                                    // Navigate to SearchPage with the query
                                    String query = searchController
                                        .searchTextController.text
                                        .trim();
                                    if (query.isNotEmpty) {
                                      searchController.searchProducts(query);
                                      Navigator.of(context).push(
                                          MaterialPageRoute(
                                              builder: (_) =>
                                                  SearchPage(query: query)));
                                    }
                                  },
                                ),
                                filled: true,
                                fillColor: Colors.grey.shade100,
                                contentPadding: EdgeInsets.symmetric(
                                    vertical: 12.h, horizontal: 15.w),
                              ),
                              style: const TextStyle(color: Colors.black),
                            ),
                          ),
                          SizedBox(width: 10.w),
                          GestureDetector(
                            onTap: () {
                              Navigator.of(context).push(MaterialPageRoute(
                                  builder: (_) => ScannerPage()));
                            },
                            child: Container(
                                height: 45.h,
                                width: 45.w,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10.r),
                                  color: Colors.grey.shade100,
                                ),
                                child: Icon(
                                  Icons.document_scanner,
                                  color: AppColors.primary,
                                  size: 26.sp,
                                )),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 10.h),
                    if (controller.isLaundrySelected.value)
                      LaundryCategories()
                    else if (controller.isOfferSelected.value)
                      PromotionsPage()
                    else if (controller.isAjSelected.value)
                      AjPage()
                    else if (controller.isGrocerySelected.value)
                      Column(
                        children: [
                          // if (promotionController.promotionResponse.value == null )
                          GestureDetector(
                            onTap: () {
                              var data = promotionController
                                  .promotionResponse.value!.data;
                              Navigator.of(context).push(MaterialPageRoute(
                                  builder: (_) => PromoProductsPage(
                                      promotionName: data.name)));
                            },
                            child: const CusCarousel(),
                          ),

                          SizedBox(height: 10.h),
                          Obx(() {
                            if (controller.isLoading.value) {
                              return const Center(
                                child: CircularProgressIndicator(
                                    color: AppColors.primary),
                              );
                            }

                            if (controller
                                    .promotionResponse.value?.data.isEmpty ??
                                true) {
                              return Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.local_offer_outlined,
                                        size: 40.sp, color: Colors.grey),
                                    SizedBox(height: 10.h),
                                    Text(
                                      'No promotions available',
                                      style: TextStyle(fontSize: 16.sp),
                                    ),
                                  ],
                                ),
                              );
                            }

                            final promotions =
                                controller.promotionResponse.value!.data;
                            final hasFewItems = promotions.length <= 2;
                            return SizedBox(
                              height: 120.h,
                              child: CarouselSlider(
                                options: CarouselOptions(
                                  height: 120.h,
                                  autoPlay: true, // Always enable auto-play
                                  autoPlayInterval: const Duration(
                                      seconds:
                                          3), // Change slide every 3 seconds
                                  autoPlayAnimationDuration: const Duration(
                                      milliseconds: 800), // Animation duration
                                  autoPlayCurve:
                                      Curves.fastOutSlowIn, // Animation curve
                                  pauseAutoPlayOnTouch:
                                      true, // Pause when user touches
                                  enlargeCenterPage: promotions.length > 1,
                                  viewportFraction: hasFewItems ? 0.3 : 0.4,
                                  enableInfiniteScroll: promotions.length > 1,
                                  onPageChanged: (index, reason) {
                                    controller.currentIndex.value = index;
                                  },
                                ),
                                items: promotions.map((promotion) {
                                  return Builder(
                                    builder: (BuildContext context) {
                                      return GestureDetector(
                                        onTap: () {
                                          GetStorage().write('promotion_id',
                                              promotion.promotionId);
                                          Get.to(
                                            () => PromoProductsPage(
                                                promotionName: promotion.name),
                                            transition: Transition.rightToLeft,
                                          );
                                        },
                                        child: ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(10.r),
                                          child: Container(
                                            width: 100.w,
                                            decoration: BoxDecoration(
                                              color: Colors.grey.shade200,
                                              borderRadius:
                                                  BorderRadius.circular(10.r),
                                            ),
                                            child: promotion.banner.isNotEmpty
                                                ? CachedNetworkImage(
                                                    imageUrl:
                                                        "${Api.ImageUrl}/promotions/${promotion.banner}",
                                                    fit: BoxFit.cover,
                                                    placeholder:
                                                        (context, url) =>
                                                            const Center(
                                                      child:
                                                          CircularProgressIndicator(
                                                        color:
                                                            AppColors.primary,
                                                        strokeWidth: 2,
                                                      ),
                                                    ),
                                                    errorWidget:
                                                        (context, url, error) =>
                                                            Center(
                                                      child: Icon(
                                                        Icons.broken_image,
                                                        size: 30.sp,
                                                        color: Colors.grey,
                                                      ),
                                                    ),
                                                  )
                                                : Center(
                                                    child: Icon(
                                                      Icons.local_offer,
                                                      size: 30.sp,
                                                      color: Colors.grey,
                                                    ),
                                                  ),
                                          ),
                                        ),
                                      );
                                    },
                                  );
                                }).toList(),
                              ),
                            );
                          }),
                          SizedBox(height: 10.h),
                          CategoriesPage(), // General categories
                          SizedBox(
                              height: ScreenUtil().screenHeight > 1024
                                  ? 40.h
                                  : 1.h),
                          // MostPopularPage(),
                          // PopularProductPage(),
                          // TopDiscountPage(),
                          BrandGridSection(),
                          SizedBox(height: 10.h),
                          FeaturedImageSlider(),
                          SizedBox(height: 10.h),
                          DiscountImageSlider(),
                        ],
                      ),
                    SizedBox(height: 20.h),
                  ],
                ),
                if (controller.isMenuOpen.value)
                  GestureDetector(
                    onTap: () {
                      controller.toggleMenu();
                    },
                    child: Container(
                      color: Colors.black.withOpacity(0.5),
                    ),
                  ),
                CustomMenu(controller: controller),
              ],
            ),
          );
        }),
      ),
    );
  }
}
