import 'package:fishing_tackles/presentation/CheckOut/CheckOut.dart';
import 'package:fishing_tackles/presentation/sign_in_screen/LoginPage.dart';
import 'package:fishing_tackles/widgets/Button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';

import '../../core/constants/Rest.dart';
import '../../data/models/cart_models.dart';
import '../../widgets/Drawer.dart';
import '../../widgets/app_bar/Appbar.dart';
import 'CartController.dart';

class Cart extends StatelessWidget {
  const Cart({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final CartController cartController = Get.put(CartController());
    final CartModel cartModel = CartModel();
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CustomAppBar(
        title: 'Cart',
      ),
      drawer: CustomDrawer(),
      body: Obx(() {
      if (cartController.cartItems.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.shopping_cart_outlined,
                size: 80.sp,
                color: Colors.grey,
              ),
              SizedBox(height: 16.h),
              Text(
                "Your cart is empty",
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        );
      } else {
        // Show cart items when the cart is not empty
        return SingleChildScrollView(
          child: Column(
            children: [
              ListView.builder(
                scrollDirection: Axis.vertical,
                shrinkWrap: true,
                physics: BouncingScrollPhysics(),
                itemCount: cartController.cartItems.length,
                itemBuilder: (context, index) {
                  final item = cartController.cartItems[index];
                  return Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                    child: Container(
                      padding: EdgeInsets.all(12.w),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 4.0,
                            offset: Offset(0, 2),
                          ),
                        ],
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Row(
                        children: [
                          Image.network(
                            "${RestApi.Image_Url}/product/thumb_images/${item['image']}",
                            width: 60.w,
                            height: 60.h,
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        item['name'],
                                        style: TextStyle(
                                            fontSize: 12.sp, fontWeight: FontWeight.bold),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    IconButton(
                                      icon: Icon(Icons.cancel_outlined),
                                      onPressed: () {
                                        cartController.removeItem(index);
                                      },
                                    ),
                                  ],
                                ),
                                SizedBox(height: 8.h),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '\₹${item['price']}',
                                      style: TextStyle(
                                          fontSize: 16.sp, fontWeight: FontWeight.bold),
                                    ),
                                    Obx(() {
                                      return Container(
                                        height: 32.h,
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(12.r),
                                            border: Border.all(color: Colors.black)),
                                        child: Row(
                                          children: [
                                            IconButton(
                                              onPressed: () {
                                                cartController.decreaseQuantity(index);
                                              },
                                              icon: Icon(Icons.remove),
                                            ),
                                            Text(
                                              cartController.cartItems[index]['quantity'].toString(),
                                              style: TextStyle(fontSize: 18),
                                            ),
                                            IconButton(
                                              onPressed: () {
                                                cartController.increaseQuantity(index);
                                              },
                                              icon: Icon(Icons.add),
                                            ),
                                          ],
                                        ),
                                      );
                                    }),

                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              Padding(
                padding:  EdgeInsets.symmetric(horizontal: 20.w,vertical: 10.h),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text('Subtotal', style: TextStyle(fontWeight: FontWeight.bold)),
                        SizedBox(width: 30.w),
                        Text(':'),
                        SizedBox(width: 10.w),
                        Obx(() {
                          double subtotal = cartController.calculateSubtotal();
                          return Text('\₹$subtotal', style: TextStyle(fontWeight: FontWeight.bold));
                        }),

                      ],
                    ),

                    SizedBox(height: 8.h,),
                    Divider(color: Colors.black,),
                    SizedBox(height: 8.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text('Shipping', style: TextStyle(fontWeight: FontWeight.bold)),
                        SizedBox(width: 30.w),
                        Text(':'),
                        SizedBox(width: 10.w),
                        Text('\₹100.00', style: TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                    SizedBox(height: 10.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text('Tax', style: TextStyle(fontWeight: FontWeight.bold)),
                        SizedBox(width: 60.w),
                        Text(':'),
                        SizedBox(width: 10.w),
                        Text('\₹40.00', style: TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                    SizedBox(height: 8.h),
                    Divider(color: Colors.black,),
                    SizedBox(height: 8.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text('Grand Total', style: TextStyle(fontWeight: FontWeight.bold)),
                        SizedBox(width: 12.w),
                        Text(':'),
                        SizedBox(width: 10.w),
                        Obx(() {
                          double grandtotal = cartController.calculateGrandTotal();
                          return Text('\₹$grandtotal', style: TextStyle(fontWeight: FontWeight.bold));
                        }),
                        SizedBox(width: 10.w,),
                        Button(
                            color: Colors.black,
                            text: Row(
                              children: [
                                Image.asset(
                                  'assets/check.png',  // Path to your local image
                                  width: 22.w,  // Adjust the size of the image
                                  height: 22.h,
                                ),
                                SizedBox(width: 4.w,),
                                Text('Check out',style: TextStyle(color: Colors.white,fontWeight: FontWeight.bold,fontSize: 14.sp),),
                              ],
                            ),
                            ontap: (){
                              Get.to(Loginpage());
                            }
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }
    }),

    );
  }
}
