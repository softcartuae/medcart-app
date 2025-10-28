import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';
import 'package:get_storage/get_storage.dart';
import 'package:armaan_mini_market/data/apiClient/api.dart';
import 'package:http/http.dart' as http;
import '../../data/models/my_order_model.dart';
import '../../data/models/my_orderview_model.dart';
import '../../data/models/order_model.dart';

class MyOrderController extends GetxController {
  GetStorage box = GetStorage();
  var isLoading = false.obs;
  @override
  void onInit() {
    super.onInit();
    fetchOrder();
  }

  Future<List<myOrder>> fetchOrder() async {
    final String? token = box.read('access_token');
    String? type = box.read('selectedButton') ?? 'grocery';
    final String? selectedShopId = GetStorage().read('selected_shop_id');
    if (type == 'promotion') {
      type = 'grocery';
    }
    final response = await http.get(
      Uri.parse('${Api.ApiUrl}/orders?shop_id=$selectedShopId&type=$type'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      print(token);
      final jsonResponse = json.decode(response.body);
      if (jsonResponse['success']) {
        List<myOrder> orders = (jsonResponse['data'] as List)
            .map((orderData) => myOrder.fromJson(orderData))
            .toList();
        orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        return orders;
      } else {
        throw Exception('Failed to load order data');
      }
    } else {
      throw Exception('Failed to fetch data: ${response.statusCode}');
    }
  }

  Future<Orderview> fetchOrderview(String orderId) async {
    final String? token = box.read('access_token');
    final response = await http.get(
      Uri.parse('${Api.ApiUrl}/orders/$orderId'),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final jsonResponse = json.decode(response.body);
      if (jsonResponse['success']) {
        return Orderview.fromJson(jsonResponse);
      } else {
        throw Exception('Failed to load order data');
      }
    } else {
      throw Exception('Failed to fetch data: ${response.statusCode}');
    }
  }

  Future<void> cancelOrder(String orderId) async {
    final String? token = box.read('access_token');
    final response = await http.post(
      Uri.parse('${Api.ApiUrl}/orders/cancel'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({'order_id': orderId}),
    );

    if (response.statusCode == 200) {
      final jsonResponse = json.decode(response.body);
      Get.back();
      if (jsonResponse['success']) {
        // Get.snackbar(
        //   'Success',
        //   'Order Cancelled',
        //   snackPosition: SnackPosition.BOTTOM,
        //   backgroundColor: Colors.green,
        //   colorText: Colors.white,
        // );
      } else {
        // Get.snackbar(
        //   'Error',
        //   jsonResponse['message'] ?? 'Failed to cancel order',
        //   snackPosition: SnackPosition.BOTTOM,
        //   backgroundColor: AppColors.primary,
        //   colorText: Colors.white,
        // );
      }
    } else {
      // Get.snackbar(
      //   'Error',
      //   'Failed to cancel order: ${response.statusCode}',
      //   snackPosition: SnackPosition.BOTTOM,
      //   backgroundColor: AppColors.primary,
      //   colorText: Colors.white,
      // );
    }
  }
}
