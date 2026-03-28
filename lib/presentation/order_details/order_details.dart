import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:armaan_mini_market/constants/app_colors.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_location_marker/flutter_map_location_marker.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get_storage/get_storage.dart';
import 'package:armaan_mini_market/presentation/Cart/cart_page.dart';
import 'package:armaan_mini_market/presentation/CheckOut/CheckOutPage.dart';
import 'package:armaan_mini_market/presentation/Delivery%20Time%20Slots/delivery_time_slots.dart';
import 'package:armaan_mini_market/presentation/home_screen/page/home_page.dart';
import 'package:armaan_mini_market/tst12.dart';
import 'package:armaan_mini_market/widgets/button/button.dart';
import 'package:armaan_mini_market/widgets/custom_network_image.dart';
import '../../data/apiClient/api.dart';
import '../../data/models/register_model.dart';
import '../Cart/cart_controller.dart';
import '../Language Selection/language_controller.dart';
import '../account/address/address.dart';
import '../account/user_data.dart';
import '../sign_up_screen/controller/signup_controller.dart';

class OrderDetails extends StatelessWidget {
  OrderDetails({super.key})
      : textController = TextEditingController(
          text: Get.find<CartController>().specialRequest.value,
        );
  final CartController cartController = Get.find();
  final MapController mapController = MapController();
  final SignupController signupController = Get.put(SignupController());
  final WelcomeController languagecontroller = Get.put(WelcomeController());
  final UserController userController = Get.put(UserController());
  final TextEditingController textController;
  GetStorage Box = GetStorage();

  final Set<int> _selected = {};

  static final List<({IconData icon, String label})> _items = [
    (icon: Icons.door_front_door_outlined, label: 'Leave at\ndoor'),
    (icon: Icons.phone_disabled_outlined, label: 'Avoid\ncalling'),
  ];

  @override
  Widget build(BuildContext context) {
    final box = GetStorage();
    final SignupController signupController = Get.put(SignupController());
    final token = box.read('access_token');
    final amount = ["AED 2", "AED 4", "AED 6", "Custom ✗"];
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: AppColors.primary,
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
              Get.back();
            },
          ),
          title: Padding(
            padding: EdgeInsets.symmetric(horizontal: 70.w),
            child: Text(
              languagecontroller.orderText,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w500,
                fontSize: 17.sp,
              ),
            ),
          ),
        ),
        body: SingleChildScrollView(
          child: Column(
            children: [
              IntrinsicHeight(
                child: Container(
                  // height: 140.h,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(20.r),
                      bottomRight: Radius.circular(20.r),
                    ),
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 14.w),
                    child: token != null
                        ? FutureBuilder<UserModel?>(
                            future: userController
                                .fetchUserData(), // Fetch user data
                            builder: (context, snapshot) {
                              if (snapshot.connectionState ==
                                  ConnectionState.waiting) {
                                return Center(
                                    child: CircularProgressIndicator());
                              } else if (snapshot.hasData) {
                                final user = snapshot.data;
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      user?.name ?? 'Name',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 16.sp,
                                      ),
                                    ),
                                    Text(
                                      user?.mobileNo ?? 'Ph no:',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 13.sp,
                                      ),
                                    ),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          "${languagecontroller.kmText}: ${user?.distance ?? ''}",
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 12.sp,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                        Column(
                                          // mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              languagecontroller
                                                  .totalamountText,
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.w500,
                                                fontSize: 12.sp,
                                              ),
                                            ),
                                            if (cartController.isLoggedIn() &&
                                                cartController
                                                    .getCartItems()
                                                    .isNotEmpty) ...[
                                              Obx(() {
                                                return Container(
                                                  decoration:
                                                      const BoxDecoration(
                                                    color: Colors.green,
                                                    // borderRadius: BorderRadius.circular(5.r),
                                                  ),
                                                  child: IntrinsicWidth(
                                                    child: Padding(
                                                      padding:
                                                          EdgeInsets.symmetric(
                                                              horizontal: 8.w),
                                                      child: Text(
                                                        "\AED ${cartController.total_amount.value}",
                                                        style: TextStyle(
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          fontSize: 14.sp,
                                                          color: Colors.white,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                );
                                              }),
                                            ]
                                          ],
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 10.h),
                                  ],
                                );
                              } else {
                                return Center(
                                    child: Text('No user data found.'));
                              }
                            },
                          )
                        : Center(
                            child: Text(
                              languagecontroller.pleaseloginText,
                              style: TextStyle(
                                  fontSize: 18.sp, fontWeight: FontWeight.bold),
                            ),
                          ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 12.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      margin: EdgeInsets.only(top: 10.h),
                      decoration: BoxDecoration(
                          border: Border(
                            top: BorderSide(color: Colors.black38, width: 1),
                            bottom: BorderSide(color: Colors.black38, width: 1),
                            left: BorderSide(color: Colors.black38, width: 1),
                            right: BorderSide(color: Colors.black38, width: 1),
                          ),
                          borderRadius: BorderRadius.circular(10)),
                      child: Column(
                        children: [
                          // Map Container
                          ClipRRect(
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(12.r),
                              topRight: Radius.circular(12.r),
                            ),
                            child: SizedBox(
                              height: 150.h,
                              width: double.infinity,
                              child: FlutterMap(
                                mapController: mapController,
                                options: MapOptions(
                                  initialCenter:
                                      cartController.userLocation.value,
                                  initialZoom: 15.0,
                                  onTap: (tapPosition, point) {
                                    cartController.currentLocation.value =
                                        point;
                                  },
                                ),
                                children: [
                                  TileLayer(
                                    urlTemplate:
                                        'https://mt{s}.google.com/vt/lyrs=m&x={x}&y={y}&z={z}',
                                    subdomains: ['0', '1', '2', '3'],
                                  ),
                                  MarkerLayer(
                                    markers: [
                                      Marker(
                                        point:
                                            cartController.userLocation.value,
                                        width: 40.w,
                                        height: 40.h,
                                        child: Icon(Icons.location_pin,
                                            size: 40, color: AppColors.primary),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.all(12.w),
                            decoration: BoxDecoration(
                                color: Colors.white,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.grey.withOpacity(0.2),
                                    spreadRadius: 1,
                                    blurRadius: 4,
                                    offset: Offset(0, 2),
                                  ),
                                ],
                                borderRadius: BorderRadius.only(
                                    bottomLeft: Radius.circular(10),
                                    bottomRight: Radius.circular(10))),
                            child: Obx(() {
                              final user = cartController.userData.value!;
                              return Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Icon(Icons.location_on,
                                      size: 20.sp, color: Colors.black),
                                  SizedBox(width: 8.w),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          user['address'] ??
                                              'No address available',
                                          style: TextStyle(
                                            fontSize: 12.sp,
                                            color: Colors.black,
                                          ),
                                          maxLines: 3,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        SizedBox(height: 4.h),
                                        Text(
                                          "Mobile number: ${user['mobile_no'] ?? ''}",
                                          style: TextStyle(
                                              fontSize: 11.sp,
                                              color: Colors.grey[700]),
                                        ),
                                      ],
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () {
                                      Get.off(AddressPage(changeaddress: true));
                                    },
                                    child: Text(
                                      'Change',
                                      style: TextStyle(
                                        color: AppColors.primary,
                                        fontSize: 12.sp,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            }),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      height: 10.h,
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'ADD DELIVERY INSTRUCTIONS',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: Colors.grey.shade600,
                            fontSize: 12.sp,
                            letterSpacing: 0.6,
                          ),
                        ),
                        SizedBox(height: 10.h),
                        SizedBox(
                          height: 100.h,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: _items.length,
                            separatorBuilder: (_, __) => SizedBox(width: 12.w),
                            itemBuilder: (context, index) {
                              final item = _items[index];
                              final selected = _selected.contains(index);
                              return GestureDetector(
                                onTap: () {},
                                child: Container(
                                  width: 100.w,
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 8.w, vertical: 8.h),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(14.r),
                                    border: Border.all(
                                      color: selected
                                          ? AppColors.primary
                                          : Colors.transparent,
                                      width: 2,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.06),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        item.icon,
                                        size: 26.sp,
                                        color: Colors.grey.shade800,
                                      ),
                                      SizedBox(height: 6.h),
                                      Text(
                                        item.label,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: 11.sp,
                                          fontWeight: FontWeight.w500,
                                          color: Colors.grey.shade800,
                                          height: 1.2,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12.h),
                    Divider(
                        height: 1, thickness: 1, color: Colors.grey.shade300),
                    SizedBox(height: 12.h),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        "COMMENTS",
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade800,
                          fontSize: 13.sp,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                      child: TextField(
                        controller: textController,
                        onChanged: (value) {
                          cartController.specialRequest.value = value;
                        },
                        maxLines: 5,
                        minLines: 4,
                        textCapitalization: TextCapitalization.sentences,
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: Colors.grey.shade800,
                        ),
                        decoration: InputDecoration(
                          hintText: "Add a note to your order",
                          hintStyle: TextStyle(
                            fontSize: 14.sp,
                            color: Colors.grey.shade500,
                            fontWeight: FontWeight.w400,
                          ),
                          filled: true,
                          fillColor: Colors.transparent,
                          border: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 14.h,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      "Optional. E.g Please don't ring the bell.",
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: Colors.grey.shade700,
                        height: 1.35,
                      ),
                    ),
                    SizedBox(
                      height: 10.h,
                    ),
                    Text(
                      languagecontroller.orderitemsText,
                      style: TextStyle(
                        color: Colors.green.shade800,
                        fontWeight: FontWeight.w600,
                        fontSize: 14.sp,
                      ),
                    ),
                    ListView.builder(
                      shrinkWrap: true,
                      physics: BouncingScrollPhysics(),
                      scrollDirection: Axis.vertical,
                      itemCount: cartController.getCartItems().length,
                      itemBuilder: (context, index) {
                        final item = cartController.getCartItems()[index];
                        return Column(
                          children: [
                            ListTile(
                              leading: Container(
                                height: 50.h,
                                width: 50.w,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10.r),
                                  color: Colors.white,
                                ),
                                child: Center(
                                  child: item['image'] != null &&
                                          item['image'].isNotEmpty
                                      ? CustomNetworkImage(
                                          imageUrl:
                                              '${Api.ImageUrl}/products/${item['image']}',
                                          width: 80.w,
                                          height: 80.h,
                                          fit: BoxFit.contain,
                                          errorWidget: Icon(
                                            Icons.hide_image_outlined,
                                            size: 50.sp,
                                            color: Colors.grey,
                                          ),
                                        )
                                      : Icon(
                                          Icons.hide_image_outlined,
                                          size: 50.sp,
                                          color: Colors.grey,
                                        ),
                                ),
                              ),
                              title: Text(
                                item['name'],
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12.sp,
                                ),
                                //overflow: TextOverflow.ellipsis,
                              ),
                              subtitle: Row(
                                children: [
                                  if (Box.read('selectedButton') ==
                                      'grocery') ...[
                                    Text(
                                      item['price'],
                                      style: TextStyle(color: Colors.green),
                                    ),
                                    SizedBox(
                                      width: 5.w,
                                    ),
                                    Text(
                                      '*${item['quantity']}',
                                      style: TextStyle(color: Colors.green),
                                    ),
                                  ] else if (Box.read('selectedButton') ==
                                      'laundry') ...[
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children:
                                          (item['services'] as List<dynamic>? ??
                                                  [])
                                              .map<Widget>((service) {
                                        // Extract service name from the nested structure
                                        final serviceName = (service is Map &&
                                                service['service'] != null &&
                                                service['service']['name'] !=
                                                    null)
                                            ? service['service']['name']
                                            : 'Unknown Service';
                                        print('Services: ${item['services']}');
                                        return Text(
                                          serviceName,
                                          style: TextStyle(fontSize: 10.sp),
                                        );
                                      }).toList(),
                                    ),
                                  ],
                                ],
                              ),
                              trailing: Box.read('selectedButton') == 'laundry'
                                  ? Padding(
                                      padding:
                                          EdgeInsets.symmetric(vertical: 12.h),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.end,
                                        children: (item['services']
                                                    as List<dynamic>? ??
                                                [])
                                            .map<Widget>((service) {
                                          final servicePrice =
                                              (service is Map &&
                                                      service['price'] != null)
                                                  ? service['price']
                                                  : '0';
                                          return Text(
                                            '\AED${servicePrice}',
                                            style: TextStyle(
                                              fontWeight: FontWeight.w600,
                                              fontSize: 10.sp,
                                            ),
                                          );
                                        }).toList(),
                                      ),
                                    )
                                  : Text(
                                      calculateTotalPrice(
                                          item['price'], item['quantity']),
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 10.sp,
                                      ),
                                    ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14.r),
                              ),
                              tileColor: Colors.grey.shade200,
                            ),
                            SizedBox(
                              height: 14.h,
                            )
                          ],
                        );
                      },
                    ),
                    Divider(
                      thickness: 1.6,
                    ),
                    Padding(
                      padding: const EdgeInsets.all(9.0),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Subtotal',
                                style: TextStyle(
                                    fontSize: 14.sp,
                                    color: Colors.grey,
                                    fontWeight: FontWeight.w500),
                              ),
                              if (cartController.isLoggedIn() &&
                                  cartController.getCartItems().isNotEmpty) ...[
                                Obx(() {
                                  return Text(
                                    "\AED ${cartController.total_amount.value}",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18.sp,
                                      color: Colors.black,
                                    ),
                                  );
                                }),
                              ],
                            ],
                          ),
                          Divider(
                            thickness: 1.4,
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Delivery Charges',
                                style: TextStyle(
                                    fontSize: 14.sp,
                                    color: Colors.grey,
                                    fontWeight: FontWeight.w500),
                              ),
                              Obx(
                                () => Text(
                                  "\AED ${cartController.delivery_charge.value}",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18.sp,
                                    color: Colors.black,
                                  ),
                                ),
                              )
                            ],
                          ),
                          Divider(
                            thickness: 1.4,
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Service Charges',
                                style: TextStyle(
                                    fontSize: 14.sp,
                                    color: Colors.grey,
                                    fontWeight: FontWeight.w500),
                              ),
                              Text(
                                "AED 0.00",
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18.sp,
                                  color: Colors.black,
                                ),
                              )
                            ],
                          ),
                          Divider(
                            thickness: 1.4,
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                languagecontroller.totalamountText,
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  color: Colors.green,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              if (cartController.isLoggedIn() &&
                                  cartController.getCartItems().isNotEmpty) ...[
                                Obx(() {
                                  return Text(
                                    "\AED ${cartController.totalPrice}",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18.sp,
                                      color: Colors.green,
                                    ),
                                  );
                                }),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Button(
                          size: Size(80.w, 44.h),
                          color: AppColors.primary,
                          text: Text(
                            languagecontroller.prevText,
                            style: TextStyle(color: Colors.white),
                          ),
                          ontap: () {
                            Get.back();
                          },
                        ),
                        SizedBox(
                          width: 18.w,
                        ),
                        Button(
                          size: Size(80.w, 44.h),
                          color: AppColors.primary,
                          text: Text(languagecontroller.nextText,
                              style: TextStyle(color: Colors.white)),
                          ontap: () {
                            final user = userController.user.value;
                            if (user == null ||
                                user.address == null ||
                                user.address!.isEmpty) {
                              Get.snackbar(
                                'Address Required',
                                'Please add an address before proceeding.',
                                snackPosition: SnackPosition.BOTTOM,
                                backgroundColor: AppColors.primary,
                                colorText: Colors.white,
                              );
                            } else {
                              // Navigate to DeliveryTimeSlots if the address is not empty
                              List<dynamic> cartItems =
                                  cartController.getCartItems();
                              cartController.delivery_charge.value;
                              Get.to(CheckOutPage(
                                cartItems: cartItems,
                              ));
                            }
                          },
                        ),
                      ],
                    ),
                    SizedBox(
                      height: 10,
                    )
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String calculateTotalPrice(dynamic price, dynamic quantity) {
  try {
    final double priceValue =
        price is int ? price.toDouble() : double.parse(price.toString());
    final int quantityValue =
        quantity is int ? quantity : int.parse(quantity.toString());

    final double total = priceValue * quantityValue;

    return total.toStringAsFixed(2);
  } catch (e) {
    return '0.00';
  }
}
