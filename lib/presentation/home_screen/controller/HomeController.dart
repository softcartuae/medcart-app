import 'dart:convert';

import 'package:get/get.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';
import 'package:http/http.dart'as http;

class HomeController extends GetxController {
  var selectedCategory = 0.obs; // To track the selected category
  var selectedBottomNavItem = 0.obs; // To track the selected bottom nav item
  var currentIndex = 0.obs; // To track the current carousel slider index
  var carouselImages = <String>[].obs; // List for image URLs
  // List of images for the carousel slider


  @override
  void onInit() {
    super.onInit();
    fetchCarouselData();
  }

  Future<void> fetchCarouselData() async {
    const String url = 'https://tackletips.in/api/index';
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        final List sliders = data['data']['slider'];
        carouselImages.value = sliders
            .map((slider) => "https://tackletips.in/uploads/home-slider/${slider['img_name']}")
            .toList();
      } else {
        throw Exception('Failed to load carousel data');
      }
    } catch (e) {
      print('Error fetching carousel data: $e');
    }
  }
}