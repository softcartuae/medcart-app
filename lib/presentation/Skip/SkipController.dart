import 'dart:convert';
import 'package:armaan_mini_market/constants/app_colors.dart';
import 'package:armaan_mini_market/routes/App_Routes.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/cupertino.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:latlong2/latlong.dart';
import '../../data/apiClient/api.dart';
import '../Cart/cart_controller.dart';

class SkipController extends GetxController {
  var isLoading = false.obs;
  var responseMessage = ''.obs;
  final TextEditingController addressController = TextEditingController();
  final TextEditingController numberController = TextEditingController();
  final CartController cartController = Get.find<CartController>();
  // var currentLocation = LatLng(0, 0).obs;
  var currentLocation = Rx<LatLng>(const LatLng(24.4971, 54.4060));
  Future<void> fetchCoordinates(String address) async {
    if (address.isEmpty) return;
    try {
      isLoading.value = true;
      List<Location> locations = await locationFromAddress(address);
      if (locations.isNotEmpty) {
        currentLocation.value =
            LatLng(locations[0].latitude, locations[0].longitude);
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch location: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> getCurrentLocation() async {
    isLoading.value = true;
    try {
      Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);
      currentLocation.value = LatLng(position.latitude, position.longitude);
    } catch (e) {
      // Handle error (e.g., permission denied)
      print(e);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> reverseGeocode(LatLng coordinates) async {
    try {
      isLoading.value = true;
      List<Placemark> placemarks = await placemarkFromCoordinates(
          coordinates.latitude, coordinates.longitude);
      if (placemarks.isNotEmpty) {
        addressController.text =
            '${placemarks[0].name}, ${placemarks[0].locality}, ${placemarks[0].country}';
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch address: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // Future<void> postAddress(BuildContext context) async {
  //   var url = Uri.parse("https://grocery-test.greendomains.in/api/skip-login");
  //
  //   var headers = {
  //     "Cache-Control": "no-cache",
  //     "Content-Type": "multipart/form-data", // Adjusted below in request
  //     "User-Agent": "PostmanRuntime/7.43.3",
  //     "Accept": "*/*",
  //     "Accept-Encoding": "gzip, deflate, br",
  //     "Connection": "keep-alive",
  //     "Accept": "application/json", // Might be overridden by the last Accept
  //   };
  //
  //   var request = http.MultipartRequest("POST", url);
  //   request.headers.addAll(headers);
  //
  //   request.fields['mobile_no'] = '${numberController.text}';
  //   request.fields['address'] = "${addressController.text}";
  //   request.fields['latitude'] = '${currentLocation.value.latitude}';
  //   request.fields['longitude'] = '${currentLocation.value.longitude}';
  //
  //   try {
  //     var response = await request.send();
  //     var responseData = await http.Response.fromStream(response);
  //
  //     print("Response: ${response.statusCode}");
  //
  //     if (response.statusCode == 201) {
  //       print("Success: ${responseData.body}");
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(content: Text('Login successful')),
  //       );
  //     } else {
  //       var errorBody = jsonDecode(responseData.body);
  //       String errorMessage = errorBody['message'] ?? "Something went wrong";
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(content: Text(errorMessage)),
  //       );
  //     }
  //   } catch (e) {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(content: Text("An error occurred: $e")),
  //     );
  //   }
  // }

  Future<void> postAddress(BuildContext context) async {
    final url = Uri.parse('${Api.ApiUrl}/skip-login');
    final headers = {
      "Cache-Control": "no-cache",
      "User-Agent": "PostmanRuntime/7.43.3",
      "Accept": "*/*",
      "Accept-Encoding": "gzip, deflate, br",
      "Connection": "keep-alive",
      "Accept": "application/json",
    };

    final request = http.MultipartRequest('POST', url);
    final shop_id = GetStorage().read('selected_shop_id');
    request.headers.addAll(headers);

    request.fields['mobile_no'] = numberController.text;
    request.fields['shop_id'] = shop_id;
    request.fields['address'] = addressController.text;
    request.fields['latitude'] = currentLocation.value.latitude.toString();
    request.fields['longitude'] = currentLocation.value.longitude.toString();

    try {
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 201) {
        print('Data posted successfully');
        print('Response body: ${response.body}');

        final responseData = jsonDecode(response.body);
        if (responseData['success'] == true) {
          final accessToken = responseData['access_token'];
          final storage = GetStorage();
          storage.write('access_token', accessToken);
          print('Access token stored: $accessToken');
          if (cartController.cartItems.isNotEmpty) {
            for (var cartItem in cartController.cartItems) {
              await cartController.postCartItems(cartItem);
            }
          }
          Get.offNamed(AppRoutes.BottomNav);
          if (responseData['user']['is_delivery'] == false) {
            // Show dialog after navigation
            Future.delayed(const Duration(milliseconds: 500), () {
              showDialog(
                context: Get.context!,
                builder: (context) => AlertDialog(
                  backgroundColor: Colors.white,
                  title: const Text(
                    "Delivery Unavailable",
                    style: TextStyle(
                        color: AppColors.primary, fontWeight: FontWeight.bold),
                  ),
                  content: const Text(
                    "Sorry, Your location is outside of Al Reem area. So delivery not available in your location.",
                  ),
                  actions: [
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pop(); // Close the dialog
                      },
                      child: const Text("OK", style: TextStyle(color: Colors.black)),
                    ),
                  ],
                ),
              );
            });
          }
        }
      } else {
        print('Failed to post data. Status code: ${response.statusCode}');
        print('Response body: ${response.body}');

        final error = jsonDecode(response.body);
        final errorMessage = error['message'] ?? 'Something went wrong';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errorMessage)),
        );
      }
    } catch (e) {
      print('Exception: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('An error occurred: $e')),
      );
    }
  }
}
