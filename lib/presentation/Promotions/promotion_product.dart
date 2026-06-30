import 'package:flutter/material.dart';
import 'package:armaan_mini_market/widgets/custom_network_image.dart';
import 'package:armaan_mini_market/constants/app_colors.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:armaan_mini_market/presentation/Promotions/promotion_product_controller.dart';
import 'package:armaan_mini_market/presentation/Promotions/promotiontimer.dart';
import 'package:intl/intl.dart';
import '../../data/apiClient/api.dart';
import '../Cart/cart_controller.dart';
import '../products_detail/ProductDetail.dart';

class PromoProductsPage extends StatelessWidget {
  final String promotionName;

  const PromoProductsPage({super.key, required this.promotionName});

  @override
  Widget build(BuildContext context) {
    final PromoController promotionController = Get.put(PromoController());
    final CartController cartController = Get.put(CartController());

    final token = GetStorage().read('access_token');
    Map<int, RxInt> quantityMap = {}; // Ensure this is initialized
    // ignore: non_constant_identifier_names
    GetStorage Box = GetStorage();
    final DateFormat dateFormatter = DateFormat('dd/MM/yyyy');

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
            Navigator.of(context).popUntil((route) => route.isFirst);
          },
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        backgroundColor: AppColors.primary,
        title: Text(
          promotionName,
          style: const TextStyle(color: Colors.white),
        ),
      ),
      body: FutureBuilder(
        future: promotionController.fetchPromotion(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: const CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (promotionController.promotionResponse.value == null) {
            return const Center(child: Text('No data available.'));
          } else {
            var data = promotionController.promotionResponse.value!.data;
            final endDate = dateFormatter.parse(data.end);
            return Column(
              children: [
                SizedBox(
                  height: 10.h,
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10.w),
                  child: Container(
                    width: double.infinity,
                    padding:
                        EdgeInsets.symmetric(vertical: 10.h, horizontal: 10.w),
                    decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(10.r)),
                    child: PromotionTimer(endDate: endDate),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: GridView.builder(
                    shrinkWrap: true,
                    physics: const BouncingScrollPhysics(),
                    scrollDirection: Axis.vertical,
                    itemCount: data.items.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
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
                      final item = data.items[index];
                      // Initialize selection and quantity if not already done
                      RxBool isSelected = false.obs;
                      quantityMap.putIfAbsent(
                          item.product.id, () => 1.obs); // Change to RxInt

                      return GestureDetector(
                          onTap: () {
                            isSelected.value = !isSelected.value;
                            if (isSelected.value) {
                              double priceToPost = item.product.price;
                              if (item.promotionPrice != null) {
                                priceToPost = item.promotionPrice!;
                              }
                              cartController.toggleCart(
                                item.id,
                                {}.toString(),
                                item.product.id,
                                item.product.name,
                                priceToPost.toString(),
                                item.product.image,
                                {},
                              );
                            }
                          },
                          child: IntrinsicHeight(
                            child: Container(
                              margin: EdgeInsets.symmetric(horizontal: 8.w),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                boxShadow: [
                                  BoxShadow(color: Colors.grey.shade400)
                                ],
                                borderRadius: BorderRadius.circular(15.r),
                                border: Border.all(color: Colors.grey.shade100),
                              ),
                              child: Stack(
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Column(
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            // Icon(Icons.favorite_border),
                                            GestureDetector(
                                              onTap: () {
                                                // Pass the dynamic productId when navigating to the ProductPage
                                                Navigator.of(context).push(
                                                    MaterialPageRoute(
                                                        builder: (_) =>
                                                            ProductDetail(
                                                                productId: item
                                                                    .product
                                                                    .id)));
                                              },
                                              child: Icon(
                                                Icons.info_outline,
                                                color: Colors.green.shade800,
                                                size: 20.sp,
                                              ),
                                            ),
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
                                                  '${Api.ImageUrl}/products/${item.product.image}',
                                            ),
                                          ),
                                        ),
                                        Padding(
                                          padding: EdgeInsets.symmetric(
                                              horizontal: 6.w),
                                          child: Center(
                                            child: Text(
                                              item.product.name,
                                              style: TextStyle(
                                                fontSize: 12.sp,
                                                fontWeight: FontWeight.w700,
                                              ),
                                              textAlign: TextAlign.start,
                                              // overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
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
                                                  '\AED ${item.product.price}',
                                                  style: TextStyle(
                                                    fontSize: 10.sp,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                )
                                              else
                                                Row(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      '\AED ${item.product.price}',
                                                      style: TextStyle(
                                                        fontSize: 10.sp,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        decoration:
                                                            TextDecoration
                                                                .lineThrough,
                                                      ),
                                                    ),
                                                    Text(
                                                      '\AED ${item.promotionPrice}',
                                                      style: TextStyle(
                                                        fontSize: 10.sp,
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

                                                final isInCart =
                                                    isInLocalCart ||
                                                        isInServerCart;
                                                double priceToPost =
                                                    item.product.price;
                                                if (item.promotionPrice !=
                                                    null) {
                                                  priceToPost =
                                                      item.promotionPrice!;
                                                }
                                                return GestureDetector(
                                                  onTap: isInCart
                                                      ? null
                                                      : () {
                                                          cartController
                                                              .toggleCart(
                                                            item.id,
                                                            {}.toString(),
                                                            item.product.id,
                                                            item.product.name,
                                                            priceToPost
                                                                .toString(),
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
                                    final quantity =
                                        quantityMap[item.product.id]!
                                            .value; // Use .value for RxInt
                                    return isSelected.value
                                        ? Positioned.fill(
                                            child: Container(
                                              decoration: BoxDecoration(
                                                color: Colors.black
                                                    .withOpacity(0.4),
                                                borderRadius:
                                                    BorderRadius.circular(15.r),
                                              ),
                                              child: Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceEvenly,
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
                                                            ? Colors
                                                                .red.shade600
                                                            : Colors.grey,
                                                      ),
                                                      onPressed: () {
                                                        if (quantity > 1) {
                                                          // Reduce the quantity by 1
                                                          cartController
                                                              .updateQuantity(
                                                                  item.product
                                                                      .id,
                                                                  -1);
                                                          quantityMap[item.product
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
                                                              item.product
                                                                  .image,
                                                              item.product.id
                                                                  .toString(),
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
                                                      fontWeight:
                                                          FontWeight.w600,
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
                                                        color: Colors
                                                            .green.shade800,
                                                      ),
                                                      onPressed: () {
                                                        cartController
                                                            .updateQuantity(
                                                                item.product.id,
                                                                1);
                                                        quantityMap[
                                                                    item.product
                                                                        .id]!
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
                                        : const SizedBox.shrink();
                                  }),
                                ],
                              ),
                            ),
                          ));
                    },
                  ),
                ),
              ],
            );
          }
        },
      ),
    );
  }
}
