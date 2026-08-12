import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../../../data/apiClient/api.dart';
import '../../../data/models/splash_model.dart';
import '../../bottomnav/page/bottom_nav.dart';
import '../../shop.dart';
import '../../shop_controller.dart';

import '../../home_screen/controller/home_controller.dart';

class SplashController extends GetxController {
  SplashScreenModel? splashData;

  @override
  void onInit() {
    super.onInit();
    // Pre-initialize HomeController to fetch home categories/promotions during splash screen
    Get.put(HomeController(), permanent: true);
    fetchSplashImage().then((_) => _init());
  }

  Future<void> fetchSplashImage() async {
    try {
      final response =
          await http.get(Uri.parse('${Api.ApiUrl}/splash-screens'));
      if (response.statusCode == 200) {
        print(response.request);
        print(response.body);
        final data = json.decode(response.body);
        final splashResponse = SplashResponse.fromJson(data);

        if (splashResponse.success) {
          splashData = splashResponse.data;
          update(); // Notify GetBuilder to rebuild the UI with the loaded splash image
        }
      }
    } catch (e) {
      print("Error fetching splash screen: $e");
    }
  }

  Future<void> _init() async {
    await Future.delayed(const Duration(seconds: 2)); // Reduced delay to 2 seconds for faster launch

    final box = GetStorage(); // Initialize GetStorage
    bool isLoggedIn = box.read('isLoggedIn') ?? false;
    bool isSignUp = box.read('isSignUp') ?? false;

    final storeController = Get.put(StoreController());

    if (isSignUp || isLoggedIn) {
      GetStorage().write('status', '0');
      Get.offAll(() => CustomBottomNavBar());
    } else {
      if (storeController.shops.length == 1) {
        Get.offAll(() => SelectStorePage());
      }
    }
  }
}
