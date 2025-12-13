import 'package:armaan_mini_market/constants/app_colors.dart';
import 'package:armaan_mini_market/widgets/custom_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import '../../../data/apiClient/api.dart';
import '../../Cart/cart_controller.dart';
import '../../home_screen/controller/home_controller.dart';
import '../../products_detail/ProductDetail.dart';
import '../model.dart';

class BrandProductsController extends GetxController {
  final int productId;
  BrandProductsController(this.productId);
  RxList<int> wishlist = <int>[].obs;
  var isLoading = true.obs;
  var brandData = Rxn<BrandProduct>();

  @override
  void onInit() {
    super.onInit();
    fetchBrandProduct();
  }

  void fetchBrandProduct() async {
    try {
      final String? token = GetStorage().read('access_token');
      final response = await http.get(
        Uri.parse("${Api.BaseUrl}/api/brand-products/$productId"),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        print(response.request);
        print(response.body);
        final json = jsonDecode(response.body);
        if (json['success'] == true) {
          brandData.value = BrandProduct.fromJson(json['data']);
          wishlist.value = brandData.value!.items
              .map<int>((item) => item.productId) // item is of type Item
              .toList();
        }
      } else {
        Get.snackbar("Error", "Failed to fetch brand products");
      }
    } catch (e) {
      // Get.snackbar("Error", "Something went wrong");
      print("Error fetching brand products: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> toggleWishlist(int productId, bool isAlreadyWishlisted) async {
    final String type = GetStorage().read('selectedButton') ?? 'grocery';
    final String? selectedShopId = GetStorage().read('selected_shop_id');
    final token = GetStorage().read('access_token');

    final String apiUrl = isAlreadyWishlisted
        ? "${Api.ApiUrl}/wishlists/remove"
        : "${Api.ApiUrl}/wishlists";

    final Map<String, dynamic> body = {
      "type": type,
      "shop_id": selectedShopId,
      "product_id": productId,
    };

    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(body),
      );
      print("Body$body");
      if (response.statusCode == 200) {
        print("BodySuc$body");
        if (isAlreadyWishlisted) {
          wishlist.remove(productId); // Remove from wishlist
        } else {
          wishlist.add(productId); // Add to wishlist
        }
        print('Wishlist updated: ${wishlist.value}');
      } else {
        print('Failed to update wishlist: ${response.statusCode}');
      }
    } catch (e) {
      print('Error: $e');
    }
  }
}

class BrandProductsPage extends StatelessWidget {
  final int productId;

  const BrandProductsPage({Key? key, required this.productId})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(BrandProductsController(productId));
    final CartController cartController = Get.put(CartController());
    final HomeController homeController = Get.find<HomeController>();
    final String? token = GetStorage().read('access_token');
    Map<int, RxInt> quantityMap = {};

    return Scaffold(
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
          'Products',
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.brandData.value == null) {
          return const Center(child: Text("No data found"));
        }

        final items = controller.brandData.value!.items;

        return GridView.builder(
          padding: EdgeInsets.all(8.w),
          itemCount: items.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 10.w,
            mainAxisSpacing: 10.h,
            childAspectRatio: 0.65,
          ),
          itemBuilder: (_, index) {
            final item = items[index];
            final product = item.product;
            final isSelected = RxBool(false);

            // Ensure quantityMap entry exists
            quantityMap.putIfAbsent(product.id, () => RxInt(1));

            return GestureDetector(
              onTap: () {
                isSelected.value = !isSelected.value;
                if (isSelected.value) {
                  String priceToPost = item.product.price.toString();
                  cartController.toggleCart(
                    null,
                    {}.toString(),
                    item.productId,
                    product.name.toString(),
                    priceToPost,
                    product.image.toString(),
                    {},
                  );
                }
              },
              child: Stack(
                children: [
                  Container(
                    margin:
                        EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      boxShadow: [BoxShadow(color: Colors.grey.shade400)],
                      borderRadius: BorderRadius.circular(15.r),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              GestureDetector(
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => ProductDetail(
                                          productId: item.productId),
                                    ),
                                  );
                                },
                                child: Icon(Icons.info_outline,
                                    color: Colors.green.shade800, size: 18.sp),
                              ),
                              if (GetStorage().read('access_token') != null)
                                GestureDetector(
                                  onTap: () {
                                    bool isAlreadyWishlisted = controller
                                        .wishlist
                                        .contains(item.productId);
                                    controller.toggleWishlist(
                                        item.productId, isAlreadyWishlisted);
                                  },
                                  child: Obx(() {
                                    bool isWishlisted = controller.wishlist
                                        .contains(item.productId);
                                    bool hasWishlistItem =
                                        item.product.wishlistItem != null;
                                    return Icon(
                                      isWishlisted || hasWishlistItem
                                          ? Icons.favorite
                                          : Icons.favorite_border,
                                      color: isWishlisted || hasWishlistItem
                                          ? AppColors.primary
                                          : Colors.black,
                                      size: 18.sp,
                                    );
                                  }),
                                ),
                            ],
                          ),
                          SizedBox(height: 6.h),
                          Expanded(
                            child: CustomNetworkImage(
                              imageUrl:
                                  '${Api.ImageUrl}/products/${product.image}',
                              fit: BoxFit.contain,
                              errorWidget:
                                  const Icon(Icons.image_not_supported),
                            ),
                          ),
                          SizedBox(height: 6.h),
                          Text(
                            product.name ?? "No Name",
                            style: TextStyle(
                                fontSize: 9.sp, fontWeight: FontWeight.w700),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 2,
                          ),
                          Text(
                            product.packaging ?? '',
                            style: TextStyle(
                                fontSize: 8.sp,
                                color: Colors.grey.shade600,
                                fontWeight: FontWeight.w600),
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: 4.h),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'AED ${product.price}',
                                style: TextStyle(
                                  fontSize: 8.sp,
                                  fontWeight: FontWeight.w700,
                                  // decoration: TextDecoration.lineThrough,
                                ),
                              ),
                              Obx(() {
                                final isInLocalCart =
                                    cartController.isInCart(product.id);
                                final isInServerCart = cartController
                                    .fetchedcartItems
                                    .any((fetchedItem) =>
                                        fetchedItem['product_id'] ==
                                        product.id);
                                final isInCart =
                                    isInLocalCart || isInServerCart;

                                return GestureDetector(
                                  onTap: isInCart
                                      ? null
                                      : () {
                                          String priceToPost =
                                              product.price.toString();
                                          cartController.toggleCart(
                                            null,
                                            {}.toString(),
                                            product.id,
                                            product.name.toString(),
                                            priceToPost,
                                            product.image.toString(),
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
                        ],
                      ),
                    ),
                  ),

                  // ✅ Wrap only this part with Obx
                  Obx(() {
                    final quantity = quantityMap[product.id]!.value;
                    return isSelected.value
                        ? Positioned.fill(
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.4),
                                borderRadius: BorderRadius.circular(13.r),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: [
                                  Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(14.r),
                                      color: Colors.white,
                                    ),
                                    child: IconButton(
                                      icon: const Icon(Icons.remove),
                                      onPressed: () {
                                        if (quantity > 1) {
                                          cartController.updateQuantity(
                                              product.id, -1);
                                          quantityMap[product.id]!.value =
                                              quantity - 1;
                                        } else {
                                          if (token != null) {
                                            cartController
                                                .removeItemFromCart(product.id);
                                          } else {
                                            cartController.removeFromCart(
                                              product.name.toString(),
                                              (product.price ?? 0).toString(),
                                              product.image.toString(),
                                              product.type.toString(),
                                            );
                                          }
                                          isSelected.value = false;
                                        }
                                      },
                                    ),
                                  ),
                                  Text(
                                    '$quantity',
                                    style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white,
                                        fontSize: 14.sp),
                                  ),
                                  Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(14.r),
                                      color: Colors.white,
                                    ),
                                    child: IconButton(
                                      icon: Icon(Icons.add,
                                          color: Colors.green.shade800),
                                      onPressed: () {
                                        cartController.updateQuantity(
                                            product.id, 1);
                                        quantityMap[product.id]!.value =
                                            quantity + 1;
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : const SizedBox.shrink();
                  }),
                ],
              ),
            );
          },
        );
      }),
    );
  }
}
