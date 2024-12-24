import 'package:carousel_slider/carousel_slider.dart';
import 'package:fishing_tackles/widgets/app_bar/Appbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../../../categoryPage.dart';
import '../../../core/constants/Rest.dart';
import '../../../tst1.dart';
import '../../../widgets/Drawer.dart';
import '../controller/HomeController.dart';
import '../model/Home_Model.dart';

class Homepage extends StatelessWidget {
  Homepage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(HomeController());
    controller.fetchApiResponse();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CustomAppBar(
        title: 'Home',
      ),
      drawer: CustomDrawer(),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        } else if (controller.apiResponse.value == null) {
          return const Center(child: Text('No data available'));
        } else {
          final data = controller.apiResponse.value!;
          final sections = [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: 'Search...',
                        hintStyle: TextStyle(color: Colors.black),
                        suffixIcon: Icon(Icons.search),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12.r),
                          borderSide: BorderSide.none,
                        ),
                        filled: true,
                        fillColor: Colors.grey.shade100,
                      ),
                    ),
                  ),
                  SizedBox(width: 8.w),
                  Container(
                    height: 40.h,
                    width: 50.w,
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Icon(Icons.filter_alt, color: Colors.white),
                  ),
                ],
              ),
            ),
            SizedBox(height: 16.h),
            _buildCarousel(data.slider),
            SizedBox(height: 13.h),
            Brandd(data.brands),
            SizedBox(height: 13.h),
            categoryy(data.category),
            SizedBox(height: 13.h),
            _buildSection('Products', data.seasonalProduct),
            SizedBox(height: 13.h),
            _buildSection(
              'Offers',
              data.offer,
            ),
            SizedBox(height: 13.h),
            _buildSection('NewProducts', data.newProducts),
            SizedBox(height: 13.h),
            _buildSection('NewReal', data.newReal),
            SizedBox(height: 13.h),
            _buildSection('NewRod', data.newRod),
            SizedBox(height: 13.h),
            _buildSection('NewLine', data.newLine),
            SizedBox(height: 13.h),
            _buildSection('NewLure', data.newLure),
            SizedBox(height: 13.h),
            _buildSection('NewAccessories', data.newAccessories),
            SizedBox(height: 13.h),
            _buildSection('NewTerminal', data.newTerminal),
            SizedBox(height: 13.h),
            _buildSection('NewApparel', data.newApparel),
            SizedBox(height: 13.h),
            _buildSection('NewSpare', data.newSpare),
            SizedBox(height: 13.h),
            _buildSection('Featured', data.featured),
            SizedBox(height: 13.h),
            // Brandd(data.featBrands),
          ];

          return ListView.builder(
            padding: EdgeInsets.zero,
            itemCount: sections.length,
            itemBuilder: (context, index) {
              return sections[index];
            },
          );
        }
      }),
    );
  }

  Widget _buildCarousel(List<Sliderss> sliders) {
    final controller = Get.put(HomeController());
    return Column(
      children: [
        CarouselSlider(
          options: CarouselOptions(
            height: 150.h,
            enlargeCenterPage: true,
            aspectRatio: 16 / 9,
            viewportFraction: 0.9,
            onPageChanged: (index, reason) {
              controller.setActiveIndex(index);
            },
          ),
          items: sliders.map((slider) {
            return Builder(
              builder: (BuildContext context) {
                return Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    image: DecorationImage(
                      image: NetworkImage(
                          "${RestApi.Image_Url}/home-slider/${slider.imgName}"),
                      fit: BoxFit.cover,
                    ),
                  ),
                );
              },
            );
          }).toList(),
        ),
        SizedBox(height: 8),
        Obx(() {
          return AnimatedSmoothIndicator(
            activeIndex: controller.activeIndex
                .value,
            count: sliders.length,
            effect: ExpandingDotsEffect(
              activeDotColor: Colors.black,
              dotColor: Colors.grey.shade300,
              dotHeight: 8.0,
              dotWidth: 8.0,
              expansionFactor: 3.0,
            ),
          );
        }),
      ],
    );
  }

  // Section Builder
  Widget _buildSection(
      String title,
      List<Product> products,
      ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          child: Text(
            title,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
        SizedBox(
          height: 10.h,
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 13.w),
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.8,
            ),
            shrinkWrap: true,
            physics:
            const NeverScrollableScrollPhysics(),
            itemCount: products.length,
            itemBuilder: (context, index) {
              final product = products[index];
              return GestureDetector(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.shade200,
                        blurRadius: 5,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        SizedBox(height: 10.h),
                        Image.network(
                          "${RestApi.Image_Url}/product/thumb_images/${product.productImage}",
                          height: 100,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                          const Icon(Icons.broken_image, size: 50),
                        ),
                        Text(
                          product.name,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '\₹${product.productPrice}',
                              style: const TextStyle(
                                fontSize: 14,
                                color: Colors.green,
                              ),
                            ),
                          ],
                        ),
                      ],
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

  Widget Brandd(List<Brand> brand) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 50.h,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: brand.length,
            itemBuilder: (context, index) {
              final product = brand[index];
              return GestureDetector(
                onTap: () {
                  Get.to(BrandProductsPagesss(
                    brandName: product.name,
                    BrandId: product.id,
                  ));
                },
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10.w),
                  child: Container(
                    width: 140.w,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: Colors.grey),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.shade200,
                          blurRadius: 4,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Image.network(
                      "${RestApi.Image_Url}/brands/logo/${product.brandImage}",
                      width: 138.w,
                      height: 80.h,
                      fit: BoxFit.fill,
                      errorBuilder: (context, error, stackTrace) {
                        return Icon(Icons.image_outlined);
                      },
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

  Widget categoryy(List<Category> category) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "Category",
              style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.bold),
            )
          ],
        ),
        SizedBox(height: 16.h),
        GridView.builder(
          scrollDirection: Axis.vertical,
          shrinkWrap: true,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 20,
            mainAxisSpacing: 15,
            mainAxisExtent: 90,
            // childAspectRatio: 0.8,
          ),
          itemCount: category.length,
          physics: NeverScrollableScrollPhysics(),
          itemBuilder: (context, index) {
            final item = category[index];
            final ImageUrl =
                "${RestApi.Image_Url}/category/${item.catImage}";
            return GestureDetector(
              onTap: () {
                Get.to(() => CatProPage(
                  CatId: item.id,
                  catName: item.name,
                ));
              },
              child: Column(
                children: [
                  Container(
                    width: 60.w,
                    height: 52.h,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(30.r),
                      color: Colors.white,
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(
                          30.r),
                      child: Image.network(
                        ImageUrl,
                        fit: BoxFit.fill,
                        errorBuilder: (context, error, stackTrace) {
                          return Icon(
                            Icons.image_not_supported_outlined,
                            size: 30.w,
                            color: Colors.grey.shade400,
                          );
                        },
                      ),
                    ),
                  ),
                  Text(
                    item.name.toString(),
                    style: TextStyle(fontSize: 10.sp),
                  )
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}
