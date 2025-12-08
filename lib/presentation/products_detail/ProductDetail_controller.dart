import 'dart:convert';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';

import '../../data/apiClient/api.dart';
import '../../data/models/ProductDetail_model.dart';

class ProductController extends GetxController {
  // Observable for product data
  var isLoading = true.obs;
  var productData =
      Rxn<Product>(); // Use Rxn<Product> to handle null product data
  var errorMessage = ''.obs;
  RxBool isDescriptionExpanded = false.obs;

  // Fetch product data based on productId
  Future<ProductResponse> fetchProductData(int productId) async {
    final url = Uri.parse("${Api.ApiUrl}/products/$productId");

    try {
      isLoading(true);
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);

        // Check if the response indicates no data found
        if (responseData["success"] == true &&
            responseData["message"] == "No data found!") {
          errorMessage.value = "No data found";
          throw Exception(errorMessage.value);
        }

        // Return the parsed ProductResponse object
        return ProductResponse.fromJson(responseData);
      } else {
        errorMessage.value = "Failed to load product data";
        throw Exception(errorMessage.value);
      }
    } catch (e) {
      errorMessage.value = "Error: $e";
      print("Error: $e");
      throw Exception(errorMessage.value);
    } finally {
      isLoading(false);
    }
  }

  void toggleDescriptionExpansion() {
    isDescriptionExpanded.value = !isDescriptionExpanded.value;
  }
}
