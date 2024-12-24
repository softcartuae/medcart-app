import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../core/constants/Rest.dart';
import '../../data/models/popular_models.dart';
import '../../widgets/Drawer.dart';
import '../../widgets/app_bar/Appbar.dart';
import '../Cart/Cart.dart';
import '../Cart/CartController.dart';

class Productview extends StatelessWidget {
  final String name;
  final String image;
  final String price;
  final String description;
  final String? slide_images;

   Productview({
    Key? key,
    required this.name,
    required this.image,
    required this.price,
    required this.description,
    this.slide_images,
  }) : super(key: key);

  final List<String> attributes = [
    "FXS50ULC2",
    "FXS56ULC2",
    "FXS60MC2",
    "FXS66MHC2",
    "FXS80MHC2",
    "FXS90MHC2",
  ];
  final RxString selectedAttribute = "".obs;
  @override
  Widget build(BuildContext context) {
    final CartController cartController = Get.put(CartController());
    final PopularModel popularModel = PopularModel();
    final RxInt quantity = 1.obs;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CustomAppBar(
        title: 'Product',
      ),
      drawer: CustomDrawer(),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 14.h),
            Center(
              child: SizedBox(
                height: 200.h,
                width: 200.w,
                child: PageView.builder(
                  itemCount: image.length + 2,
                  itemBuilder: (context, index) {
                    return Image.network(
                      "${RestApi.Image_Url}/product/thumb_images/${image}",
                      height: 200.h,
                      width: 200.w,
                      fit: BoxFit.contain,
                    );
                  },
                ),
              ),
            ),
            SizedBox(height: 18),
            Column(
              children: [
                Padding(
                  padding:
                      EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: TextStyle(
                            fontSize: 24, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        'Select Attribute',
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w400,
                          decoration: TextDecoration.underline
                        ),
                      ),
                      SizedBox(height: 8.h),
                      Obx(() {
                        return Wrap(
                          spacing: 10.w,
                          runSpacing: 10.h,
                          children: attributes.map((attribute) {
                            final isSelected = selectedAttribute.value == attribute;
                            return GestureDetector(
                              onTap: () {
                                selectedAttribute.value = attribute;
                                print(attribute);
                              },
                              child: Container(
                                height: 30.h,
                                width: 94.w,
                                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                                decoration: BoxDecoration(
                                  color: isSelected ? Colors.black : Colors.white,
                                  border: Border.all(color: Colors.black),
                                  borderRadius: BorderRadius.circular(20.r),
                                ),
                                child: Center(
                                  child: Text(
                                    attribute,
                                    style: TextStyle(
                                      color: isSelected ? Colors.white : Colors.black,
                                      fontSize: 10.sp,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        );
                      }),
                      SizedBox(height: 14.h),
                      Text(
                        'Quantity',
                        style: TextStyle(
                          decoration: TextDecoration.underline,
                            fontSize: 16.sp),
                      ),
                      SizedBox(height: 8.w),
                      Obx(() {
                        return Container(
                          height: 32.h,
                          width: 100.w,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12.r),
                              border: Border.all(color: Colors.black)),
                          child: Row(
                            children: [
                              IconButton(
                                onPressed: () {
                                  if (quantity.value > 1) {
                                    quantity.value--;
                                  }
                                },
                                icon: Icon(Icons.remove),
                              ),
                              Text(
                                quantity.value.toString(),
                                style: TextStyle(fontSize: 18),
                              ),
                              IconButton(
                                onPressed: () {
                                  quantity.value++;
                                },
                                icon: Icon(Icons.add),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),

                SizedBox(height: 14.h),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Text(
                        '\₹$price',
                        style: TextStyle(
                            fontSize: 22.sp, fontWeight: FontWeight.w700),
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        cartController.addToCart(
                            name, image, price, quantity.value);
                        // Get.snackbar('Success', 'Item added to cart',
                        //     snackPosition: SnackPosition.BOTTOM,
                        //     backgroundColor: Colors.green,
                        //     colorText: Colors.white);
                        print(name);
                        Get.to(Cart());
                      },
                      child: Container(
                        height: 46.h,
                        width: 180.w,
                        decoration: BoxDecoration(
                          color: Colors.black,
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(30.r),
                            bottomLeft: Radius.circular(30.r),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.shopping_cart, color: Colors.white),
                            SizedBox(width: 8.w),
                            Text(
                              'Add to Cart',
                              style: TextStyle(
                                  fontSize: 18.sp,
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700),
                            )
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding:
                      EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Description',
                        style: TextStyle(
                            fontSize: 20.sp, fontWeight: FontWeight.w700),
                      ),
                      Divider(),
                      SizedBox(
                        height: 10.h,
                      ),
                      Text(
                        name,
                        style: TextStyle(
                            fontSize: 12.sp, fontWeight: FontWeight.w700),
                      ),
                      SizedBox(
                        height: 10.h,
                      ),
                      Text(description),
                      SizedBox(
                        height: 10.h,
                      ),
                      Divider(),
                      Text('Customers Also Brought',
                          style: TextStyle(
                              fontSize: 20.sp, fontWeight: FontWeight.w700)),
                      SizedBox(
                        height: 10.h,
                      ),
                      SizedBox(
                        height: 200.h,
                        child: ListView.builder(
                          shrinkWrap: true,
                          scrollDirection: Axis.horizontal,
                          itemCount: popularModel.items.length,
                          physics: BouncingScrollPhysics(),
                          itemBuilder: (context, index) {
                            final item = popularModel.items[index];
                            return GestureDetector(
                              onTap: () {
                                Get.to(() => Productview(
                                  name: item['name'].toString(),
                                  image: item['image'].toString(),
                                  price: item['price'].toString(),
                                  description: item['description'].toString(),
                                ));
                              },
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: IntrinsicHeight(
                                  child: Container(
                                    width: 160,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(12),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.grey.shade200,
                                          blurRadius: 5,
                                          spreadRadius: 2,
                                        ),
                                      ],
                                    ),
                                    child: Padding(
                                      padding: EdgeInsets.all(8.0),
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Image.network(item['image'].toString(),
                                              height: 90.h),
                                          Text(
                                            item['name'].toString(),
                                            style: TextStyle(
                                              fontSize: 12.sp,
                                              fontWeight: FontWeight.bold,
                                            ),
                                            textAlign: TextAlign.center,
                                            maxLines: 4,
                                          ),
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                '\₹${item['price']}',
                                                style: TextStyle(
                                                  fontSize: 14.sp,
                                                  color: Colors.green,
                                                ),
                                              ),
                                              RatingBar.builder(
                                                initialRating:
                                                (item['rating'] as double?) ?? 0.0,
                                                minRating: 1,
                                                direction: Axis.horizontal,
                                                itemCount: 5,
                                                itemSize: 10.sp,
                                                itemPadding: EdgeInsets.symmetric(horizontal: 2.0),
                                                glowColor: Colors.yellow,
                                                onRatingUpdate: (rating) {},
                                                itemBuilder: (context, _) => const Icon(
                                                  Icons.star,
                                                  color: Colors.amber,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
SizedBox(height: 60,)
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
