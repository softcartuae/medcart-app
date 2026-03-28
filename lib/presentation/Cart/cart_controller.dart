// ignore_for_file: unused_import
import 'dart:math';

import 'package:armaan_mini_market/data/models/product_varient_value_model.dart';
import 'package:flutter/material.dart';
// import 'package:geocoding/geocoding.dart';
// import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:latlong2/latlong.dart';
import 'package:lottie/lottie.dart';
// import 'package:telr_payment_gateway/telr_payment_gateway.dart';
import 'dart:convert';

import '../../Completedpage.dart';
import '../../data/apiClient/api.dart';
import '../../data/apiClient/bottom_api_services.dart';
import '../../data/models/models.dart';
import '../bottomnav/controller/bottomnav_controller.dart';
import '../bottomnav/page/bottom_nav.dart';

enum PaymentMethod {
  reward,
  applePay,
  debitCreditCard,
  cashDelivery,
  cardMachine,
}

class CartController extends GetxController {
  /// Values sent on the order body as `instractions` (API spelling).
  static const String instructionLeaveAtDoor = 'leave at door';
  static const String instructionAvoidCalling = 'avoid calling';
  static const String instructionDontRingBell = 'dont ring bell';

  /// Selected delivery instruction keys (multi-select). Drives checkout UI + `instractions` in `postOrder`.
  final ValueNotifier<Set<String>> deliveryInstructionsNotifier =
      ValueNotifier<Set<String>>(<String>{});

  var cartItems = <Map<String, dynamic>>[].obs;
  var popularProducts = <Models>[].obs;
  var fetchedcartItems = <Map<String, dynamic>>[].obs;
  var products = <Map<String, dynamic>>[].obs;
  final BottomApiService apiService = BottomApiService();
  var total_amount = "0.00".obs;
  var total_quantity = "0".obs;
  var delivery_charge = "0.00".obs;
  var currentLocation = Rx<LatLng>(LatLng(24.4971, 54.4060));
  final Rx<LatLng> userLocation = LatLng(0, 0).obs;
  var userData = Rx<Map<String, dynamic>?>(null);
  final RxString selectedTip = ''.obs;
  final RxString customTipAmount = ''.obs;
  final selectedPaymentMethod = Rx<PaymentMethod?>(null);
  var selectedPaymentMethodss = 'Cash'.obs;
  var specialRequest = ''.obs;
  final TextEditingController numberController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final box = GetStorage();
  GetStorage Box = GetStorage();
  String currentDate = DateFormat('dd-MM-yyyy').format(DateTime.now());
  @override
  void onInit() {
    super.onInit();
    loadCartItems();
    if (isLoggedIn()) {
      final token = box.read('access_token');
      if (token != null) {
        fetchCartItems();
      }
    }
  }



  void toggleDeliveryInstruction(String apiValue) {
    final next = Set<String>.from(deliveryInstructionsNotifier.value);
    if (next.contains(apiValue)) {
      next.remove(apiValue);
    } else {
      next.add(apiValue);
    }
    deliveryInstructionsNotifier.value = next;
  }

  /// Sorted list for JSON (`instractions` array).
  List<String> get instractionsForApi {
    final list = List<String>.from(deliveryInstructionsNotifier.value);
    list.sort();
    return list;
  }

  void clearDeliveryInstructions() {
    deliveryInstructionsNotifier.value = <String>{};
  }

  void clearLocalCart() {
    cartItems.clear();
    box.remove('cartItems');
    printStoredItems();
    clearDeliveryInstructions();
  }

  void loadCartItems() {
    final savedCart = box.read('cartItems');
    if (savedCart != null) {
      cartItems.assignAll(List<Map<String, dynamic>>.from(savedCart));
    }
  }

  void saveCartItems() {
    box.write('cartItems', cartItems);
    printStoredItems();
  }

  String get totalPrice {
    double total = double.tryParse(total_amount.value) ?? 0.0;
    double delivery = double.tryParse(delivery_charge.value) ?? 0.0;
    return (total + delivery).toStringAsFixed(2);
  }

  // Optional: If you need to trigger recalculations explicitly
  void updateTotalAmount(String amount) {
    total_amount.value = amount;
  }

  void updateDeliveryCharge(String charge) {
    delivery_charge.value = charge;
  }

  int get uniqueItemCount => cartItems.length;

  int get itemCount =>
      cartItems.fold(0, (sum, item) => sum + (item['quantity'] as int));

  Future<void> loadProducts() async {
    final fetchedProducts = await apiService.fetchProducts();
    products.assignAll(fetchedProducts);
  }

  void afterLogin() {
    final token = box.read('access_token');
    if (token != null) {
      fetchCartItems();
    }
  }

  Future<void> toggleCart(
      int? Id,
      String type,
      int productId,
      String itemName,
      String itemPrice,
      String itemImage,
      Map<int, Map<String, dynamic>>? selectedServices,
      {int? variantId,
      ProductVariant? selectedVariant}) async {
    final isLaundry = Box.read('selectedButton') == 'laundry';

    if (!isLaundry) {
      final isAlreadyInFetchedCart =
          fetchedcartItems.any((item) => item['product_id'] == productId);
      if (isAlreadyInFetchedCart) {
        Get.snackbar('Info', '$itemName is already in the cart.');
        return;
      }

      // final String? type = box.read('selectedButton') ?? 'grocery';

      final itemIndex =
          cartItems.indexWhere((item) => item['product_id'] == productId);
      if (itemIndex >= 0) {
        cartItems.removeAt(itemIndex);
      }
    }
    List<Map<String, dynamic>> servicesList = [];
    if (selectedServices != null) {
      selectedServices.forEach((id, service) {
        servicesList.add({
          'id': id,
          'name': service['name'],
          'price': service['price'],
        });
      });
    }
    print('fffff: ${servicesList}');
    var type = Box.read('selectedButton') ?? 'grocery';
    if (type == 'promotion') {
      type = 'grocery';
    }
    // Create a new cart item
    final newItem = {
      'promotion_item_id': Id,
      'type': type,
      'product_id': productId,
      "variant_id": variantId,
      "variant": selectedVariant?.toMap(),
      'name': itemName,
      if (type == 'grocery') 'price': itemPrice,
      'image': itemImage,
      'quantity': 1,
      // Conditionally include the 'service' key
      if (type == 'laundry') 'service': servicesList,
    };

    cartItems.add(newItem);

    final token = box.read('access_token');
    if (token != null) {
      postCartItems(
        newItem,
      ).then((success) {
        if (success) {
          fetchedcartItems.add(newItem);
          if (selectedServices != null) {
            selectedServices.clear();
          }
        } else {
          //Get.snackbar('Error', 'Failed to update cart.');
        }
      });
      // postCartItems1(newItem,).then((success) {
      //   if (success) {
      //     fetchedcartItems.add(newItem);
      //   } else {
      //     //Get.snackbar('Error', 'Failed to update cart.');
      //   }
      // });
    } else {
      saveCartItems();
      update();
      print('update');
    }
  }

  void updateQuantity(int productId, int change) {
    if (isLoggedIn()) {
      final itemIndex = fetchedcartItems
          .indexWhere((item) => item['product_id'] == productId);
      if (itemIndex >= 0) {
        fetchedcartItems[itemIndex]['quantity'] = change;

        // Remove the item if quantity becomes zero or less
        // if (fetchedcartItems[itemIndex]['quantity'] <= 0) {
        //   fetchedcartItems.removeAt(itemIndex);
        // } else {
        //   fetchedcartItems.refresh();
        // }
        // saveCartItems();
        final token = box.read('access_token');
        if (token != null) {
          postCartItems(fetchedcartItems[itemIndex]);
          // postCartItems1(fetchedcartItems[itemIndex]);
        }
      }
    } else {
      final itemIndex =
          cartItems.indexWhere((item) => item['product_id'] == productId);
      if (itemIndex >= 0) {
        cartItems[itemIndex]['quantity'] += change;

        // Remove the item if quantity becomes zero or less
        if (cartItems[itemIndex]['quantity'] <= 0) {
          cartItems.removeAt(itemIndex);
        } else {
          cartItems.refresh();
        }
        saveCartItems();
      }
    }
  }

  // Future<void> placeOrder() async {
  //   // Logic to place the order...
  //   // Assume order is placed successfully
  //
  //   // After successful order placement
  //   clearLocalCart(); // Clear the cart
  //   // Show success message or navigate to a different page if needed
  //   Get.snackbar("Success", "Your order has been placed!");
  // }

  bool isInCart(int productId) {
    return cartItems.any((item) => item['product_id'] == productId);
  }

  List<Map<String, dynamic>> getCartItems() {
    if (GetStorage().read('access_token') == null) {
      return cartItems;
    } else {
      return fetchedcartItems;
    }
  }

  // void posticonCartItems(
  //     int productId, String itemName, String itemPrice, String itemImage) {
  //   final token = box.read('access_token');
  //
  //   if (token == null) {
  //     toggleCart(productId, itemName, itemPrice, itemImage);
  //   } else {
  //     postCartItems(token);
  //   }
  // }

  Future<void> removeItemFromCart(int productId) async {
    final token = box.read('access_token');
    if (token != null) {
      try {
        final response = await http.post(
          Uri.parse(Api.CartRemove),
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
          body: jsonEncode({
            "product_id": productId,
          }),
        );

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          if (data['success']) {
            print(data['message']);
            removeItemLocally(
                productId); // Ensure local removal happens only on success
            int currentQuantity = int.tryParse(total_quantity.value) ?? 0;
            if (currentQuantity > 0) {
              total_quantity.value = (currentQuantity - 1).toString();
            }
          } else {
            print("Failed to remove item from cart: ${data['message']}");
          }
        } else {
          print("Failed to remove item. Status code: ${response.statusCode}");
        }
      } catch (e) {
        print("Error removing item: $e");
      }
    } else {
      removeItemLocally(productId);
      // Handle unauthenticated users
    }
  }

  void removeItemLocally(int productId) {
    // Remove item from fetched cart
    final itemIndex =
        fetchedcartItems.indexWhere((item) => item['product_id'] == productId);
    if (itemIndex >= 0) {
      print("Deleted item from fetched cart: ${fetchedcartItems[itemIndex]}");
      fetchedcartItems.removeAt(itemIndex);
      fetchedcartItems.refresh();
    }

    // Remove item from local cart
    final localItemIndex =
        cartItems.indexWhere((item) => item['product_id'] == productId);
    if (localItemIndex >= 0) {
      print(
          "Deleted item from local cart: ${cartItems[localItemIndex]}"); // Corrected to use localItemIndex
      cartItems.removeAt(localItemIndex);
      cartItems.refresh();
      // saveCartItems(); // Uncomment if needed
    }
  }

  void removeFromCart(
      String itemName, String itemPrice, String itemImage, String type) {
    final itemIndex = cartItems.indexWhere((item) => item['name'] == itemName);
    if (itemIndex >= 0) {
      cartItems.removeAt(itemIndex);
      cartItems.refresh();
      saveCartItems();
    }
  }

  void printStoredItems() {
    final storedItems = box.read('cartItems');
    if (storedItems != null && storedItems.isNotEmpty) {
      print('Stored Cart Items: $storedItems');
    } else {
      print('No items found in local storage.');
    }
  }

  Future<bool> postCartItems(Map<String, dynamic> cartItem) async {
    final String token = box.read('access_token');
    final String? selectedShopId = GetStorage().read('selected_shop_id');

    if (selectedShopId == null) {
      Get.snackbar('Error', "'shop_id' is missing.",
          snackPosition: SnackPosition.BOTTOM);
      return false;
    }

    // Determine the type dynamically.
    String type = cartItem['type'] ?? 'grocery';
    if (type == 'promotion') {
      type = 'grocery';
    }

    // Construct the body based on the type.
    final body = {
      'type': type,
      'shop_id': selectedShopId,
      'items': [
        if (type == 'grocery')
          {
            'variant_id': cartItem['variant_id'],
            'product_id': cartItem['product_id'],
            'quantity': cartItem['quantity'],
            'price': cartItem['price'],
            "promotion_item_id": cartItem['promotion_item_id']
          }
        else if (type == 'laundry')
          {
            'variant_id': cartItem['variant_id'],
            'product_id': cartItem['product_id'],
            'quantity': cartItem['quantity'],
            'services': cartItem['service'],
          }
      ],
    };

    try {
      final response = await http.post(
        Uri.parse(Api.CartPost),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          await fetchCartItems();
          return true;
        } else {
          print("Failed to add items to cart: ${data['message']}");
          Get.snackbar('Error', data['message'],
              snackPosition: SnackPosition.BOTTOM);
          return false;
        }
      } else {
        print('Error: ${response.statusCode} - ${response.reasonPhrase}');
        Get.snackbar(
          'Error',
          'Failed to add items to cart. Status Code: ${response.statusCode}',
          snackPosition: SnackPosition.BOTTOM,
        );
        return false;
      }
    } catch (e) {
      print('Error occurred: $e');
      Get.snackbar('Error', 'An unexpected error occurred: $e',
          snackPosition: SnackPosition.BOTTOM);
      return false;
    }
  }

  Future<void> fetchCartItems() async {
    GetStorage Box = GetStorage();
    final String token = box.read('access_token');
    final String? selectedShopId = GetStorage().read('selected_shop_id');

    if (selectedShopId == null) {
      print('No shop selected');
      return;
    }
    String Type = Box.read('selectedButton') ?? 'grocery';

    if (Type == 'promotion') {
      Type = 'grocery';
    }

    String baseUri =
        Type == 'grocery' ? Api.CartGetgrocery : Api.CartGetlaundry;

    final uri = Uri.parse(baseUri).replace(queryParameters: {
      'shop_id': selectedShopId,
      'type': Type,
    });

    try {
      final response = await http.get(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['success'] == true && data['data'] != null) {
          final items = data['data']['items'];
          userData.value = data['data']['user'];

          if (userData.value != null &&
              userData.value!['latitude'] != null &&
              userData.value!['longitude'] != null) {
            userLocation.value = LatLng(
              double.tryParse(userData.value!['latitude']) ?? 24.4971,
              double.tryParse(userData.value!['longitude']) ?? 54.4060,
            );
          }
          if (items != null && items.isNotEmpty) {
            // Add type to each item before storing
            final typedItems =
                List<Map<String, dynamic>>.from(items).map((item) {
              return {...item, 'type': Type};
            }).toList();
            fetchedcartItems.assignAll(typedItems);
          } else {
            fetchedcartItems.clear();
          }
          total_amount.value = data['data']['total_amount'];
          total_quantity.value = data['data']['total_quantity'].toString();
          delivery_charge.value = data['data']['delivery_charge'].toString();
        } else {
          fetchedcartItems.clear();
        }
      }
    } catch (e) {
      // Handle error
    }
  }

  double convertToDouble(String amount) {
    final numericString = amount.replaceAll(RegExp(r'[^0-9.]'), '');
    return double.tryParse(numericString) ?? 0.0;
  }

  Future<void> postOrder() async {
    GetStorage bix = GetStorage();
    // final DeliveryTimeController controller =
    // Get.find<DeliveryTimeController>();
    // final CollectionTimeController collectionTimecontroller =
    // Get.find<CollectionTimeController>();

    // final BottomNavController bottomNavController =
    // Get.find<BottomNavController>();
    final String token = box.read('access_token');

    print('count: ${total_quantity}');

    print('method: $selectedPaymentMethod');

    double totalAmount = convertToDouble(totalPrice);
    double delivery = convertToDouble(
        delivery_charge.value.isNotEmpty ? delivery_charge.value : '0.0');

    print('amount: $totalAmount');

    List<Map<String, dynamic>> items = getCartItems().map((item) {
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
    final String tipToSend =
        selectedTip.value == 'Custom' && customTipAmount.value.isNotEmpty
            ? customTipAmount.value
            : selectedTip.value.isNotEmpty
                ? selectedTip.value
                : '0.00';

    final String? selectedShopId = GetStorage().read('selected_shop_id');

    if (selectedShopId == null) {
      Get.snackbar('Error', 'No shop selected',
          snackPosition: SnackPosition.BOTTOM);
      return;
    }

    final Map<String, dynamic> body = {
      "type": bix.read('selectedButton') ?? 'grocery',
      "shop_id": selectedShopId,
      "payment": {
        "method": selectedPaymentMethod.value.toString().split('.').last,
      },
      "delivery_charge": delivery,
      "service_charge": "0.00",
      "tip": tipToSend,
      "special_request": "${specialRequest}",
      "instractions": instractionsForApi,
      "total": {
        "count": total_quantity.value,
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

      print("body$body");
      print("specialRequest$specialRequest");
      print("tipToSend$tipToSend");
      print("selectedPaymentMethod.value${selectedPaymentMethod.value}");
      print(response.request);
      if (response.statusCode == 200) {
        print("tipToSesssnd$tipToSend");
        print("dhdhd$body");
        print('Order placed successfully: ${response.body}');
        // Try to extract orderId and orderDate from response
        String? createdOrderId;
        String? createdOrderDate;
        try {
          final Map<String, dynamic> respJson = json.decode(response.body);
          dynamic dataNode = respJson['data'] ?? respJson;
          if (dataNode is Map<String, dynamic>) {
            if (dataNode.containsKey('order') &&
                dataNode['order'] is Map<String, dynamic>) {
              final orderNode = dataNode['order'] as Map<String, dynamic>;
              if (orderNode['id'] != null)
                createdOrderId = orderNode['id'].toString();
              if (createdOrderId == null && orderNode['order_id'] != null) {
                createdOrderId = orderNode['order_id'].toString();
              }
              final dynamic dateCandidate = orderNode['created_at'] ??
                  orderNode['date'] ??
                  orderNode['order_date'];
              if (dateCandidate != null)
                createdOrderDate = dateCandidate.toString();
            }
            if (createdOrderId == null && dataNode['order_id'] != null) {
              createdOrderId = dataNode['order_id'].toString();
            }
            if (createdOrderId == null && dataNode['id'] != null) {
              createdOrderId = dataNode['id'].toString();
            }
            if (createdOrderDate == null) {
              final dynamic dateCandidate = dataNode['created_at'] ??
                  dataNode['date'] ??
                  dataNode['order_date'];
              if (dateCandidate != null)
                createdOrderDate = dateCandidate.toString();
            }
          }
        } catch (e) {
          
        }
        clearLocalCart();
        GetStorage().remove('status');
        if (selectedPaymentMethodss.value.toLowerCase() == 'cash' ||
            selectedPaymentMethodss.value.toLowerCase() == 'card') {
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

          Future.delayed(Duration(seconds: 4), () {
            Get.offAll(() => Completedpage(
                orderId: createdOrderId, orderDate: createdOrderDate));
          });
        } else {
          Get.offAll(() => CustomBottomNavBar());
        }
        // Get.offAll(() => CustomBottomNavBar());
        Get.snackbar(
          'Order Success',
          'Your order has been placed successfully!',
          snackPosition: SnackPosition.BOTTOM,
          duration: Duration(seconds: 1),
        );
      } else {
        print(
            'Failed to place order: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('Error: $e');
    }
  }

  void resetPaymentSelection() {
    selectedPaymentMethod.value = null;
    selectedTip.value = '';
    customTipAmount.value = '';
  }

  int get localCartItemCount =>
      cartItems.where((item) => item['type'] == selectedCategory.value).length;

  int get serverCartItemCount => fetchedcartItems.length;

  int get localItemCount => cartItems
      .where((item) => item['type'] == selectedCategory.value)
      .fold(0, (sum, item) => sum + (item['quantity'] as int));

  int get serverItemCount =>
      fetchedcartItems.fold(0, (sum, item) => sum + (item['quantity'] as int));

  bool isLoggedIn() {
    final accessToken = box.read('access_token');
    return accessToken != null && accessToken.isNotEmpty;
  }

  var selectedCategory = 'grocery'.obs;
  var isLoading = false.obs;
  Future<void> updateCategory(String category) async {
    selectedCategory.value = category;
    box.write('selectedButton', category);
    isLoading.value = true;
    update();

    try {
      if (isLoggedIn()) {
        await fetchCartItems();
      }
    } finally {
      isLoading.value = false;
      update();
    }
  }
  //
  // Future<void> fetchCoordinates(String address) async {
  //   if (address.isEmpty) return;
  //   try {
  //     isLoading.value = true;
  //     List<Location> locations = await locationFromAddress(address);
  //     if (locations.isNotEmpty) {
  //       currentLocation.value = LatLng(locations[0].latitude, locations[0].longitude);
  //     }
  //   } catch (e) {
  //     Get.snackbar('Error', 'Failed to fetch location: $e');
  //   } finally {
  //     isLoading.value = false;
  //   }
  // }
  // Future<void> getCurrentLocation() async {
  //   isLoading.value = true;
  //   try {
  //     Position position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
  //     currentLocation.value = LatLng(position.latitude, position.longitude);
  //   } catch (e) {
  //     // Handle error (e.g., permission denied)
  //     print(e);
  //   } finally {
  //     isLoading.value = false;
  //   }
  // }

  // Future<String?> initiatePayment() async {
  //   final user = userData.value!;
  //   try {
  //     print("Billing Details:");
  //     print("Name: John Doe");
  //     print("Email: john.doe@example.com");
  //     print("Phone: 528636596");
  //     print("City: Dubai");
  //     print("Country: AE");

  //     String message = await TelrPaymentGateway.callTelRForTransaction(
  //       store_id: '31730',
  //       key: '6QsRj-Wxw7S@R6sz',
  //       amount: totalPrice.toString(),
  //       app_install_id: "123456",
  //       app_name: "Grocery",
  //       app_user_id: "12345",
  //       app_version: "1.0.0",
  //       sdk_version: "123",
  //       mode: "1",
  //       tran_type: 'sale',
  //       tran_cart_id: "1003",
  //       desc: "Test Payment",
  //       tran_lang: 'EN',
  //       tran_currency: 'AED',
  //       bill_city: "Dubai",
  //       bill_country: "AE",
  //       bill_region: "Dubai",
  //       bill_address: "${user['address']??'N/A'}",
  //       bill_first_name: "${user['name']??'N/A'}",
  //       bill_last_name: "",
  //       bill_title: "Mr",
  //       bill_email: "${user['email']??'N/A'}",
  //       bill_phone: "528636596",
  //     ) ?? 'Unknown Message';

  //     print("Telr Payment Response: $message");

  //     // Show loading animation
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

  //     // Handle different payment statuses
  //     if (message.toUpperCase() == 'SUCCESS') {
  //       print('Success: Payment Successful');
  //       await Future.delayed(Duration(seconds: 4), () {
  //         Get.back(); // Close the dialog
  //         postOrder(); // Process the successful order
  //       });
  //     } else {
  //       // Payment failed or declined
  //       print('Failed: Payment Failed - $message');
  //       await Future.delayed(Duration(seconds: 2), () {
  //         Get.back(); // Close the dialog
  //         Get.back(); // Go back to previous page
  //         Get.snackbar(
  //           'Payment Declined',
  //           'Your transaction was declined. Please try another payment method.',
  //           backgroundColor: Colors.red,
  //           colorText: Colors.white,
  //           duration: Duration(seconds: 5),
  //         );
  //       });
  //     }
  //   } catch (e) {
  //     print("Error occurred during payment process: $e");
  //     Get.back(); // Close any open dialogs
  //     Get.snackbar(
  //       'Error',
  //       'Something went wrong with the payment process',
  //       backgroundColor: Colors.red,
  //       colorText: Colors.white,
  //     );
  //   }
  //   return null;
  // }

  Future<void> login() async {
    try {
      String? fcmToken = GetStorage().read('fcm_token');
      final response = await http.post(
        Uri.parse(Api.Login),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'mobile_no': numberController.text,
          'password': passwordController.text,
          'fcm_token': fcmToken,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print(response.body);
        if (data is Map<String, dynamic>) {
          String? accessToken = data['access_token'];
          String? userType = data['user_type'];
          Map<String, dynamic>? user = data['user'];
          print('Access Token: $accessToken');
          print('User Type: $userType');
          print(user);
          if (accessToken != null && userType != null && user != null) {
            box.write('access_token', accessToken);
            box.write('user_type', userType);
            box.write('user', user);
            print("USErrrrrrrr");
            if (user.containsKey('id') && user.containsKey('shop_id')) {
              box.write('user_id', user['id']);
              box.write('shop_id', user['shop_id']);
              box.write('mobile_no', user['mobile_no']);
            }
            box.write('isLoggedIn', true);
            Get.snackbar('Success', 'Login successful');
            GetStorage().write('status', '0');
            print('FCM Token after successful login: $fcmToken');
            if (cartItems.isNotEmpty) {
              for (var cartItem in cartItems) {
                await postCartItems(
                  cartItem,
                );
              }
            }
            clearLocalCart();
            await Future.delayed(Duration(seconds: 1));
            Get.offAll(() => CustomBottomNavBar());
          } else {
            Get.snackbar(
                'Error', 'Login failed: Access token or user type not found');
          }
        } else {
          Get.snackbar('Error', 'Login failed: Unexpected response format');
        }
      } else {
        Get.snackbar('Error', 'Login failed: ${response.reasonPhrase}');
      }
    } catch (e) {
      Get.snackbar('Error', 'An error occurred: ${e.toString()}');
      print("${e.toString()}");
    }
  }
  // Future<bool> processApplePayResult(paymentResult) async {
  //   try {
  //     // 1. Verify payment with your server
  //     final verificationResponse = await verifyPaymentWithServer(paymentResult);
  //
  //     // 2. Process the payment
  //     if (verificationResponse['success']) {
  //       return true;
  //     }
  //     return false;
  //   } catch (e) {
  //     print('Apple Pay processing error: $e');
  //     return false;
  //   }
  // }
  //
  // Future<Map<String, dynamic>> verifyPaymentWithServer(dynamic paymentResult) async {
  //   // Implement your server-side verification logic
  //   // This typically involves sending the payment token to your backend
  //   // and waiting for confirmation from Apple/your payment processor
  // }
}
