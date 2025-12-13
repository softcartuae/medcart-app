import 'package:flutter/material.dart';
import 'package:armaan_mini_market/widgets/custom_network_image.dart';
import 'package:armaan_mini_market/constants/app_colors.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:armaan_mini_market/presentation/products_detail/ProductDetail.dart';
import '../data/apiClient/api.dart';
import 'Cart/cart_controller.dart';
import 'deals_controller.dart';

class DealsPage extends StatelessWidget {
  final DealController dealController = Get.put(DealController());

  @override
  Widget build(BuildContext context) {
    final CartController cartController = Get.put(CartController());
    final token = GetStorage().read('access_token');
    Map<int, RxInt> quantityMap = {};
    GetStorage Box = GetStorage();
    return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: AppColors.primary,
          title: const Text(
            'Deals',
            style: TextStyle(color: Colors.white),
          ),
        ),
        body: Obx(() {
          if (dealController.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }

          if (dealController.deals.isEmpty) {
            return const Center(child: Text('Deals Not Available For Now'));
          }

          return Padding(
            padding: const EdgeInsets.all(8.0),
            child: GridView.builder(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
              itemCount: dealController.deals.length,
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
                  //crossAxisSpacing: 10.w,
                  mainAxisExtent: ScreenUtil().screenHeight < 1024
                      ? Box.read('selectedButton') == 'laundry'
                          ? 290
                          : 254
                      : Box.read('selectedButton') == 'grocery'
                          ? ScreenUtil().screenWidth > 1024
                              ? 266
                              : 500
                          : ScreenUtil().screenWidth > 1024
                              ? 300
                              : 600),
              itemBuilder: (context, index) {
                final deal = dealController.deals[index];
                quantityMap.putIfAbsent(deal.product!.id, () => 1.obs);
                RxBool isSelected = false.obs;
                return GestureDetector(
                  onTap: () {
                    // isSelected.value = !isSelected.value;
                    Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) =>
                            ProductDetail(productId: deal.product!.id)));
                    // if (isSelected.value) {
                    //   String priceToPost = deal.price.toString();
                    //   if (deal.promotionPrice != null) {
                    //     priceToPost = deal.promotionPrice
                    //         .toString(); // Use promotionPrice if it's not null
                    //   }
                    //   cartController.toggleCart(
                    //     null,
                    //     {}.toString(),
                    //     deal.product!.id,
                    //     deal.product!.name,
                    //     priceToPost,
                    //     deal.product!.image,
                    //     {},
                    //   );
                    // } // Toggle the selected state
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
                                              builder: (_) => ProductDetail(
                                                  productId:
                                                      deal.product!.id)));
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
                                    imageUrl:
                                        '${Api.ImageUrl}/products/${deal.product?.image}',
                                    fit: BoxFit.contain,
                                    height: 100.h,
                                    width: 100.w,
                                  ),
                                ),
                              ),
                              // SizedBox(height: 6.h,),
                              Text(
                                deal.product!.name,
                                style: TextStyle(
                                  fontSize: 8.sp,
                                  fontWeight: FontWeight.w700,
                                ),
                                textAlign: TextAlign.start,
                                // overflow: TextOverflow.ellipsis,
                                // maxLines: 4,
                              ),
                              Text(
                                deal.product!.packaging,
                                style: TextStyle(
                                    fontSize: 8.sp,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.grey.shade600),
                                textAlign: TextAlign.start,
                                overflow: TextOverflow.ellipsis,
                                maxLines: 4,
                              ),
                              // Spacer(),
                              Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 6.w,
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    (deal.promotionPrice == null
                                        // Display the regular price if no promotion price
                                        ? Text(
                                            '\AED ${deal.price}',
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
                                                '\AED ${deal.price}',
                                                style: TextStyle(
                                                  fontSize: 8.sp,
                                                  fontWeight: FontWeight.w700,
                                                  decoration: TextDecoration
                                                      .lineThrough,
                                                ),
                                              ),
                                              Text(
                                                '\AED ${deal.promotionPrice}',
                                                style: TextStyle(
                                                  fontSize: 8.sp,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                            ],
                                          )),
                                    Obx(() {
                                      final isInLocalCart = cartController
                                          .isInCart(deal.product!.id);
                                      final isInServerCart = cartController
                                          .fetchedcartItems
                                          .any((fetchedItem) =>
                                              fetchedItem['product_id'] ==
                                              deal.product!.id);

                                      final isInCart =
                                          isInLocalCart || isInServerCart;
                                      String priceToPost =
                                          deal.price.toString();
                                      if (deal.promotionPrice != null) {
                                        priceToPost = deal.promotionPrice
                                            .toString(); // Use promotionPrice if it's not null
                                      }
                                      return GestureDetector(
                                        onTap: isInCart
                                            ? null
                                            : () {
                                                cartController.toggleCart(
                                                  null,
                                                  {}.toString(),
                                                  deal.product!.id,
                                                  deal.product!.name,
                                                  priceToPost,
                                                  deal.product!.image,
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
                        ),
                        Obx(() {
                          final quantity = quantityMap[deal.product!.id]!
                              .value; // Use .value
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
                                                    deal.product!.id, -1);
                                                quantityMap[deal.product!.id]!
                                                        .value =
                                                    quantity -
                                                        1; // Update using .value
                                              } else {
                                                // If quantity is 1, remove the item from the cart
                                                final productId =
                                                    deal.product!.id;
                                                if (token != null) {
                                                  cartController
                                                      .removeItemFromCart(
                                                          productId);
                                                  isSelected.value = false;
                                                } else {
                                                  cartController.removeFromCart(
                                                    deal.product!.name,
                                                    (deal.product!.price ?? 0)
                                                        .toString(),
                                                    deal.product!.image,
                                                    deal.product!.id.toString(),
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
                                                  deal.product!.id, 1);
                                              quantityMap[deal.product!.id]!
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
                      ]),
                    ),
                  ),
                );
              },
            ),
          );
        }));
  }
}
