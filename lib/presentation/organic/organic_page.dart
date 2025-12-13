import 'dart:convert';
import 'package:armaan_mini_market/widgets/custom_network_image.dart';
import 'package:armaan_mini_market/constants/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import '../../data/apiClient/api.dart';
import '../../data/models/models.dart';
import '../Cart/cart_controller.dart';
import '../Products/products_controller.dart';
import '../products_detail/ProductDetail.dart';
import 'all_organic_food.dart';

class SubcategoryPage extends StatelessWidget {
  final SubcategoryModel subcategory;

  SubcategoryPage({required this.subcategory});
  final ProductsController productsController = Get.put(ProductsController());
  final CartController cartController = Get.put(CartController());
  final token = GetStorage().read('access_token');
  Map<int, RxInt> quantityMap = {}; // Ensure this is initialized
  GetStorage Box = GetStorage();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Models>>(
      future: productsController.fetchSubCategoryProducts(subcategory.id),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return Center(
              child: Text('No products available for ${subcategory.name}'));
        } else {
          final products = snapshot.data!;
          return GridView.builder(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing:
                    GetStorage().read('selectedButton') == 'laundry' ? 18 : 18,
                mainAxisSpacing:
                    GetStorage().read('selectedButton') == 'laundry' ? 20 : 20,
                mainAxisExtent: ScreenUtil().screenHeight < 1024
                    ? GetStorage().read('selectedButton') == 'laundry'
                        ? 300
                        : 254
                    : GetStorage().read('selectedButton') == 'grocery'
                        ? ScreenUtil().screenWidth > 1024
                            ? 266
                            : 500
                        : ScreenUtil().screenWidth > 1024
                            ? 300
                            : 600),
            itemCount: products.length,
            itemBuilder: (context, index) {
              final product = products[index];
              RxBool isSelected = false.obs;

              // Initialize quantityMap for the product if not already done
              quantityMap.putIfAbsent(product.product.id, () => 1.obs);
              return GestureDetector(
                onTap: () {
                  Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => ProductDetail(productId: product.id)));
                  return;
                },
                child: IntrinsicHeight(
                  child: Container(
                    width: 160.w,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15.r),
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 4,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Stack(children: [
                      Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                GestureDetector(
                                  onTap: () {},
                                  child: const Icon(
                                    Icons.favorite_border,
                                    color: Colors.grey,
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () {
                                    // Pass the dynamic productId when navigating to the ProductPage
                                    Navigator.of(context).push(
                                        MaterialPageRoute(
                                            builder: (_) => ProductDetail(
                                                productId: product.id)));
                                  },
                                  child: Icon(
                                    Icons.info_outline,
                                    color: Colors.green.shade800,
                                    size: 20.sp,
                                  ),
                                )
                              ],
                            ),
                          ),
                          Expanded(
                            child: Center(
                              child: product.product.image.isNotEmpty
                                  ? CustomNetworkImage(
                                      imageUrl:
                                          '${Api.BaseUrl}/storage/images/products/${product.product.image}',
                                      fit: BoxFit.cover,
                                      height: 80.h,
                                      width: 80.w,
                                    )
                                  : Icon(
                                      Icons.image,
                                      size: 80.sp,
                                      color: Colors.grey,
                                    ),
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 6.w),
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
                            padding: EdgeInsets.symmetric(horizontal: 6.w),
                            child: Text(
                              product.product.packaging,
                              style: TextStyle(
                                fontSize: 8.sp,
                                color: Colors.grey.shade600,
                                fontWeight: FontWeight.w700,
                              ),
                              maxLines: 4,
                              textAlign: TextAlign.start,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                if (product.promotionPrice == null)
                                  Text(
                                    'AED${product.price}',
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
                                        'AED${product.price}',
                                        style: TextStyle(
                                          fontSize: 8.sp,
                                          fontWeight: FontWeight.w700,
                                          decoration:
                                              TextDecoration.lineThrough,
                                        ),
                                      ),
                                      Text(
                                        'AED${product.promotionPrice}',
                                        style: TextStyle(
                                          fontSize: 8.sp,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                Obx(() {
                                  final isInLocalCart = cartController
                                      .isInCart(product.product.id);
                                  final isInServerCart = cartController
                                      .fetchedcartItems
                                      .any((fetchedItem) =>
                                          fetchedItem['product_id'] ==
                                          product.product.id);

                                  final isInCart =
                                      isInLocalCart || isInServerCart;
                                  String priceToPost = product.price.toString();
                                  if (product.promotionPrice != null) {
                                    priceToPost = product.promotionPrice
                                        .toString(); // Use promotionPrice if it's not null
                                  }
                                  return GestureDetector(
                                    onTap: isInCart
                                        ? null
                                        : () {
                                            isSelected.value =
                                                !isSelected.value;
                                            if (isSelected.value) {
                                              String priceToPost =
                                                  product.price.toString();
                                              if (product.promotionPrice !=
                                                  null) {
                                                priceToPost = product
                                                    .promotionPrice
                                                    .toString(); // Use promotionPrice if it's not null
                                              }
                                              cartController.toggleCart(
                                                null,
                                                {}.toString(),
                                                product.product.id,
                                                product.product.name,
                                                priceToPost,
                                                product.product.image,
                                                {},
                                              );
                                            } // Toggle the selected state

                                            return;

                                            cartController.toggleCart(
                                              null,
                                              {}.toString(),
                                              product.product.id,
                                              product.product.name,
                                              priceToPost,
                                              product.product.image,
                                              {},
                                            );
                                          },
                                    child: Icon(
                                      isInCart
                                          ? Icons.shopping_cart
                                          : Icons.shopping_cart_outlined,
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
                      Obx(() {
                        final quantity = quantityMap[product.product.id]!
                            .value; // Use .value for RxInt
                        return isSelected.value
                            ? Positioned.fill(
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.black.withOpacity(0.4),
                                    borderRadius: BorderRadius.circular(15.r),
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceEvenly,
                                    children: [
                                      Container(
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(14.r),
                                          color: Colors.white,
                                        ),
                                        child: IconButton(
                                          icon: Icon(
                                            Icons.remove,
                                            color: (quantity) > 1
                                                ? AppColors.primary
                                                : Colors.grey,
                                          ),
                                          onPressed: () {
                                            if (quantity > 1) {
                                              // Reduce the quantity by 1
                                              cartController.updateQuantity(
                                                  product.product.id, -1);
                                              quantityMap[product.product.id]!
                                                      .value =
                                                  quantity -
                                                      1; // Update using .value
                                            } else {
                                              // If quantity is 1, remove the item from the cart
                                              final productId =
                                                  product.product.id;
                                              if (token != null) {
                                                cartController
                                                    .removeItemFromCart(
                                                        productId);
                                                isSelected.value = false;
                                              } else {
                                                cartController.removeFromCart(
                                                  product.product.name,
                                                  (product.product.price ?? 0)
                                                      .toString(),
                                                  product.product.image,
                                                  product.product.type,
                                                );
                                                isSelected.value = false;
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
                                              BorderRadius.circular(14.r),
                                          color: Colors.white,
                                        ),
                                        child: IconButton(
                                          icon: Icon(
                                            Icons.add,
                                            color: Colors.green.shade800,
                                          ),
                                          onPressed: () {
                                            cartController.updateQuantity(
                                                product.product.id, 1);
                                            quantityMap[product.product.id]!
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
                    ]),
                  ),
                ),
              );
            },
          );
        }
      },
    );
  }
}
