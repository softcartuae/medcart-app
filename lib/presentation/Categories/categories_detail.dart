import 'package:armaan_mini_market/constants/app_colors.dart';
import 'package:armaan_mini_market/widgets/button/button.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_storage/get_storage.dart';
import 'package:shimmer/shimmer.dart';
import '../../data/apiClient/api.dart';
import '../../data/models/models.dart';
import '../Cart/cart_controller.dart';
import '../Products/products_controller.dart';
import '../bottomnav/controller/bottomnav_controller.dart';

import '../favorite/fav_controller.dart';
import '../home_screen/controller/home_controller.dart';
import '../organic/organic_page.dart';
import '../products_detail/ProductDetail.dart';

class DetailPage extends StatelessWidget {
  final String categoryId;
  Map<int, List<int>> selectedServices = {};
  final String categoryName;
  final ProductsController productController = Get.put(ProductsController());
  final CartController cartController = Get.put(CartController());
  final HomeController homeController = Get.put(HomeController());
  final FavoriteController favoriteController = Get.put(FavoriteController());
  final BottomNavController bottomNavController =
      Get.put(BottomNavController());

  GetStorage Box = GetStorage();
  DetailPage({
    required this.categoryId,
    required this.categoryName,
  });

  Future<List<SubcategoryModel>> _fetchSubcategories() async {
    return await productController.fetchSubcategories(int.parse(categoryId));
  }

  @override
  Widget build(BuildContext context) {
    final token = GetStorage().read('access_token');
    Map<int, RxInt> quantityMap = {};
    return FutureBuilder<List<SubcategoryModel>>(
      future: _fetchSubcategories(), // Fetch subcategories here
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Center(child: Text("Error: ${snapshot.error}"));
        } else {
          final subcategories = snapshot.data!;
          final hasSubcategories = subcategories.isNotEmpty;

          return DefaultTabController(
            length: hasSubcategories ? subcategories.length + 1 : 1,
            // initialIndex: hasSubcategories?1:0,
            initialIndex: 0,
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Scaffold(
                  appBar: AppBar(
                    leading: IconButton(
                      icon: Container(
                        height: 22.h,
                        width: 26.w,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(30.r),
                        ),
                        child: Center(
                          child: Icon(
                            Icons.arrow_back_ios_rounded,
                            color: AppColors.primary,
                            size: 20.sp,
                          ),
                        ),
                      ),
                      onPressed: () {
                        Navigator.of(context)
                            .popUntil((route) => route.isFirst);
                      },
                    ),
                    iconTheme: const IconThemeData(color: Colors.white),
                    title: Text(
                      categoryName,
                      style: const TextStyle(color: Colors.white),
                    ),
                    backgroundColor: AppColors.primary,
                    bottom: hasSubcategories // Conditionally show TabBar
                        ? TabBar(
                            isScrollable: true,
                            labelColor: Colors
                                .white, // This sets the text color for selected tabs
                            unselectedLabelColor: Colors.white.withOpacity(
                                0.6), // Optional: for unselected tabs
                            labelStyle: const TextStyle(
                              color: Colors.white, // Explicitly set text color
                              fontSize: 14, // Optional: adjust font size
                              fontWeight: FontWeight
                                  .bold, // Optional: adjust font weight
                            ),
                            unselectedLabelStyle: TextStyle(
                              color: Colors.white.withOpacity(
                                  0.6), // Optional: style for unselected tabs
                            ),
                            indicatorColor: Colors
                                .white, // Optional: color of the selection indicator
                            tabs: [
                              const Tab(text: "All"),
                              ...subcategories
                                  .map((subcategory) => Tab(
                                        text: subcategory.name,
                                      ))
                                  .toList(),
                            ],
                          )
                        : null,
                  ),
                  backgroundColor: Colors.white,
                  body: TabBarView(
                    children: [
                      // First tab: Products
                      FutureBuilder(
                        future: productController
                            .fetchProducts(int.parse(categoryId)),
                        builder: (context, snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return const Center(
                                child: CircularProgressIndicator());
                          } else if (snapshot.hasError) {
                            return Center(
                                child: Text("Error: ${snapshot.error}"));
                          } else {
                            return Obx(() {
                              if (productController.isLoading.value) {
                                return const Center(
                                    child: CircularProgressIndicator());
                              } else if (productController
                                  .productItems.isEmpty) {
                                return const Center(
                                    child: Text("No products found."));
                              } else {
                                return GridView.builder(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 16.w, vertical: 14.h),
                                  gridDelegate:
                                      SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    crossAxisSpacing:
                                        GetStorage().read('selectedButton') ==
                                                'laundry'
                                            ? 18
                                            : 18,
                                    mainAxisSpacing:
                                        GetStorage().read('selectedButton') ==
                                                'laundry'
                                            ? 20
                                            : 20,
                                    mainAxisExtent: ScreenUtil().screenHeight <
                                            1024
                                        ? Box.read('selectedButton') ==
                                                'laundry'
                                            ? 280
                                            : 254
                                        : Box.read('selectedButton') ==
                                                'grocery'
                                            ? ScreenUtil().screenWidth > 1024
                                                ? 266
                                                : 500
                                            : ScreenUtil().screenWidth > 1024
                                                ? 300
                                                : 600,
                                  ),
                                  itemCount:
                                      productController.productItems.length,
                                  itemBuilder: (context, index) {
                                    final item =
                                        productController.productItems[index];
                                    Map<int, Map<String, dynamic>>
                                        selectedServices = {};
                                    RxBool isSelected = false.obs;
                                    quantityMap.putIfAbsent(
                                        item.product.id, () => 1.obs);

                                    return GestureDetector(
                                      onTap: () {
                                        Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (_) => ProductDetail(
                                                productId: item.id),
                                          ),
                                        );

                                        //   if (GetStorage()
                                        //           .read('selectedButton') ==
                                        //       'grocery') {
                                        //     isSelected.value =
                                        //         !isSelected.value;
                                        //     if (isSelected.value) {
                                        //       String priceToPost =
                                        //           item.price.toString();
                                        //       if (item.promotionPrice != null) {
                                        //         priceToPost = item
                                        //             .promotionPrice
                                        //             .toString();
                                        //       }
                                        //       cartController.toggleCart(
                                        //         null,
                                        //         item.product.type,
                                        //         item.productId,
                                        //         item.product.name,
                                        //         priceToPost,
                                        //         item.product.image,
                                        //         selectedServices,
                                        //       );
                                        //     }
                                        //   }
                                        // }
                                      },
                                      child: IntrinsicHeight(
                                        child: Container(
                                          width: 160.w,
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius:
                                                BorderRadius.circular(15.r),
                                            boxShadow: const [
                                              BoxShadow(
                                                color: Colors.black26,
                                                blurRadius: 4.0,
                                                offset: Offset(0, 2),
                                              ),
                                            ],
                                          ),
                                          child: Stack(
                                            children: [
                                              Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Padding(
                                                    padding:
                                                        const EdgeInsets.all(
                                                            8.0),
                                                    child: Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .spaceBetween,
                                                      children: [
                                                        Box.read('selectedButton') ==
                                                                'grocery'
                                                            ? GestureDetector(
                                                                onTap: () {
                                                                  Navigator.of(
                                                                          context)
                                                                      .push(
                                                                    MaterialPageRoute(
                                                                      builder: (_) =>
                                                                          ProductDetail(
                                                                              productId: item.id),
                                                                    ),
                                                                  );
                                                                },
                                                                child: Icon(
                                                                  Icons
                                                                      .info_outline,
                                                                  color: Colors
                                                                      .green
                                                                      .shade800,
                                                                  size: 20.sp,
                                                                ),
                                                              )
                                                            : const SizedBox
                                                                .shrink(),
                                                        if (GetStorage().read(
                                                                'access_token') !=
                                                            null)
                                                          GestureDetector(
                                                            onTap: () {
                                                              bool
                                                                  isAlreadyWishlisted =
                                                                  homeController
                                                                      .wishlist
                                                                      .contains(
                                                                          item.productId);
                                                              homeController
                                                                  .toggleWishlist(
                                                                      item.id,
                                                                      isAlreadyWishlisted);
                                                            },
                                                            child: Obx(() {
                                                              // Check if the wishlist contains the item
                                                              bool
                                                                  isWishlisted =
                                                                  homeController
                                                                      .wishlist
                                                                      .contains(
                                                                          item.id);
                                                              bool
                                                                  hasWishlistItem =
                                                                  item.wishlistItem !=
                                                                      null;
                                                              return Icon(
                                                                isWishlisted ||
                                                                        hasWishlistItem
                                                                    ? Icons
                                                                        .favorite
                                                                    : Icons
                                                                        .favorite_border,
                                                                color: isWishlisted ||
                                                                        hasWishlistItem
                                                                    ? AppColors
                                                                        .primary
                                                                    : Colors
                                                                        .black, // Black for border
                                                                size: 20.sp,
                                                              );
                                                            }),
                                                          )
                                                      ],
                                                    ),
                                                  ),
                                                  SizedBox(height: 8.h),
                                                  Expanded(
                                                    child: Center(
                                                      child: item.product.image
                                                              .isNotEmpty
                                                          ? CachedNetworkImage(
                                                              imageUrl:
                                                                  '${Api.ImageUrl}/products/${item.product.image}',
                                                              fit: BoxFit
                                                                  .contain,
                                                              height: 100.h,
                                                              width: 100.w,
                                                              placeholder: (context,
                                                                      url) =>
                                                                  const Center(
                                                                child:
                                                                    CircularProgressIndicator(),
                                                              ),
                                                              errorWidget:
                                                                  (context, url,
                                                                          error) =>
                                                                      Icon(
                                                                Icons
                                                                    .hide_image_outlined,
                                                                size: 70.sp,
                                                                color:
                                                                    Colors.grey,
                                                              ),
                                                            )
                                                          : Icon(
                                                              Icons
                                                                  .hide_image_outlined,
                                                              size: 70.sp,
                                                              color:
                                                                  Colors.grey,
                                                            ),
                                                    ),
                                                  ),
                                                  Padding(
                                                    padding:
                                                        EdgeInsets.symmetric(
                                                            horizontal: 7.w),
                                                    child: Text(
                                                      item.product.name,
                                                      style: TextStyle(
                                                        fontSize: 8.sp,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                      ),
                                                      textAlign:
                                                          TextAlign.start,
                                                    ),
                                                  ),
                                                  Padding(
                                                    padding:
                                                        EdgeInsets.symmetric(
                                                            horizontal: 7.w),
                                                    child: Text(
                                                      item.product.packaging,
                                                      style: TextStyle(
                                                        fontSize: 8.sp,
                                                        color: Colors
                                                            .grey.shade600,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                      ),
                                                      textAlign:
                                                          TextAlign.start,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),
                                                  ),
                                                  Box.read('selectedButton') ==
                                                          'laundry'
                                                      ? SingleChildScrollView(
                                                          child: Padding(
                                                            padding: EdgeInsets
                                                                .symmetric(
                                                                    horizontal:
                                                                        10.w),
                                                            child: Column(
                                                              children: item
                                                                  .services
                                                                  .map(
                                                                      (service) {
                                                                return Obx(() {
                                                                  bool
                                                                      isSelected =
                                                                      productController
                                                                              .selectedServices[item.id]
                                                                              ?.contains(service.id) ??
                                                                          false;

                                                                  final isInLocalCart =
                                                                      cartController
                                                                          .isInCart(
                                                                              item.id);
                                                                  final isInServerCart =
                                                                      cartController
                                                                          .fetchedcartItems
                                                                          .any(
                                                                    (fetchedItem) =>
                                                                        fetchedItem[
                                                                            'product_id'] ==
                                                                        item.id,
                                                                  );
                                                                  final isInCart =
                                                                      isInLocalCart ||
                                                                          isInServerCart;

                                                                  return GestureDetector(
                                                                    onTap: () {
                                                                      if (isInCart) {
                                                                        Get.snackbar(
                                                                          'Already in Cart',
                                                                          'Remove the item from cart before changing services.',
                                                                          snackPosition:
                                                                              SnackPosition.BOTTOM,
                                                                          backgroundColor:
                                                                              AppColors.primary,
                                                                          colorText:
                                                                              Colors.white,
                                                                        );
                                                                        return;
                                                                      }

                                                                      bool
                                                                          newValue =
                                                                          !isSelected;
                                                                      productController
                                                                          .toggleServiceSelection(
                                                                        item.id,
                                                                        service
                                                                            .id,
                                                                        newValue,
                                                                      );

                                                                      if (newValue) {
                                                                        selectedServices[
                                                                            service.id] = {
                                                                          'name':
                                                                              service.name,
                                                                          'price': service
                                                                              .pivot
                                                                              .price,
                                                                        };
                                                                      } else {
                                                                        selectedServices
                                                                            .remove(service.id);
                                                                      }
                                                                    },
                                                                    child: Row(
                                                                      mainAxisAlignment:
                                                                          MainAxisAlignment
                                                                              .spaceBetween,
                                                                      crossAxisAlignment:
                                                                          CrossAxisAlignment
                                                                              .center,
                                                                      children: [
                                                                        Padding(
                                                                          padding:
                                                                              EdgeInsets.symmetric(vertical: 4.h),
                                                                          child:
                                                                              AnimatedContainer(
                                                                            duration:
                                                                                const Duration(milliseconds: 300),
                                                                            width:
                                                                                30.w,
                                                                            height:
                                                                                14.h,
                                                                            decoration:
                                                                                BoxDecoration(
                                                                              borderRadius: BorderRadius.circular(8.r),
                                                                              color: isSelected ? (isInCart ? Colors.grey : Colors.green) : Colors.grey.shade200,
                                                                              border: Border.all(color: Colors.grey.shade300),
                                                                            ),
                                                                            child:
                                                                                Align(
                                                                              alignment: isSelected ? Alignment.centerRight : Alignment.centerLeft,
                                                                              child: Padding(
                                                                                padding: const EdgeInsets.all(2),
                                                                                child: AnimatedContainer(
                                                                                  duration: const Duration(milliseconds: 300),
                                                                                  width: 11.w,
                                                                                  height: 10.h,
                                                                                  decoration: const BoxDecoration(
                                                                                    shape: BoxShape.circle,
                                                                                    color: Colors.white,
                                                                                  ),
                                                                                ),
                                                                              ),
                                                                            ),
                                                                          ),
                                                                        ),
                                                                        SizedBox(
                                                                            width:
                                                                                5.w),
                                                                        Expanded(
                                                                          child:
                                                                              Text(
                                                                            service.name,
                                                                            style:
                                                                                TextStyle(
                                                                              fontSize: 8.sp,
                                                                              fontWeight: FontWeight.w500,
                                                                              color: Colors.grey.shade600,
                                                                            ),
                                                                          ),
                                                                        ),
                                                                        SizedBox(
                                                                            width:
                                                                                2.w),
                                                                        Text(
                                                                          "AED ${service.pivot.price}",
                                                                          style:
                                                                              TextStyle(
                                                                            fontSize:
                                                                                8.sp,
                                                                            fontWeight:
                                                                                FontWeight.w500,
                                                                            color:
                                                                                Colors.grey.shade600,
                                                                          ),
                                                                        ),
                                                                      ],
                                                                    ),
                                                                  );
                                                                });
                                                              }).toList(),
                                                            ),
                                                          ),
                                                        )
                                                      : const SizedBox.shrink(),
                                                  Padding(
                                                    padding:
                                                        const EdgeInsets.all(
                                                            8.0),
                                                    child: Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .spaceBetween,
                                                      children: [
                                                        Box.read('selectedButton') ==
                                                                'laundry'
                                                            ? Obx(() {
                                                                final totalPrice =
                                                                    productController
                                                                        .calculateTotalPrice(
                                                                            item);
                                                                return Text(
                                                                  'AED $totalPrice',
                                                                  style:
                                                                      TextStyle(
                                                                    fontSize:
                                                                        8.sp,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w700,
                                                                  ),
                                                                );
                                                              })
                                                            : (item.promotionPrice ==
                                                                    null
                                                                ? Text(
                                                                    'AED ${item.price}',
                                                                    style:
                                                                        TextStyle(
                                                                      fontSize:
                                                                          8.sp,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w700,
                                                                    ),
                                                                  )
                                                                : Row(
                                                                    crossAxisAlignment:
                                                                        CrossAxisAlignment
                                                                            .start,
                                                                    children: [
                                                                      Text(
                                                                        'AED ${item.price}',
                                                                        style:
                                                                            TextStyle(
                                                                          fontSize:
                                                                              8.sp,
                                                                          fontWeight:
                                                                              FontWeight.w700,
                                                                          decoration:
                                                                              TextDecoration.lineThrough,
                                                                        ),
                                                                      ),
                                                                      Text(
                                                                        'AED ${item.promotionPrice}',
                                                                        style:
                                                                            TextStyle(
                                                                          fontSize:
                                                                              8.sp,
                                                                          fontWeight:
                                                                              FontWeight.w700,
                                                                        ),
                                                                      ),
                                                                    ],
                                                                  )),
                                                        Obx(() {
                                                          final isInLocalCart =
                                                              cartController
                                                                  .isInCart(
                                                                      item.id);
                                                          final isInServerCart =
                                                              cartController
                                                                  .fetchedcartItems
                                                                  .any((fetchedItem) =>
                                                                      fetchedItem[
                                                                          'product_id'] ==
                                                                      item.id);
                                                          final isInCart =
                                                              isInLocalCart ||
                                                                  isInServerCart;

                                                          String priceToPost =
                                                              item.price
                                                                  .toString();
                                                          if (item.promotionPrice !=
                                                              null) {
                                                            priceToPost = item
                                                                .promotionPrice
                                                                .toString();
                                                          }

                                                          return GestureDetector(
                                                            onTap: () {
                                                              if (GetStorage().read(
                                                                      'selectedButton') ==
                                                                  'grocery') {
                                                                isSelected
                                                                        .value =
                                                                    !isSelected
                                                                        .value;
                                                                if (isSelected
                                                                    .value) {
                                                                  String
                                                                      priceToPost =
                                                                      item.price
                                                                          .toString();
                                                                  if (item.promotionPrice !=
                                                                      null) {
                                                                    priceToPost = item
                                                                        .promotionPrice
                                                                        .toString();
                                                                  }
                                                                  cartController
                                                                      .toggleCart(
                                                                    null,
                                                                    item.product
                                                                        .type,
                                                                    item.id,
                                                                    item.product
                                                                        .name,
                                                                    priceToPost,
                                                                    item.product
                                                                        .image,
                                                                    selectedServices,
                                                                 
                                                                  );
                                                                }
                                                              }

                                                              return;

                                                              // For laundry items - check if services are selected
                                                              // if (GetStorage().read(
                                                              //             'selectedButton') ==
                                                              //         'laundry' &&
                                                              //     selectedServices
                                                              //         .isEmpty) {
                                                              //   Get.snackbar(
                                                              //     'Services Required',
                                                              //     'Please select at least one service before adding to cart',
                                                              //     snackPosition:
                                                              //         SnackPosition
                                                              //             .BOTTOM,
                                                              //   );
                                                              //   return; // Exit without adding to cart
                                                              // }

                                                              // // Proceed with adding to cart
                                                              // cartController
                                                              //     .toggleCart(
                                                              //   null,
                                                              //   item.product
                                                              //       .type,
                                                              //   item.productId,
                                                              //   item.product
                                                              //       .name,
                                                              //   priceToPost,
                                                              //   item.product
                                                              //       .image,
                                                              //   selectedServices, // Will be empty for non-laundry items
                                                              // );
                                                              // selectedServices
                                                              //     .clear();
                                                              // if (productController
                                                              //     .selectedServices
                                                              //     .containsKey(
                                                              //         item.id)) {
                                                              //   productController
                                                              //       .selectedServices[
                                                              //           item.id]!
                                                              //       .clear();
                                                              //   productController
                                                              //       .selectedServices
                                                              //       .refresh(); // Trigger UI update
                                                              // }
                                                            },
                                                            child: Icon(
                                                              isInCart
                                                                  ? Icons
                                                                      .shopping_cart
                                                                  : Icons
                                                                      .shopping_cart_outlined,
                                                              color: isInCart
                                                                  ? AppColors
                                                                      .primary
                                                                  : Colors.grey,
                                                              size: 20.sp,
                                                            ),
                                                          );
                                                        }),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              Box.read('selectedButton') ==
                                                      'grocery'
                                                  ? Obx(() {
                                                      final quantity =
                                                          quantityMap[item
                                                                  .product.id]!
                                                              .value;
                                                      return isSelected.value
                                                          ? Positioned.fill(
                                                              child: Container(
                                                                decoration:
                                                                    BoxDecoration(
                                                                  color: Colors
                                                                      .black
                                                                      .withOpacity(
                                                                          0.4),
                                                                  borderRadius:
                                                                      BorderRadius
                                                                          .circular(
                                                                              15.r),
                                                                ),
                                                                child: Row(
                                                                  mainAxisAlignment:
                                                                      MainAxisAlignment
                                                                          .spaceEvenly,
                                                                  children: [
                                                                    Container(
                                                                      decoration:
                                                                          BoxDecoration(
                                                                        borderRadius:
                                                                            BorderRadius.circular(14.r),
                                                                        color: Colors
                                                                            .white,
                                                                      ),
                                                                      child:
                                                                          IconButton(
                                                                        icon: const Icon(
                                                                            Icons.remove),
                                                                        onPressed:
                                                                            () {
                                                                          if (quantity >
                                                                              1) {
                                                                            cartController.updateQuantity(item.product.id,
                                                                                -1);
                                                                            quantityMap[item.product.id]!.value =
                                                                                quantity - 1;
                                                                          } else {
                                                                            final productId =
                                                                                item.product.id;
                                                                            if (token !=
                                                                                null) {
                                                                              cartController.removeItemFromCart(productId);
                                                                              isSelected.value = false;
                                                                            } else {
                                                                              cartController.removeFromCart(
                                                                                item.product.name,
                                                                                (item.product.price ?? 0).toString(),
                                                                                item.product.image,
                                                                                item.product.type,
                                                                              );
                                                                              isSelected.value = false;
                                                                            }
                                                                          }
                                                                        },
                                                                      ),
                                                                    ),
                                                                    Text(
                                                                      '$quantity',
                                                                      style:
                                                                          TextStyle(
                                                                        fontWeight:
                                                                            FontWeight.w600,
                                                                        color: Colors
                                                                            .white,
                                                                        fontSize:
                                                                            14.sp,
                                                                      ),
                                                                    ),
                                                                    Container(
                                                                      decoration:
                                                                          BoxDecoration(
                                                                        borderRadius:
                                                                            BorderRadius.circular(14.r),
                                                                        color: Colors
                                                                            .white,
                                                                      ),
                                                                      child:
                                                                          IconButton(
                                                                        icon:
                                                                            Icon(
                                                                          Icons
                                                                              .add,
                                                                          color: Colors
                                                                              .green
                                                                              .shade800,
                                                                        ),
                                                                        onPressed:
                                                                            () {
                                                                          cartController.updateQuantity(
                                                                              item.product.id,
                                                                              1);
                                                                          quantityMap[item.product.id]!.value =
                                                                              quantity + 1;
                                                                        },
                                                                      ),
                                                                    ),
                                                                  ],
                                                                ),
                                                              ),
                                                            )
                                                          : const SizedBox
                                                              .shrink();
                                                    })
                                                  : const SizedBox(),
                                            ],
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                );
                              }
                            });
                          }
                        },
                      ),
                      // Subcategory pages (only if subcategories exist)
                      if (hasSubcategories)
                        ...subcategories
                            .map((subcategory) =>
                                SubcategoryPage(subcategory: subcategory))
                            .toList(),
                    ],
                  ),
                  bottomNavigationBar: Obx(() {
                    final cartItemCount = cartController.isLoggedIn()
                        ? int.tryParse(cartController.total_quantity.value) ?? 0
                        : cartController.localCartItemCount;

                    return Visibility(
                      visible: cartItemCount > 0,
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Button(
                          color: AppColors.primary,
                          text: Text("View Cart ($cartItemCount)",
                              style: const TextStyle(color: Colors.white)),
                          ontap: () {
                            bottomNavController.updateIndex(4);
                          },
                        ),
                      ),
                    );
                  })),
            ),
          );
        }
      },
    );
  }
}
