import 'dart:convert';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import '../../data/apiClient/api.dart';
import '../../data/models/replace_model.dart';

class MissingItemController extends GetxController {
  final int itemId;

  MissingItemController(this.itemId);

  Future<ReplaceOrder?> fetchOrder() async {
    // Read token from storage
    final String? token = GetStorage().read('access_token'); // Token can be null

    // Check if the token is null or empty
    if (token == null || token.isEmpty) {
      print('Error: Access token is missing or invalid.');
      throw Exception('Access token is missing or invalid');
    }

    try {
      final response = await http.get(
        Uri.parse('${Api.ApiUrl}/orders/replace/$itemId'), // Use itemId in the URL
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        // Check if the response body is not empty
        if (response.body.isNotEmpty) {
          final data = json.decode(response.body);
          ResponseModel responseModel = ResponseModel.fromJson(data);
          return responseModel.data; // Return the order data
        } else {
          print('Error: Response body is empty');
          return null; // Return null if the response body is empty
        }
      } else {
        // Handle different HTTP status codes
        print('Error: ${response.statusCode}');
        print('Response: ${response.body}');
        throw Exception('Failed to load order, status code: ${response.statusCode}');
      }
    } catch (e) {
      // Handle any errors that occur during the request
      print('Error: $e');
      throw Exception('Failed to load order');
    }
  }
}
