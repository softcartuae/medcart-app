import 'package:flutter/cupertino.dart';
import 'package:armaan_mini_market/widgets/custom_network_image.dart';
import 'package:flutter/material.dart';
import 'package:armaan_mini_market/constants/app_colors.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../data/apiClient/api.dart';
import '../Cart/cart_controller.dart';
import '../Categories/categories_detail.dart';
import '../Language Selection/language_controller.dart';
import '../home_screen/controller/home_controller.dart';
import 'most_popular_view.dart';

class MostPopularPage extends StatelessWidget {
  final CartController cartController = Get.put(CartController());
  final HomeController homeController = Get.put(HomeController());
  final WelcomeController languagecontroller = Get.put(WelcomeController());

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future:
          homeController.fetchPopularCategories(), // Call the fetch method here
      builder: (BuildContext context, AsyncSnapshot<void> snapshot) {
        if (homeController.isLoading.value) {
          return Center(child: CircularProgressIndicator());
        }

        if (homeController.popularCategories.isEmpty) {
          return Center(child: Text(''));
        }

        return Column(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 11.w, vertical: 10.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    languagecontroller.mostText,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: ScreenUtil().screenWidth > 600 ? 16.sp : 18.sp,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      showDialog(
                        context: context,
                        barrierDismissible: false,
                        builder: (BuildContext context) {
                          return Center(
                            child: SizedBox(
                              width: 50.w,
                              height: 50.w,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.primary,
                              ),
                            ),
                          );
                        },
                      );

                      Future.delayed(Duration(seconds: 2), () {
                        Navigator.of(context).pop();
                        Get.to(MostPopularView());
                      });
                    },
                    child: Text(
                      languagecontroller.seeallText,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14.sp,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              child: SizedBox(
                height: 138.h,
                child: ListView.builder(
                  shrinkWrap: true,
                  physics: BouncingScrollPhysics(),
                  scrollDirection: Axis.horizontal,
                  itemCount: homeController.popularCategories.length,
                  itemBuilder: (context, index) {
                    final item = homeController.popularCategories[index];
                    final category = homeController.categories[index];
                    return GestureDetector(
                      onTap: () {
                        Get.to(() => DetailPage(
                              categoryId: category.id.toString(),
                              categoryName: category.name,
                            ));
                      },
                      child: IntrinsicHeight(
                        child: Container(
                          width: 128.w,
                          margin: EdgeInsets.symmetric(horizontal: 8.w),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            boxShadow: [BoxShadow(color: Colors.grey)],
                            borderRadius: BorderRadius.circular(15.r),
                            border: Border.all(color: Colors.grey.shade200),
                            // image: DecorationImage(
                            //   image: NetworkImage(
                            //     '${Api.ImageUrl}/categories/${item.image}',
                            //   ),
                            //   fit: BoxFit.contain,
                            //   alignment: Alignment(0, -1),
                            // ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              CustomNetworkImage(
                                imageUrl:
                                    '${Api.ImageUrl}/categories/${item.image}',
                                fit: BoxFit.contain,
                                width: 100.w,
                                errorWidget: Icon(
                                  Icons.photo,
                                  size: 100.sp,
                                ),
                              ),
                              Spacer(),
                              Center(
                                child: Text(
                                  item.name,
                                  style: TextStyle(
                                    fontSize: 10.sp,
                                    fontWeight: FontWeight.w700,
                                  ),
                                  textAlign: TextAlign.start,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              SizedBox(
                                height: 14.h,
                              )
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
