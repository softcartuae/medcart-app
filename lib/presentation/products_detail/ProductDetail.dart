import 'dart:convert';
import 'package:armaan_mini_market/helper/helper_class.dart';
import 'package:flutter/material.dart';
import 'package:armaan_mini_market/constants/app_colors.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_storage/get_storage.dart';
import 'package:armaan_mini_market/presentation/Cart/cart_page.dart';
import 'package:armaan_mini_market/presentation/bottomnav/page/bottom_nav.dart';
import 'package:http/http.dart' as http;
import 'package:get/get.dart';

import '../../data/apiClient/api.dart';
import '../../data/models/ProductDetail_model.dart';
import '../../widgets/button/button.dart';
import '../Cart/cart_controller.dart';
import 'ProductDetail_controller.dart'; // Make sure to include GetX for navigation

class ProductDetail extends StatelessWidget {
  final int productId;

  ProductDetail({
    super.key,
    required this.productId, // Accept dynamic productId
  });

  final List<Map<String, dynamic>> colors = [
    {'name': 'White', 'hex': 0xFFFFFFFF, 'hasBorder': true},
    {'name': 'Cream', 'hex': 0xFFF5F5DC, 'hasBorder': false},
    {'name': 'Light Blue', 'hex': 0xFFADD8E6, 'hasBorder': false},
  ];

  final List<String> sizes = ['10g', '20g', '30g', '50g'];

  final ValueNotifier<String> selectedColorNotifire = ValueNotifier("White");
  final ValueNotifier<String> selectSizeNotifire = ValueNotifier("20g");
  final ValueNotifier selectedVarient = ValueNotifier(null);


  @override
  Widget build(BuildContext context) {
    final ProductController controller = Get.put(ProductController());
    final CartController cartController = Get.put(CartController());
    final token = GetStorage().read('access_token');
    Map<int, RxInt> quantityMap = {};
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
              Navigator.pop(context);
            },
          ),
          iconTheme: const IconThemeData(color: Colors.white),
          backgroundColor: AppColors.primary,
          title: const Text(
            'Product',
            style: TextStyle(color: Colors.white),
          ),
        ),
        body: FutureBuilder<ProductResponse>(
          future: controller.fetchProductData(
              productId), // Pass dynamic productId to the API call
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            } else if (snapshot.hasError) {
              // Display the error message from the controller
              return Center(child: Text(controller.errorMessage.value));
            } else if (snapshot.hasData) {
              final productData =
                  snapshot.data!.data; // Access ProductData object here

              // Check if the product data is null or empty
              if (productData == null || productData.product == null) {
                return const Center(child: Text("No data found"));
              }

              final product =
                  productData.product; // Now you can access the product object
              quantityMap.putIfAbsent(product.id, () => 0.obs);

              final colorList = HelperClass.getColorsORSizeList(product, "color");
              final sizeList = HelperClass.getColorsORSizeList(product, "size");


              return SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: GestureDetector(
                          onTap: () {
                            showDialog(
                              context: context,
                              builder: (context) => Dialog(
                                child: InteractiveViewer(
                                  panEnabled: true, // Allow panning
                                  minScale: 0.5, // Minimum zoom scale
                                  maxScale: 4, // Maximum zoom scale
                                  child: Image.network(
                                    '${Api.ImageUrl}/products/${product.image}',
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ),
                            );
                          },
                          child: Image.network(
                            '${Api.ImageUrl}/products/${product.image}',
                            width: 180.w,
                            height: 180.h,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) => Icon(
                              Icons.hide_image_outlined,
                              size: 180.sp,
                              color: Colors.grey,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 16.h),
                      Text(
                        product.name,
                        style: TextStyle(
                          fontSize: 20.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(
                        height: 10.h,
                      ),
                      Text(
                        product.packaging,
                        style: TextStyle(
                          fontSize: 14.sp,
                        ),
                      ),

                      SizedBox(height: 8.h),
                      Text(
                        'Colors',
                        style: TextStyle(
                            fontSize: 14.sp, fontWeight: FontWeight.w700),
                      ),

                      SizedBox(height: 8.h),
                      ValueListenableBuilder<String>(
                        valueListenable: selectedColorNotifire,
                        builder: (context, value, child) {
                          return Row(
                            children: colors.map((color) {
                              final isSelected = value == color['name'];
                              return GestureDetector(
                                onTap: () {
                                  selectedColorNotifire.value = color['name'];
                                },
                                child: Container(
                                  margin: const EdgeInsets.only(right: 12),
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: Color(color['hex']),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: isSelected
                                          ? const Color(0xFF10B981)
                                          : (color['hasBorder']
                                              ? const Color(0xFFE5E7EB)
                                              : Colors.transparent),
                                      width: isSelected ? 2 : 1,
                                    ),
                                    boxShadow: isSelected
                                        ? [
                                            BoxShadow(
                                              color: const Color(0xFF10B981)
                                                  .withOpacity(0.3),
                                              blurRadius: 8,
                                              offset: const Offset(0, 2),
                                            ),
                                          ]
                                        : null,
                                  ),
                                  child: isSelected
                                      ? const Icon(
                                          Icons.check,
                                          color: Color(0xFF10B981),
                                          size: 24,
                                        )
                                      : null,
                                ),
                              );
                            }).toList(),
                          );
                        },
                      ),
                      SizedBox(height: 8.h),
                      Text(
                        'Size',
                        style: TextStyle(
                            fontSize: 14.sp, fontWeight: FontWeight.w700),
                      ),
                      SizedBox(height: 8.h),
                      ValueListenableBuilder(
                        valueListenable: selectSizeNotifire,
                        builder: (context, value, child) {
                          return Row(
                            children: sizes.map((size) {
                              final isSelected = value == size;
                              return Expanded(
                                child: GestureDetector(
                                  onTap: () {
                                    selectSizeNotifire.value = size;
                                  },
                                  child: Container(
                                    margin: const EdgeInsets.only(right: 8),
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 12),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? const Color(0xFF10B981)
                                          : Colors.white,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: isSelected
                                            ? const Color(0xFF10B981)
                                            : const Color(0xFFE5E7EB),
                                        width: 1,
                                      ),
                                    ),
                                    child: Center(
                                      child: Text(
                                        size,
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: isSelected
                                              ? Colors.white
                                              : const Color(0xFF374151),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          );
                        },
                      ),
                      SizedBox(height: 8.h),
                      SizedBox(height: 8.h),
                      Text(
                        'Price',
                        style: TextStyle(
                            fontSize: 14.sp, fontWeight: FontWeight.w700),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          if (productData.promotionPrice == null)
                            Text(
                              '${product.price} AED ',
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w700,
                              ),
                            )
                          else
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${product.price} \AED',
                                  style: TextStyle(
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.w700,
                                    decoration: TextDecoration.lineThrough,
                                  ),
                                ),
                                Text(
                                  '${productData.promotionPrice} AED',
                                  style: TextStyle(
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          Obx(() {
                            final quantity = quantityMap[product.id]!
                                .value; // Use .value for RxInt
                            final isInLocalCart =
                                cartController.isInCart(productId);
                            final isInServerCart = cartController
                                .fetchedcartItems
                                .any((fetchedItem) =>
                                    fetchedItem['product_id'] == productId);

                            final isInCart = isInLocalCart || isInServerCart;

                            return Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                IconButton(
                                  icon: Container(
                                    height: 30.h,
                                    width: 38.w,
                                    decoration: BoxDecoration(
                                      color: Colors.grey.shade100,
                                      borderRadius: BorderRadius.circular(10.r),
                                    ),
                                    child: Icon(
                                      Icons.remove,
                                      color: (quantity > 0)
                                          ? AppColors.primary
                                          : Colors.grey,
                                    ),
                                  ),
                                  onPressed: () {
                                    if (quantity > 1) {
                                      // Decrease quantity if it's greater than 1
                                      cartController.updateQuantity(
                                          product.id, -1);
                                      quantityMap[product.id]!.value =
                                          quantity - 1;
                                    } else {
                                      // If quantity is 1, remove the item from the cart
                                      final productId = product.id;
                                      if (isInCart) {
                                        if (token != null) {
                                          // For authenticated users, remove from the server cart
                                          cartController
                                              .removeItemFromCart(productId);
                                        } else {
                                          // For local cart, remove locally
                                          cartController.removeFromCart(
                                            product.name,
                                            (product.price ?? 0).toString(),
                                            product.image,
                                            product.type,
                                          );
                                        }
                                        quantityMap[product.id]!.value = 0;
                                      } else {
                                        Get.snackbar(
                                          'Not in Cart',
                                          'This item is not in the cart.',
                                          snackPosition: SnackPosition.BOTTOM,
                                          //backgroundColor: AppColors.primary.shade100,
                                          colorText: Colors.black,
                                        );
                                      }
                                    }
                                  },
                                ),
                                Text(
                                  '$quantity',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: Colors.black,
                                    fontSize: 14.sp,
                                  ),
                                ),
                                IconButton(
                                  icon: Container(
                                    height: 30.h,
                                    width: 38.w,
                                    decoration: BoxDecoration(
                                      color: Colors.grey.shade100,
                                      borderRadius: BorderRadius.circular(10.r),
                                    ),
                                    child: Icon(
                                      Icons.add,
                                      color: Colors.green.shade800,
                                    ),
                                  ),
                                  onPressed: () {
                                    final quantity =
                                        quantityMap[product.id]!.value;
                                    final isInLocalCart =
                                        cartController.isInCart(productId);
                                    final isInServerCart = cartController
                                        .fetchedcartItems
                                        .any((fetchedItem) =>
                                            fetchedItem['product_id'] ==
                                            productId);

                                    final isInCart =
                                        isInLocalCart || isInServerCart;
                                    String priceToPost =
                                        product.price.toString();
                                    if (productData.promotionPrice != null) {
                                      priceToPost = productData.promotionPrice
                                          .toString(); // Use promotionPrice if it's not null
                                    }
                                    if (isInCart) {
                                      // If the item is already in the cart, increase the quantity
                                      cartController.updateQuantity(
                                          product.id, 1);
                                      quantityMap[product.id]!.value =
                                          quantity + 1;
                                    } else {
                                      // If the item is not in the cart, add it
                                      cartController.toggleCart(
                                        null,
                                        {}.toString(),
                                        product.id,
                                        product.name,
                                        priceToPost,
                                        product.image,
                                        {},
                                      );
                                      quantityMap[product.id]!.value = 1;
                                    }
                                  },
                                ),
                              ],
                            );
                          }),
                        ],
                      ),
                      SizedBox(height: 8.h),
                      Obx(() {
                        // Add an observable to toggle expanded state in the controller
                        final isExpanded =
                            controller.isDescriptionExpanded.value;

                        return Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(10.r),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ListTile(
                                title: Text(
                                  "Description",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16.sp,
                                  ),
                                ),
                                trailing: Icon(
                                  isExpanded
                                      ? Icons.keyboard_arrow_up
                                      : Icons.keyboard_arrow_down,
                                  color: Colors.grey,
                                ),
                                onTap: () {
                                  controller.toggleDescriptionExpansion();
                                },
                              ),
                              if (isExpanded)
                                Padding(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 16.w, vertical: 10.h),
                                  child: Text(
                                    (product.description ??
                                            "No description available")
                                        .toString(),
                                    style: TextStyle(
                                        fontSize: 14.sp, color: Colors.black54),
                                  ),
                                ),
                            ],
                          ),
                        );
                      }),

                      SizedBox(height: 14.h),
                      Center(
                        child: Button(
                          size: Size(340.w, 40.h),
                          color:
                              AppColors.primary, // Disable color when in cart
                          ontap: () {
                            cartController.toggleCart(
                                null,
                                product.type,
                                productData.productId,
                                product.name,
                                product.price,
                                product.image,
                                null);
                            GetStorage().write('status', '0');
                            Get.offAll(CustomBottomNavBar());
                          },
                          text: Text(
                            'Add to Cart',
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      // Obx(() {
                      //   final isInLocalCart = cartController.isInCart(productId);
                      //   final isInServerCart = cartController.fetchedcartItems
                      //       .any((fetchedItem) => fetchedItem['product_id'] == productId);
                      //
                      //   final isInCart = isInLocalCart || isInServerCart;
                      //   String priceToPost = product.price.toString();
                      //
                      //   // Access promotionPrice from productData here
                      //   if (productData.promotionPrice != null) {
                      //     priceToPost = productData.promotionPrice.toString();  // Use promotionPrice from ProductData
                      //   }
                      //
                      //   return Center(
                      //     child: Button(
                      //       size: Size(340.w, 40.h),
                      //       color: isInCart ? Colors.grey : AppColors.primary, // Disable color when in cart
                      //       ontap: isInCart
                      //           ? null // Disable button if already in cart
                      //           : () {
                      //         cartController.toggleCart(
                      //           null,
                      //           {}.toString(),
                      //           productId,
                      //           product.name,
                      //           priceToPost,
                      //           product.image,
                      //           {},
                      //         );
                      //         GetStorage().write('status', '0');
                      //         cartController.fetchCartItems();
                      //       },
                      //       text: Text(
                      //         'Add to Cart',
                      //         style: TextStyle(
                      //           fontSize: 16.sp,
                      //           fontWeight: FontWeight.bold,
                      //           color: Colors.white,
                      //         ),
                      //       ),
                      //     ),
                      //   );
                      // }),
                    ],
                  ),
                ),
              );
            }
            return const Center(child: Text("No data available"));
          },
        ),
      ),
    );
  }
}
