import 'dart:convert';
import 'package:armaan_mini_market/widgets/custom_network_image.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:armaan_mini_market/constants/app_colors.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get_storage/get_storage.dart';
import 'package:armaan_mini_market/presentation/Search/search_controller.dart';
import '../../data/apiClient/api.dart';
import '../../data/models/models.dart';
import '../Cart/cart_controller.dart';
import '../Language Selection/language_controller.dart';
import '../home_screen/page/home_page.dart';
import 'package:http/http.dart' as http;

import '../products_detail/ProductDetail.dart';

class SearchPage extends StatelessWidget {
  final String query; // Received from HomePage

  SearchPage({Key? key, required this.query}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final SearchPoductController searchController =
        Get.put(SearchPoductController());
    final WelcomeController languagecontroller = Get.put(WelcomeController());
    final CartController cartController = Get.put(CartController());
    final token = GetStorage().read('access_token');
    GetStorage Box = GetStorage();
    Map<int, RxInt> quantityMap = {};
    WidgetsBinding.instance.addPostFrameCallback((_) {
      searchController.searchProducts(query);
    });

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          leading: IconButton(
            icon: Container(
                height: 22.h,
                width: 26.w,
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30.r)),
                child: Center(
                    child: Icon(
                  Icons.arrow_back_ios_rounded,
                  color: AppColors.primary,
                  size: 20.sp,
                ))),
            onPressed: () {
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
          ),
          iconTheme: IconThemeData(color: Colors.white),
          backgroundColor: AppColors.primary,
          title: Text("Search Products", style: TextStyle(color: Colors.white)),
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              TextField(
                controller: searchController.searchTextController,
                decoration: InputDecoration(
                  hintText: languagecontroller.searchText,
                  hintStyle: TextStyle(fontSize: 16.sp, color: Colors.grey),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10.r),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  suffixIcon: IconButton(
                    icon: Icon(Icons.search, color: AppColors.primary),
                    onPressed: () {
                      String query =
                          searchController.searchTextController.text.trim();
                      if (query.isNotEmpty) {
                        searchController.searchProducts(query);
                      }
                    },
                  ),
                  fillColor: Colors.grey.shade100,
                  contentPadding: EdgeInsets.symmetric(
                    vertical: 12.h,
                    horizontal: 15.w,
                  ),
                ),
              ),
              SizedBox(height: 20),
              Obx(() {
                if (searchController.isLoading.value) {
                  return Center(child: CircularProgressIndicator());
                }
                if (searchController.popularProducts.isEmpty) {
                  return Center(child: Text("No products found"));
                }
                return Expanded(
                  child: GridView.builder(
                    padding:
                        EdgeInsets.symmetric(horizontal: 10.w, vertical: 12.h),
                    itemCount: searchController.popularProducts.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 0.8,
                        crossAxisSpacing:
                            GetStorage().read('selectedButton') == 'laundry'
                                ? 18
                                : 18,
                        mainAxisSpacing:
                            GetStorage().read('selectedButton') == 'laundry'
                                ? 20
                                : 20,
                        mainAxisExtent: ScreenUtil().screenHeight < 1024
                            ? Box.read('selectedButton') == 'laundry'
                                ? 300
                                : 254
                            : Box.read('selectedButton') == 'grocery'
                                ? ScreenUtil().screenWidth > 1024
                                    ? 266
                                    : 500
                                : ScreenUtil().screenWidth > 1024
                                    ? 300
                                    : 600),
                    itemBuilder: (context, index) {
                      final product = searchController.popularProducts[index];
                      RxBool isSelected = false.obs;
                      quantityMap.putIfAbsent(product.product.id, () => 1.obs);
                      return GestureDetector(
                        onTap: () {
                          isSelected.value = !isSelected.value;
                          if (isSelected.value) {
                            String priceToPost = product.price.toString();
                            if (product.promotionPrice != null) {
                              priceToPost = product.promotionPrice
                                  .toString(); // Use promotionPrice if it's not null
                            }
                            cartController.toggleCart(
                                null,
                                {}.toString(),
                                product.productId,
                                product.product.name,
                                priceToPost,
                                product.product.image, {});
                          } // Toggle the selected state
                        },
                        child: IntrinsicHeight(
                          child: Container(
                            width: 160.w,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(15.r),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black26,
                                  blurRadius: 4.0,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Stack(children: [
                              Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        // Icon(Icons.favorite_border,size: 16.sp,),
                                        GestureDetector(
                                          onTap: () {
                                            // Pass the dynamic productId when navigating to the ProductPage
                                            Navigator.of(context).push(
                                                MaterialPageRoute(
                                                    builder: (_) =>
                                                        ProductDetail(
                                                            productId: product
                                                                .productId)));
                                          },
                                          child: Icon(
                                            Icons.info_outline,
                                            color: Colors.green.shade800,
                                            size: 20.sp,
                                          ),
                                        )
                                      ],
                                    ),
                                    SizedBox(
                                      height: 8.h,
                                    ),
                                    Expanded(
                                      child: Center(
                                        child: CustomNetworkImage(
                                          fit: BoxFit.contain,
                                          width: 100.w,
                                          imageUrl:
                                              '${Api.ImageUrl}/products/${product.product.image}',
                                          errorWidget: Icon(
                                            Icons.hide_image_outlined,
                                            size: 70.sp,
                                            color: Colors.grey,
                                          ),
                                        ),
                                      ),
                                    ),
                                    // SizedBox(height: 6.h,),
                                    Padding(
                                      padding:
                                          EdgeInsets.symmetric(horizontal: 6.w),
                                      child: Text(
                                        product.product.name,
                                        style: TextStyle(
                                          fontSize: 8.sp,
                                          fontWeight: FontWeight.w700,
                                        ),
                                        textAlign: TextAlign.start,
                                        // overflow: TextOverflow.ellipsis,
                                        // maxLines: 4,
                                      ),
                                    ),
                                    Padding(
                                      padding:
                                          EdgeInsets.symmetric(horizontal: 6.w),
                                      child: Text(
                                        product.product.packaging,
                                        style: TextStyle(
                                          fontSize: 8.sp,
                                          color: Colors.grey.shade600,
                                          fontWeight: FontWeight.w700,
                                        ),
                                        textAlign: TextAlign.start,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    // Spacer(),
                                    SizedBox(
                                      height: 4.h,
                                    ),
                                    Padding(
                                      padding:
                                          EdgeInsets.symmetric(horizontal: 6.w),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          (product.promotionPrice == null
                                              // Display the regular price if no promotion price
                                              ? Text(
                                                  '\AED${product.price}',
                                                  style: TextStyle(
                                                    fontSize: 8.sp,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                )
                                              // If promotion price is not null, show both prices
                                              : Row(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      '\AED${product.price}',
                                                      style: TextStyle(
                                                        fontSize: 8.sp,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        decoration:
                                                            TextDecoration
                                                                .lineThrough,
                                                      ),
                                                    ),
                                                    Text(
                                                      '\AED${product.promotionPrice}',
                                                      style: TextStyle(
                                                        fontSize: 8.sp,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                      ),
                                                    ),
                                                  ],
                                                )),
                                          Obx(() {
                                            final isInLocalCart = cartController
                                                .isInCart(product.productId);
                                            final isInServerCart =
                                                cartController.fetchedcartItems
                                                    .any((fetchedItem) =>
                                                        fetchedItem[
                                                            'product_id'] ==
                                                        product.productId);

                                            final isInCart =
                                                isInLocalCart || isInServerCart;
                                            String priceToPost =
                                                product.price.toString();
                                            if (product.promotionPrice !=
                                                null) {
                                              priceToPost = product
                                                  .promotionPrice
                                                  .toString(); // Use promotionPrice if it's not null
                                            }
                                            return GestureDetector(
                                              onTap: isInCart
                                                  ? null
                                                  : () {
                                                      cartController.toggleCart(
                                                          null,
                                                          {}.toString(),
                                                          product.productId,
                                                          product.product.name,
                                                          priceToPost,
                                                          product.product.image,
                                                          {});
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
                                final quantity = quantityMap[
                                        product.product.id]!
                                    .value; // Ensure quantity has a default value
                                return isSelected.value
                                    ? Positioned.fill(
                                        child: Container(
                                          decoration: BoxDecoration(
                                            color:
                                                Colors.black.withOpacity(0.4),
                                            borderRadius:
                                                BorderRadius.circular(15.r),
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
                                                  ),
                                                  onPressed: () {
                                                    if (quantity > 1) {
                                                      cartController
                                                          .updateQuantity(
                                                              product
                                                                  .product.id,
                                                              -1);
                                                      quantityMap[product
                                                                  .product.id]!
                                                              .value =
                                                          quantity -
                                                              1; // Update using .value
                                                    } else if (quantity == 1) {
                                                      final productId =
                                                          product.product.id;
                                                      if (token != null) {
                                                        cartController
                                                            .removeItemFromCart(
                                                                productId);
                                                      } else {
                                                        cartController
                                                            .removeFromCart(
                                                          product.product.name,
                                                          (product.product
                                                                      .price ??
                                                                  0)
                                                              .toString(),
                                                          product.product.image,
                                                          product.product.type,
                                                        );
                                                      }
                                                      quantityMap[product
                                                                  .product.id]!
                                                              .value =
                                                          1; // Set quantity to 0 after removal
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
                                                    if (quantity == 0) {
                                                      quantityMap[product
                                                                  .product.id]!
                                                              .value =
                                                          1; // Set to 1 if it was 0
                                                      cartController.toggleCart(
                                                        product.product.id,
                                                        {}.toString(),
                                                        product.product.id,
                                                        product.product.name,
                                                        product.price
                                                            .toString(),
                                                        product.product.image,
                                                        {},
                                                      );
                                                    } else {
                                                      cartController
                                                          .updateQuantity(
                                                              product
                                                                  .product.id,
                                                              1);
                                                      quantityMap[product
                                                                  .product.id]!
                                                              .value =
                                                          quantity +
                                                              1; // Increment quantity
                                                    }
                                                  },
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      )
                                    : SizedBox.shrink();
                              }),
                            ]),
                          ),
                        ),
                      );
                    },
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}
