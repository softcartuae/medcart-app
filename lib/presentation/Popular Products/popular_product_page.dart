import 'package:flutter/material.dart';
import 'package:armaan_mini_market/constants/app_colors.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../data/apiClient/api.dart';
import '../Cart/cart_controller.dart';
import '../Language Selection/language_controller.dart';
import '../Popular Products/popular_products_view.dart';
import '../favorite/fav_controller.dart';
import '../Products/products_controller.dart';
import '../home_screen/controller/home_controller.dart';
import '../products_detail/ProductDetail.dart';

class PopularProductPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final CartController cartController = Get.put(CartController());
    final FavoriteController favoriteController = Get.put(FavoriteController());
    final HomeController homeController = Get.put(HomeController());
    final WelcomeController languageController = Get.put(WelcomeController());
    final token = GetStorage().read('access_token');
    Map<int, RxInt> quantityMap = {};
    return FutureBuilder<void>(
      future: homeController
          .fetchPopularProductsBasedOnToken(), // Call the fetch function
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator());
        } else if (snapshot.connectionState == ConnectionState.done) {
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          } else if (homeController.popularProducts.isEmpty) {
            return Center(child: Text(""));
            // No popular products available
          } else {
            return Column(
              children: [
                Padding(
                  padding:
                      EdgeInsets.symmetric(horizontal: 11.w, vertical: 10.h),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        languageController.popularText,
                        style: GoogleFonts.roboto(
                          fontWeight: FontWeight.w600,
                          fontSize:
                              ScreenUtil().screenWidth > 600 ? 16.sp : 18.sp,
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          // showDialog(
                          //   context: context,
                          //   barrierDismissible: false,
                          //   builder: (BuildContext context) {
                          //     return Center(
                          //       child: SizedBox(
                          //         width: 50.w,
                          //         height: 50.w,
                          //         child: CircularProgressIndicator(
                          //           strokeWidth: 2,
                          //           color: AppColors.primary,
                          //         ),
                          //       ),
                          //     );
                          //   },
                          // );

                          // Future.delayed(Duration(seconds: 2), () {
                          //   Navigator.of(context).pop();
                          //   Get.to(PopularProductsView());
                          // });
                          Navigator.of(context).push(MaterialPageRoute(
                              builder: (_) => PopularProductsView()));
                        },
                        child: Text(
                          languageController.seeallText,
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
                    height: 220.h,
                    child: ListView.builder(
                      shrinkWrap: true,
                      physics: BouncingScrollPhysics(),
                      scrollDirection: Axis.horizontal,
                      itemCount: homeController.popularProducts.length > 1
                          ? 3
                          : homeController.popularProducts.length + 1,
                      itemBuilder: (context, index) {
                        if (index == homeController.popularProducts.length) {
                          return Container(
                            width: 50.w,
                            margin: EdgeInsets.symmetric(horizontal: 8.w),
                            alignment: Alignment.center,
                            child: GestureDetector(
                              onTap: () {
                                // showDialog(
                                //   context: context,
                                //   barrierDismissible: false,
                                //   builder: (BuildContext context) {
                                //     return Center(
                                //       child: SizedBox(
                                //         width: 50.w,
                                //         height: 50.w,
                                //         child: CircularProgressIndicator(
                                //           strokeWidth: 2.w,
                                //           color: AppColors.primary,
                                //         ),
                                //       ),
                                //     );
                                //   },
                                // );
                                //
                                // Future.delayed(Duration(seconds: 2), () {
                                //   Navigator.of(context).pop();
                                //   Get.to(PopularProductsView());
                                // });
                                Navigator.of(context).push(MaterialPageRoute(
                                    builder: (_) => PopularProductsView()));
                              },
                              child: Icon(
                                size: 40.sp,
                                Icons.arrow_forward,
                                color: AppColors.primary,
                              ),
                            ),
                          );
                        }

                        final item = homeController.popularProducts[index];
                        RxBool isSelected = false.obs;
                        quantityMap.putIfAbsent(item.product.id, () => 1.obs);

                        return GestureDetector(
                          onTap: () {
                            isSelected.value = !isSelected.value;
                            if (isSelected.value) {
                              String priceToPost = item.price.toString();
                              if (item.promotionPrice != null) {
                                priceToPost = item.promotionPrice
                                    .toString(); // Use promotionPrice if it's not null
                              }
                              cartController.toggleCart(
                                null,
                                {}.toString(),
                                item.product.id,
                                item.product.name,
                                priceToPost,
                                item.product.image,
                                {},
                              );
                            } // Toggle the selected state
                          },
                          child: Container(
                            width: 150.w,
                            margin: EdgeInsets.symmetric(horizontal: 8.w),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              boxShadow: [
                                BoxShadow(color: Colors.grey.shade400)
                              ],
                              borderRadius: BorderRadius.circular(15.r),
                              border: Border.all(color: Colors.grey.shade200),
                            ),
                            child: Stack(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          // Icon(
                                          //   Icons.favorite_border,
                                          //   color: Colors.grey,
                                          //   size: 16.sp,
                                          // ),
                                          GestureDetector(
                                            onTap: () {
                                              // Pass the dynamic productId when navigating to the ProductPage
                                              Navigator.of(context).push(
                                                  MaterialPageRoute(
                                                      builder: (_) =>
                                                          ProductDetail(
                                                              productId: item
                                                                  .productId)));
                                              print(item.productId);
                                            },
                                            child: Icon(
                                              Icons.info_outline,
                                              color: Colors.green.shade800,
                                              size: 20.sp,
                                            ),
                                          ),
                                          if (GetStorage()
                                                  .read('access_token') !=
                                              null)
                                            GestureDetector(
                                              onTap: () {
                                                bool isAlreadyWishlisted =
                                                    homeController.wishlist
                                                        .contains(
                                                            item.productId);
                                                homeController.toggleWishlist(
                                                    item.productId,
                                                    isAlreadyWishlisted);
                                              },
                                              child: Obx(() {
                                                // Check if the wishlist contains the item
                                                bool isWishlisted =
                                                    homeController
                                                        .wishlist
                                                        .contains(
                                                            item.productId);
                                                bool hasWishlistItem =
                                                    item.wishlistItem != null;
                                                return Icon(
                                                  isWishlisted ||
                                                          hasWishlistItem
                                                      ? Icons.favorite
                                                      : Icons.favorite_border,
                                                  color: isWishlisted ||
                                                          hasWishlistItem
                                                      ? AppColors.primary
                                                      : Colors
                                                          .black, // Black for border
                                                  size: 20.sp,
                                                );
                                              }),
                                            )
                                        ],
                                      ),
                                      SizedBox(
                                        height: 8.h,
                                      ),
                                      Expanded(
                                        child: Center(
                                          child: Image.network(
                                            '${Api.ImageUrl}/products/${item.product.image}',
                                            fit: BoxFit.contain,
                                            width: 100.w,
                                            height: 100.h,
                                            errorBuilder:
                                                (context, error, stackTrace) {
                                              return Icon(
                                                Icons
                                                    .image_not_supported_outlined,
                                                size: 80.w,
                                                color: Colors.grey.shade400,
                                              );
                                            },
                                          ),
                                        ),
                                      ),
                                      // SizedBox(height: 6.h,),
                                      Padding(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 6.w),
                                        child: Text(
                                          item.product.name,
                                          style: TextStyle(
                                            fontSize: 8.sp,
                                            fontWeight: FontWeight.w700,
                                          ),
                                          textAlign: TextAlign.start,
                                          overflow: TextOverflow.ellipsis,
                                          maxLines: 4,
                                        ),
                                      ),
                                      Padding(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 6.w,
                                        ),
                                        child: Text(
                                          item.product.packaging,
                                          style: TextStyle(
                                            fontSize: 8.sp,
                                            color: Colors.grey.shade600,
                                            fontWeight: FontWeight.w700,
                                          ),
                                          textAlign: TextAlign.start,
                                          overflow: TextOverflow.ellipsis,
                                          maxLines: 4,
                                        ),
                                      ),
                                      // Spacer(),
                                      SizedBox(
                                        height: 6.h,
                                      ),
                                      Padding(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 8.w),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            if (item.promotionPrice == null)
                                              Text(
                                                '\AED${item.price}',
                                                style: TextStyle(
                                                  fontSize: 8.sp,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              )
                                            else
                                              Row(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    '\AED${item.price}',
                                                    style: TextStyle(
                                                      fontSize: 8.sp,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      decoration: TextDecoration
                                                          .lineThrough,
                                                    ),
                                                  ),
                                                  Text(
                                                    '\AED${item.promotionPrice}',
                                                    style: TextStyle(
                                                      fontSize: 8.sp,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            Obx(() {
                                              final isInLocalCart =
                                                  cartController.isInCart(
                                                      item.product.id);
                                              final isInServerCart =
                                                  cartController
                                                      .fetchedcartItems
                                                      .any((fetchedItem) =>
                                                          fetchedItem[
                                                              'product_id'] ==
                                                          item.product.id);

                                              final isInCart = isInLocalCart ||
                                                  isInServerCart;

                                              return GestureDetector(
                                                onTap: isInCart
                                                    ? null
                                                    : () {
                                                        String priceToPost =
                                                            item.price
                                                                .toString();
                                                        if (item.promotionPrice !=
                                                            null) {
                                                          priceToPost = item
                                                              .promotionPrice
                                                              .toString(); // Use promotionPrice if it's not null
                                                        }
                                                        cartController
                                                            .toggleCart(
                                                          null,
                                                          {}.toString(),
                                                          item.product.id,
                                                          item.product.name,
                                                          priceToPost,
                                                          item.product.image,
                                                          {},
                                                        );
                                                      },
                                                child: Icon(
                                                  isInCart
                                                      ? Icons.shopping_cart
                                                      : Icons
                                                          .shopping_cart_outlined,
                                                  color: isInCart
                                                      ? AppColors.primary
                                                      : Colors.grey,
                                                  size: 16.sp,
                                                ),
                                              );
                                            }),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Obx(() {
                                  final quantity = quantityMap[item.product.id]!
                                      .value; // Use .value for RxInt
                                  return isSelected.value
                                      ? Positioned.fill(
                                          child: Container(
                                            decoration: BoxDecoration(
                                              color:
                                                  Colors.black.withOpacity(0.4),
                                              borderRadius:
                                                  BorderRadius.circular(13.r),
                                            ),
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.spaceEvenly,
                                              children: [
                                                Container(
                                                  decoration: BoxDecoration(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            14.r),
                                                    color: Colors.white,
                                                  ),
                                                  child: IconButton(
                                                    icon: Icon(
                                                      Icons.remove,
                                                      color: (quantity) > 1
                                                          ? AppColors
                                                              .primary
                                                          : Colors.grey,
                                                    ),
                                                    onPressed: () {
                                                      if (quantity > 1) {
                                                        // Reduce the quantity by 1
                                                        cartController
                                                            .updateQuantity(
                                                                item.product.id,
                                                                -1);
                                                        quantityMap[
                                                                    item.product
                                                                        .id]!
                                                                .value =
                                                            quantity -
                                                                1; // Update using .value
                                                      } else {
                                                        // If quantity is 1, remove the item from the cart
                                                        final productId =
                                                            item.product.id;
                                                        if (token != null) {
                                                          cartController
                                                              .removeItemFromCart(
                                                                  productId);
                                                          isSelected.value =
                                                              false;
                                                        } else {
                                                          cartController
                                                              .removeFromCart(
                                                            item.product.name,
                                                            (item.product
                                                                        .price ??
                                                                    0)
                                                                .toString(),
                                                            item.product.image,
                                                            item.product.type,
                                                          );
                                                          isSelected.value =
                                                              false;
                                                        }
                                                      }
                                                    },
                                                  ),
                                                ),
                                                Text(
                                                  '$quantity',
                                                  style: TextStyle(
                                                    fontWeight: FontWeight.w600,
                                                    color: Colors.white,
                                                    fontSize: 14.sp,
                                                  ),
                                                ),
                                                Container(
                                                  decoration: BoxDecoration(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            14.r),
                                                    color: Colors.white,
                                                  ),
                                                  child: IconButton(
                                                    icon: Icon(
                                                      Icons.add,
                                                      color:
                                                          Colors.green.shade800,
                                                    ),
                                                    onPressed: () {
                                                      cartController
                                                          .updateQuantity(
                                                              item.product.id,
                                                              1);
                                                      quantityMap[item
                                                                  .product.id]!
                                                              .value =
                                                          quantity +
                                                              1; // Update using .value
                                                    },
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        )
                                      : SizedBox.shrink();
                                }),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            );
          }
        } else {
          return SizedBox();
        }
      },
    );
  }
}
