import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:armaan_mini_market/data/apiClient/api.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../../data/models/register_model.dart';

class UserController extends GetxController {
  var user = Rxn<UserModel>();
  var isLoading = false.obs;

  Future<UserModel?> fetchUserData() async {
    final String token = GetStorage().read('access_token');

    try {
      isLoading.value = true;
      var response = await http.get(
        Uri.parse("${Api.ApiUrl}/user"),
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
        },
      );
      // print("TTKKNN$token");

      if (response.statusCode == 200) {
        var data = json.decode(response.body);
        user.value = UserModel.fromJson(data['user']);
        return user.value;
      } else {
        Get.snackbar("Error", "Failed to load user data");
        return null;
      }
    } catch (e) {
      // Get.snackbar("Error", "Something went wrong");
      return null;
    } finally {
      isLoading.value = false;
    }
  }
}