import 'dart:developer';
import 'dart:io';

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
import 'package:armaan_mini_market/presentation/Delivery%20Time%20Slots/delivery_time_slots.dart';
import 'package:armaan_mini_market/presentation/home_screen/page/home_page.dart';
import 'package:armaan_mini_market/tst12.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:armaan_mini_market/Completedpage.dart';
import 'package:armaan_mini_market/presentation/Cart/cart_controller.dart';
import '../Language Selection/language_controller.dart';
import '../account/address/address.dart';
import '../account/user_data.dart';
import '../sign_up_screen/controller/signup_controller.dart';

class CheckOutPage extends StatelessWidget {
  final List<dynamic> cartItems;
  CheckOutPage({super.key, required this.cartItems});
  final CartController cartController = Get.find();
  final MapController mapController = MapController();
  final SignupController signupController = Get.put(SignupController());
  final WelcomeController languagecontroller = Get.put(WelcomeController());
  final UserController userController = Get.put(UserController());
  GetStorage Box = GetStorage();
  @override
  Widget build(BuildContext context) {
    final box = GetStorage();
    final SignupController signupController = Get.put(SignupController());
    final token = box.read('access_token');
    final amount = ["AED 2", "AED 4", "AED 6", "Custom ✗"];
    final user = cartController.userData.value!;
    return WillPopScope(
      onWillPop: () async {
        cartController.resetPaymentSelection();
        return true; // Allow the back navigation
      },
      child: Directionality(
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
                cartController.resetPaymentSelection();
                Get.back();
              },
            ),
            title: Padding(
              padding: EdgeInsets.symmetric(horizontal: 70.w),
              child: Text(
                languagecontroller.checkout,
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
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        margin: EdgeInsets.only(top: 10.h),
                        decoration: BoxDecoration(
                            border: const Border(
                              top: BorderSide(color: Colors.black38, width: 1),
                              bottom:
                                  BorderSide(color: Colors.black38, width: 1),
                              left: BorderSide(color: Colors.black38, width: 1),
                              right:
                                  BorderSide(color: Colors.black38, width: 1),
                            ),
                            borderRadius: BorderRadius.circular(10)),
                        child: Column(
                          children: [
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
                                      subdomains: const ['0', '1', '2', '3'],
                                    ),
                                    MarkerLayer(
                                      markers: [
                                        Marker(
                                          point:
                                              cartController.userLocation.value,
                                          width: 40.w,
                                          height: 40.h,
                                          child: const Icon(Icons.location_pin,
                                              size: 40,
                                              color: AppColors.primary),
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
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                  borderRadius: const BorderRadius.only(
                                      bottomLeft: Radius.circular(10),
                                      bottomRight: Radius.circular(10))),
                              child: Obx(() {
                                final user = cartController.userData.value!;
                                return Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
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
                                            user['name'] ?? 'No Name',
                                            style: const TextStyle(
                                                fontWeight: FontWeight.w600),
                                          ),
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
                                        Get.off(
                                            AddressPage(changeaddress: true));
                                      },
                                      child: Text(
                                        'Change',
                                        style: TextStyle(
                                          color: Colors.black,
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
                        height: 5.h,
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(
                            vertical: 5.h, horizontal: 10.w),
                        decoration: BoxDecoration(
                            border: const Border(
                              top: BorderSide(color: Colors.black38, width: 1),
                              bottom:
                                  BorderSide(color: Colors.black38, width: 1),
                              left: BorderSide(color: Colors.black38, width: 1),
                              right:
                                  BorderSide(color: Colors.black38, width: 1),
                            ),
                            borderRadius: BorderRadius.circular(10)),
                        child: Row(
                          children: [
                            const Icon(Icons.delivery_dining),
                            SizedBox(
                              width: 10.w,
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  "Delivery",
                                  style: TextStyle(fontWeight: FontWeight.w600),
                                ),
                                Text(
                                    "Arriving in approx. ${user['travel_time']}")
                              ],
                            )
                          ],
                        ),
                      ),
                      SizedBox(
                        height: 5.h,
                      ),
                      Container(
                        padding: EdgeInsets.symmetric(
                            vertical: 5.h, horizontal: 10.w),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.black38, width: 1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment
                                  .center, // Align vertically center
                              children: [
                                Image.asset(
                                  "assets/Delivery Boy.png",
                                  height: 50,
                                  width: 50, // Explicit width added
                                  fit: BoxFit
                                      .cover, // Better fit to maintain aspect ratio
                                ),
                                SizedBox(
                                    width: 10.w), // Add horizontal spacing here
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Say thanks with a tip',
                                      style: TextStyle(
                                        fontSize: 12.sp,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    SizedBox(height: 4.h),
                                    Text(
                                      'Your rider keeps 100% of the tips',
                                      style: TextStyle(
                                        fontSize: 10.sp,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            SizedBox(
                                height: 10
                                    .h), // Optional vertical spacing between rows
                            Obx(() => Row(
                                  children: [
                                    _buildTipButton(context, '2'),
                                    SizedBox(width: 8.w),
                                    _buildTipButton(context, '4'),
                                    SizedBox(width: 8.w),
                                    _buildTipButton(context, '6'),
                                    SizedBox(width: 8.w),
                                    _buildTipButton(context, 'Custom'),
                                  ],
                                )),
                          ],
                        ),
                      ),
                      SizedBox(
                        height: 10.h,
                      ),
                      const Text(
                        "Pay With",
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      Obx(() {
                        final rewardPoints =
                            double.tryParse("${user['total_reward_points']}") ??
                                0.0;
                        final rewardAmount =
                            double.tryParse("${user['total_reward_amount']}") ??
                                0.0;
                        final totalAmount =
                            double.tryParse(cartController.totalPrice) ?? 0.0;
                        final isEnabled =
                            rewardPoints >= 100 && rewardAmount >= totalAmount;
                        return _buildRewardPaymentWithImage(
                          rewardPoints: rewardPoints.toStringAsFixed(2),
                          rewardAED: rewardAmount.toStringAsFixed(2),
                          isSelected:
                              cartController.selectedPaymentMethod.value ==
                                  PaymentMethod.reward,
                          onTap: isEnabled
                              ? () => cartController.selectedPaymentMethod
                                  .value = PaymentMethod.reward
                              : null, // disables onTap
                          enabled: isEnabled,
                        );
                      }),
                      SizedBox(
                        height: 10.h,
                      ),
                      Obx(() => _buildPaymentMethod(
                          icon: Icons.credit_card_sharp,
                          title: "Online Pay",
                          isSelected:
                              cartController.selectedPaymentMethod.value ==
                                  PaymentMethod.telr,
                          onTap: () async {
                            cartController.selectedPaymentMethod.value =
                                PaymentMethod.telr;
                          })),
                      // if (Platform.isIOS)
                      //   Obx(() => _buildPaymentMethod(
                      //         icon: Icons.apple,
                      //         title: "Apple Pay",
                      //         isSelected:
                      //             cartController.selectedPaymentMethod.value ==
                      //                 PaymentMethod.applePay,
                      //         onTap: () => cartController.selectedPaymentMethod
                      //             .value = PaymentMethod.applePay,
                      //       )),
                      Obx(() => _buildPaymentMethod(
                          icon: Icons.credit_card_sharp,
                          title: "Debit Or Credit Card",
                          isSelected:
                              cartController.selectedPaymentMethod.value ==
                                  PaymentMethod.debitCreditCard,
                          onTap: () async {
                            cartController.selectedPaymentMethod.value =
                                PaymentMethod.debitCreditCard;
                          })),
                      Obx(() => _buildPaymentMethod(
                            icon: Icons.money,
                            title: "Cash Delivery",
                            isSelected:
                                cartController.selectedPaymentMethod.value ==
                                    PaymentMethod.cashDelivery,
                            onTap: () => cartController.selectedPaymentMethod
                                .value = PaymentMethod.cashDelivery,
                          )),
                      Obx(() => _buildPaymentMethod(
                            icon: Icons.credit_card_rounded,
                            title: "Card Machine",
                            isSelected:
                                cartController.selectedPaymentMethod.value ==
                                    PaymentMethod.cardMachine,
                            onTap: () => cartController.selectedPaymentMethod
                                .value = PaymentMethod.cardMachine,
                          )),
                      SizedBox(
                        height: 10.h,
                      ),
                      Obx(() {
                        final method =
                            cartController.selectedPaymentMethod.value;

                        if (method == null) {
                          return const SizedBox.shrink();
                        }

                        return _buildPaymentSubmitButton(
                          method: method,
                          onTap: () async {
                            final payment = await cartController.postOrder();
                            if (payment != null) {
                              showTelrPaymentSheet(
                                  payment["url"], payment["order_id"]);
                            }
                          },
                        );
                      }),
                      const SizedBox(
                        height: 10,
                      )
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Pill-style pay control: "Pay with" + method icon + label (Apple Pay uses black like the system button).
  Widget _buildPaymentSubmitButton({
    required PaymentMethod method,
    required VoidCallback onTap,
  }) {
    late final IconData icon;
    late final String trailingLabel;
    switch (method) {
      case PaymentMethod.telr:
        icon = Icons.payment;
        trailingLabel = 'Online Pay';
        break;
      case PaymentMethod.reward:
        icon = Icons.card_giftcard_rounded;
        trailingLabel = 'Reward Points';
        break;
      case PaymentMethod.applePay:
        icon = Icons.apple;
        trailingLabel = 'Pay';
        break;
      case PaymentMethod.debitCreditCard:
        icon = Icons.credit_card_rounded;
        trailingLabel = 'Card';
        break;
      case PaymentMethod.cashDelivery:
        icon = Icons.payments_rounded;
        trailingLabel = 'Cash';
        break;
      case PaymentMethod.cardMachine:
        icon = Icons.credit_card_rounded;
        trailingLabel = 'Card Machine';
        break;
    }

    final textStyle = TextStyle(
      color: Colors.white,
      fontSize: 16.sp,
      fontWeight: FontWeight.w500,
    );

    return Material(
      color: AppColors.primary,
      borderRadius: BorderRadius.circular(999),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 14.h, horizontal: 20.w),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Pay with ', style: textStyle),
                  Icon(icon, color: Colors.white, size: 22.sp),
                  SizedBox(width: 4.w),
                  Text(trailingLabel, style: textStyle),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTipButton(BuildContext context, String amount) {
    final isCustom = amount == 'Custom';
    final isSelected = isCustom
        ? cartController.customTipAmount.value.isNotEmpty
        : cartController.selectedTip.value == amount;

    return GestureDetector(
      onTap: () async {
        if (isCustom) {
          final customAmount = await _showCustomTipDialog(context);
          if (customAmount != null && customAmount.isNotEmpty) {
            cartController.customTipAmount.value = customAmount;
            cartController.selectedTip.value = 'Custom';
          }
        } else {
          cartController.selectedTip.value = amount;
          cartController.customTipAmount.value = '';
        }
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 5.h),
        margin: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          border: Border.all(
            color: isSelected ? Colors.blue : Colors.grey,
          ),
          borderRadius: BorderRadius.circular(8),
          color: isSelected ? Colors.blue.shade50 : Colors.white,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              isCustom
                  ? cartController.customTipAmount.value.isNotEmpty
                      ? 'Custom (AED ${cartController.customTipAmount.value})'
                      : 'Custom'
                  : 'AED $amount',
              style: TextStyle(
                color: isSelected ? Colors.blue : Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (isCustom) ...[
              SizedBox(width: 4.w),
              Icon(Icons.edit,
                  size: 16.sp, color: isSelected ? Colors.blue : Colors.grey),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildRewardPaymentWithImage({
    required String rewardPoints,
    required String rewardAED,
    required bool isSelected,
    required VoidCallback? onTap,
    bool enabled = true,
  }) {
    return Stack(
      clipBehavior: Clip.none, // Allows the image to overflow
      children: [
        // Main payment method card
        Padding(
          padding: EdgeInsets.only(top: 30.h), // Space for the image
          child: _buildRewardPaymentMethod(
            rewardPoints: rewardPoints,
            rewardAED: rewardAED,
            isSelected: isSelected,
            onTap: onTap,
            enabled: enabled,
          ),
        ),

        // Gift image at the top
        Positioned(
          top: 0,
          left: 240.w,
          bottom: 30.h,
          child: Image.asset(
            'assets/Gift.png',
            width: 100.w,
            height: 100.h,
            fit: BoxFit.contain,
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentMethod({
    required IconData icon,
    required String title,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.only(bottom: 12.h),
        padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 10.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: isSelected ? AppColors.primary : Colors.grey.shade300,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, size: 24.sp),
            SizedBox(width: 12.w),
            Text(
              title,
              style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w600),
            ),
            const Spacer(),
            Container(
              width: 20.w,
              height: 20.h,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? AppColors.primary : Colors.grey.shade400,
                  width: 1.5,
                ),
              ),
              child: isSelected
                  ? Center(
                      child: Container(
                        width: 12.w,
                        height: 12.h,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.primary,
                        ),
                      ),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRewardPaymentMethod({
    required String rewardPoints,
    required String rewardAED,
    required bool isSelected,
    required VoidCallback? onTap,
    bool enabled = true,
  }) {
    return InkWell(
      onTap: enabled ? onTap : null,
      child: Opacity(
        opacity: enabled ? 1.0 : 0.5, // visually greyed out when disabled
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 20.w),
          decoration: BoxDecoration(
            gradient: enabled
                ? LinearGradient(
                    colors: [AppColors.primary, Colors.yellow.shade700],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : LinearGradient(
                    colors: [Colors.black, Colors.grey.shade700],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
            border: Border.all(
              color: isSelected ? Colors.white : Colors.black38,
              width: 1.5,
            ),
            borderRadius: BorderRadius.circular(10.r),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Reward Points",
                      style: TextStyle(color: Colors.white),
                    ),
                    Text(
                      rewardPoints,
                      style: TextStyle(
                        color: Colors.yellow.shade700,
                        fontWeight: FontWeight.w700,
                        fontSize: 16.sp,
                      ),
                    ),
                    Text(
                      "AED $rewardAED",
                      style: const TextStyle(color: Colors.white),
                    ),
                  ],
                ),
              ),
              Container(
                width: 20.w,
                height: 20.h,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected ? Colors.white : Colors.grey.shade300,
                    width: 1.5,
                  ),
                ),
                child: isSelected
                    ? Center(
                        child: Container(
                          width: 12.w,
                          height: 12.h,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                          ),
                        ),
                      )
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> showTelrPaymentSheet(String url, String orderId) async {
    final controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (url) {
            log("Page started: $url");
          },
          onPageFinished: (url) {},
        ),
      )
      ..loadRequest(Uri.parse(url));

    await showModalBottomSheet(
      context: Get.context!,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          height: Get.height * 0.9,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          ),
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.symmetric(vertical: 10),
                width: 40,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              Expanded(child: WebViewWidget(controller: controller)),
            ],
          ),
        );
      },
    );
    final isSuccess = await cartController
        .checkPaymentStatus(cartController.currentOrderId.value);

    print("Payment Status: $isSuccess");

    if (isSuccess) {
      Get.offAll(() => Completedpage(
            orderId: cartController.currentOrderId.value,
            orderDate: cartController.currentOrderDate.value,
          ));
    } else {
      Get.snackbar(
        "Payment Verification",
        "The payment verification failed. Please check your order history.",
      );
    }
  }
}

Future<String?> _showCustomTipDialog(BuildContext context) {
  final controller = TextEditingController();

  return showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Enter Custom Tip'),
      content: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        decoration: const InputDecoration(
          hintText: 'Enter amount in AED',
          prefixText: 'AED ',
          border: OutlineInputBorder(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () {
            if (controller.text.isNotEmpty &&
                double.tryParse(controller.text) != null) {
              Navigator.pop(context, controller.text);
            }
          },
          child: const Text('Confirm'),
        ),
      ],
    ),
  );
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
