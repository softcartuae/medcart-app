import 'package:flutter/material.dart';
import 'package:armaan_mini_market/constants/app_colors.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:armaan_mini_market/data/apiClient/api.dart';
import 'package:armaan_mini_market/presentation/sign_in_screen/page/login_page.dart';

import '../products_detail/ProductDetail.dart';
import 'WishList_Controller.dart';

class WishlistPage extends StatelessWidget {
  final WishlistController controller = Get.find<WishlistController>();
  final String? token = GetStorage().read('access_token');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: AppColors.primary,
          title: const Text(
            'WishLists',
            style: TextStyle(color: Colors.white),
          ),
          // actions: [
          //   IconButton(
          //     icon: Icon(Icons.refresh),
          //     onPressed: () => controller.fetchWishlist(),
          //   ),
          // ],
        ),
        body: token != null
            ? Obx(() {
                if (controller.isLoading.value) {
                  return Center(child: CircularProgressIndicator());
                }

                if (controller.wishlist.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.favorite_border,
                            size: 60, color: Colors.grey),
                        SizedBox(height: 20),
                        Text(
                          'Your wishlist is empty',
                          style: TextStyle(fontSize: 18),
                        ),
                        SizedBox(height: 10),
                        Text('Add products to see them here'),
                      ],
                    ),
                  );
                }

                return GridView.builder(
                  padding: EdgeInsets.all(10),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 0.7,
                  ),
                  itemCount: controller.wishlist.length,
                  itemBuilder: (context, index) {
                    final item = controller.wishlist[index];
                    return GestureDetector(
                      onTap: () {
                        Get.to(ProductDetail(productId: item.productId));
                      },
                      child: Card(
                        color: Colors.white,
                        elevation: 3,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.vertical(
                                    top: Radius.circular(10)),
                                child: Image.network(
                                  "${Api.ImageUrl}/products/${item.product.image}",
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                  loadingBuilder:
                                      (context, child, loadingProgress) {
                                    if (loadingProgress == null) return child;
                                    return Center(
                                      child: CircularProgressIndicator(
                                        value: loadingProgress
                                                    .expectedTotalBytes !=
                                                null
                                            ? loadingProgress
                                                    .cumulativeBytesLoaded /
                                                loadingProgress
                                                    .expectedTotalBytes!
                                            : null,
                                      ),
                                    );
                                  },
                                  errorBuilder: (context, error, stackTrace) =>
                                      Center(
                                          child: Icon(Icons.broken_image,
                                              size: 50, color: Colors.grey)),
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.product.name,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    "AED ${item.product.price}",
                                    style: TextStyle(
                                        color: Colors.green, fontSize: 14),
                                  ),
                                ],
                              ),
                            ),
                            Align(
                              alignment: Alignment.bottomRight,
                              child: IconButton(
                                icon: Icon(Icons.favorite,
                                    color: AppColors.primary),
                                onPressed: () =>
                                    controller.removeWishlist(item.productId),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              })
            : LoginPage());
  }
  //
  // Widget _buildBody() {
  //   if (token == null) {
  //     LoginPage();
  //   }
  //
  //
  // }
}
