import 'dart:convert';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import '../../data/apiClient/api.dart';
import '../home_screen/controller/home_controller.dart';
import 'WishList_Model.dart';

class WishlistController extends GetxController {
  var wishlist = <WishlistItem>[].obs;
  var isLoading = true.obs;
  var errorMessage = ''.obs;
  final HomeController homeController = Get.find();

  @override
  void onInit() {
    super.onInit();
    fetchWishlist();
  }
  @override
  void onReady() {
    super.onReady();
    fetchWishlist();
  }

  Future<void> fetchWishlist() async {
    try {
      isLoading(true);
      errorMessage('');

      final String? token = GetStorage().read('access_token');
      final String type = GetStorage().read('selectedButton') ?? 'grocery';
      final String? selectedShopId = GetStorage().read('selected_shop_id');

      // Debug print
      print('Fetching wishlist with:');
      print('Token: ${token != null ? "exists" : "null"}');
      print('Type: $type');
      print('Shop ID: $selectedShopId');

      if (token == null) {
        throw 'User not authenticated. Please login again.';
      }

      if (selectedShopId == null) {
        throw 'No shop selected. Please select a shop first.';
      }

      final response = await http.get(
        Uri.parse("${Api.ApiUrl}/wishlists?shop_id=$selectedShopId&type=$type"),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      // Debug print
      print('Wishlist API Response:');
      print('Status: ${response.statusCode}');
      print('Body: ${response.body}');

      if (response.statusCode == 200) {
        print(token);
        final jsonData = json.decode(response.body);

        if (jsonData['success'] == true) {
          final List<dynamic> data = jsonData['data'];
          wishlist.assignAll(data.map((item) => WishlistItem.fromJson(item)).toList());

          // Debug print
          print('Successfully fetched ${wishlist.length} wishlist items');
        } else {
          throw 'API returned success: false';
        }
      } else if (response.statusCode == 401) {
        throw 'Unauthorized. Token might be expired.';
      } else {
        throw 'Failed to load wishlist. Status: ${response.statusCode}';
      }
    } catch (e) {
      errorMessage.value = e.toString();
      print('Error in fetchWishlist: $e');

      // If it's an unauthorized error, you might want to logout the user
      if (e.toString().contains('Unauthorized')) {
        GetStorage().remove('access_token');
      }
    } finally {
      isLoading(false);
    }
  }

  Future<void> removeWishlist(int productId) async {
    try {
      final String type = GetStorage().read('selectedButton') ?? 'grocery';
      final String? selectedShopId = GetStorage().read('selected_shop_id');
      final token = GetStorage().read('access_token');

      if (token == null || selectedShopId == null) {
        throw 'User not authenticated or shop not selected';
      }

      final Map<String, dynamic> body = {
        "type": type,
        "shop_id": selectedShopId,
        "product_id": productId,
      };

      final response = await http.post(
        Uri.parse("${Api.ApiUrl}/wishlists/remove"),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
        body: jsonEncode(body),
      );

      print('Remove wishlist response: ${response.statusCode}, ${response.body}');

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        if (jsonResponse['success'] == true) {
          wishlist.removeWhere((item) => item.productId == productId);
          homeController.wishlist.remove(productId);
          Get.snackbar('Success', 'Product removed from wishlist',
              snackPosition: SnackPosition.BOTTOM);
        } else {
          throw jsonResponse['message'] ?? 'Failed to remove from wishlist';
        }
      } else {
        throw 'Server error: ${response.statusCode}';
      }
    } catch (e) {
      errorMessage.value = e.toString();
      Get.snackbar('Error', e.toString(),
          snackPosition: SnackPosition.BOTTOM);
      print('Error in removeWishlist: $e');
    }
  }
}