import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:armaan_mini_market/data/apiClient/api.dart';
import 'package:armaan_mini_market/presentation/Cart/cart_controller.dart';
import 'package:armaan_mini_market/presentation/Delivery%20Time%20Slots/CollenctionTimeSection/Collectiontime_Section.dart';
import 'package:armaan_mini_market/presentation/bottomnav/page/bottom_nav.dart';
import 'package:http/http.dart' as http;
import 'package:lottie/lottie.dart';
// import 'package:telr_payment_gateway/telr_payment_gateway.dart';
// import 'package:telr_payment_gateway/telr_payment_gateway.dart';
import '../../../Completedpage.dart';
import '../../../data/models/admin_orderlist_model.dart';
import '../../../data/models/order_model.dart';
import '../../bottomnav/controller/bottomnav_controller.dart';
import '../CollenctionTimeSection/collection_time_controller.dart';
import '../DeliveryTimeSection/delivery_time_controller.dart';

class PaymentMethodController extends GetxController {
  var selectedIndex = 0.obs; // Selected payment method index
  var selectedPaymentMethod = 'Cash'.obs; // Store selected payment method
  var selectedAmount = ''.obs; // Store selected amount
  final DeliveryTimeController deliveryTimeController =
      DeliveryTimeController();
  final CartController cartController = Get.find();
  late final User? user;
  final box = GetStorage();
  var cashCheckedList = [false, false, false, false].obs;
  var cardCheckedList = [false, false, false].obs;
  var showPaymentSection = false.obs;
  final DeliveryTimeController controller = DeliveryTimeController();
  RxString platformVersions = 'Unknown'.obs;

  var paybycashItems =
      <String>['No Change Needed', 'AED 50', 'AED 100', 'AED 200'].obs;
  var cardItems = <String>['AED 60', 'AED 200', 'AED 300'].obs;
  final CartController cartcontroller = Get.find<CartController>();
  void updateSelectedIndex(int index) {
    selectedIndex.value = index;
    print(selectedIndex);
    if (selectedIndex.value == 0) {
      selectedPaymentMethod.value = 'Cash'; // Payment method
    } else if (selectedIndex.value == 1) {
      selectedPaymentMethod.value = 'Card'; // Payment method
    } else if (selectedIndex.value == 2){
      selectedPaymentMethod.value = 'Online'; // Payment method
    }
    print(selectedPaymentMethod);
  }

  @override
  void onInit() {
    // TODO: implement onInit
    // initPlatformState();
    super.onInit();
  }

  // Future<void> initPlatformState() async {
  //   String platformVersion;
  //   try {
  //     platformVersion = await TelrPaymentGateway.platformVersion ??
  //         'Unknown platform version';
  //   } on PlatformException {
  //     platformVersion = 'Failed to get platform version.';
  //   }

  //   platformVersions.value = platformVersion;
  // }

  void toggleCheckbox(int index) {
    if (selectedIndex.value == 0) {
      // Cash selected
      cardCheckedList.fillRange(0, cardCheckedList.length, false);
      cashCheckedList.fillRange(0, cashCheckedList.length, false);
      if (index < cashCheckedList.length) {
        cashCheckedList[index] = true;

        if (paybycashItems[index] == 'No Change Needed') {
          selectedAmount.value = ''; // Set to null or empty string
        } else {
          selectedAmount.value =
              paybycashItems[index]; // Store the selected cash amount
        }
      }
    } else {
      // Card selected
      cashCheckedList.fillRange(0, cashCheckedList.length, false);
      cardCheckedList.fillRange(0, cardCheckedList.length, false);
      if (index < cardCheckedList.length) {
        cardCheckedList[index] = true;
        selectedAmount.value =
            cardItems[index]; // Store the selected card amount
      }
    }

    double amountAsDouble = convertToDouble(selectedAmount.value);
    print('Selected Amount as Double: $amountAsDouble');

    // Refresh the UI
    update();
  }
  // Future<void> initiatePayment() async {
  //   try {
  //     print("Billing Details:");
  //     print("Name: John Doe");
  //     print("Email: john.doe@example.com");
  //     print("Phone: 528636596");
  //     print("City: Dubai");
  //     print("Country: AE");

  //     // Call TelrPaymentGateway to initiate the payment and get the response
  //     String message = await TelrPaymentGateway.callTelRForTransaction(
  //       store_id: '31730',
  //       key: '6QsRj-Wxw7S@R6sz',
  //       amount: cartcontroller.totalPrice.toString(),
  //       app_install_id: "123456", // Your app install ID
  //       app_name: "Grocery",
  //       app_user_id: "12345", // User ID
  //       app_version: "1.0.0", // App version
  //       sdk_version: "123", // SDK version
  //       mode: "1", // Set mode to "0" for test, "1" for live mode
  //       tran_type: 'sale',
  //       tran_cart_id: "1003", // Transaction Cart ID
  //       desc: "Test Payment", // Payment description
  //       tran_lang: 'EN',
  //       tran_currency: 'AED',
  //       bill_city: "Dubai", // Billing city
  //       bill_country: "AE", // Billing country
  //       bill_region: "Dubai", // Billing region
  //       bill_address: "SIT GTower", // Billing address
  //       bill_first_name: "John", // Billing first name
  //       bill_last_name: "Doe", // Billing last name
  //       bill_title: "Mr", // Billing title
  //       bill_email: "john.doe@example.com", // Billing email
  //       bill_phone: "528636596", // Billing phone
  //     ) ?? 'Unknown Message';

  //     // Print the response message (URL or status)
  //     print("Telr Payment Response: $message");

  //     // Check if the response is success or failure
  //     // if (message == "SUCCESS") {
  //     //   print("Payment successful!");
  //     //   postOrder();
  //     // } else {
  //     //   print("Payment failed with response: $message");
  //     // }
  //     message == 'SUCCESS'?
  //     print('Success: Payment Successful'): print('Failed : Payment Failed');
  //     Get.dialog(
  //       Center(
  //         child: Column(
  //           mainAxisSize: MainAxisSize.min,
  //           children: [
  //             Lottie.asset('assets/r00lF9hJbe.json'),
  //           ],
  //         ),
  //       ),
  //       barrierDismissible: false,
  //       barrierColor: Colors.black.withOpacity(0.5),
  //     );
  //     Future.delayed(Duration(seconds: 4), () {
  //       postOrder();
  //     });
  //   } catch (e) {
  //     print("Error occurred during payment process: $e");
  //    Get.snackbar('Error', 'Something Went Wrong');
  //   }
  // }
 
 
  double convertToDouble(String amount) {
    final numericString = amount.replaceAll(RegExp(r'[^0-9.]'), '');
    return double.tryParse(numericString) ?? 0.0;
  }

  void backToDeliveryTime() {
    showPaymentSection.value = false;
  }

  void saveSelectedPaymentMethod() {
    if (selectedIndex.value == 0) {
      selectedPaymentMethod.value = 'Cash';
    } else if (selectedIndex.value == 1){
      selectedPaymentMethod.value = 'Card';
    }else if (selectedIndex.value == 1){
      selectedPaymentMethod.value = 'Online';
    }

    print('Selected Payment Method: ${selectedPaymentMethod.value}');
    print('Selected Amount: ${selectedAmount.value}');
  }

  Future<void> postOrder() async {
    GetStorage bix = GetStorage();
    final DeliveryTimeController controller =
        Get.find<DeliveryTimeController>();
    final CollectionTimeController collectionTimecontroller =
        Get.find<CollectionTimeController>();

    final BottomNavController bottomNavController =
        Get.find<BottomNavController>();
    final String token = box.read('access_token');

    print(
        'Selected Day : ${controller.selectedIndex.value == 0 ? controller.today : controller.tomorrow}');
    print('Selected Time Slot: ${controller.selectedTimeSlot.value}');
    print('count: ${cartcontroller.total_quantity}');

    print('method: $selectedPaymentMethod');

    double changeAmount = convertToDouble(selectedAmount.value);
    double totalAmount = convertToDouble(cartcontroller.totalPrice);
    double delivery = convertToDouble(
        cartController.delivery_charge.value.isNotEmpty
            ? cartController.delivery_charge.value
            : '0.0');

    print('Change needed: $changeAmount');
    print('amount: $totalAmount');

    if (changeAmount == null) {
      changeAmount = 0.0;
      print('Change amount is null, setting to $changeAmount');
    }

    List<Map<String, dynamic>> items = cartcontroller.getCartItems().map((item) {
      return {
        "product_id": item['product_id'],
        "quantity": item['quantity'],
        "price": item['price'],
        "services": (item['services'] as List<dynamic>?)
            ?.map((serviceItem) {
              final serviceId = serviceItem['service']?['id'];
              // Ensure `service_id` is valid
              if (serviceId == null) {
                print("Invalid service_id for service: $serviceItem");
                return null;
              }
              return {
                "id": serviceId, // Nested `service_id`
                "name": serviceItem['service']?['name'] ?? 'Unknown Service',
                "price": serviceItem['price'],
              };
            })
            .where((service) => service != null)
            .toList(), // Filter out invalid services
      };
    }).toList();

    print('Items: $items');
    print(bix.read('selectedButton'));
    final Map<String, dynamic> body = {
      "type": bix.read('selectedButton') ?? 'grocery',
      "shop_id": GetStorage().read('selected_shop_id'),
      "collection": {
        "date": collectionTimecontroller.selectedIndex.value == 0
            ? controller.today
            : controller.tomorrow,
        "time_slot": collectionTimecontroller.collectionTimeSlot.value
      },
      "delivery": {
        "date": controller.selectedIndex.value == 0
            ? controller.today
            : controller.tomorrow,
        "time_slot": controller.selectedTimeSlot.value,
      },
      "payment": {
        "method": selectedPaymentMethod.value.toLowerCase(),
        "change": changeAmount == 0 ? null : changeAmount
      },
      "delivery_charge": delivery,
      "instructions": cartController.instractionsForApi,
      "total": {
        "count": cartcontroller.total_quantity.value,
        "amount": totalAmount,
      },
      "items": items
    };

    try {
      final response = await http.post(
        Uri.parse(Api.Order),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token'
        },
        body: json.encode(body),
      );

      print(body);
      print(response.request);
      if (response.statusCode == 200) {
        print(body);
        print('Order placed successfully: ${response.body}');
        cartController.clearLocalCart();
        GetStorage().remove('status');
        if (selectedPaymentMethod.value.toLowerCase() == 'cash' ||
            selectedPaymentMethod.value.toLowerCase() == 'card') {
          Get.dialog(
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Lottie.asset('assets/r00lF9hJbe.json'),
                ],
              ),
            ),
            barrierDismissible: false,
            barrierColor: Colors.black.withOpacity(0.5),
          );

          // Future.delayed(const Duration(seconds: 4), () {
          //   Get.offAll(() => const Completedpage());
          // });
        } else {
          Get.offAll(() => CustomBottomNavBar());
        }
        // Get.offAll(() => CustomBottomNavBar());
        Get.snackbar(
          'Order Success',
          'Your order has been placed successfully!',
          snackPosition: SnackPosition.BOTTOM,
          duration: const Duration(seconds: 1),
        );
      } else {
        print(
            'Failed to place order: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('Error: $e');
    }
  }
}
