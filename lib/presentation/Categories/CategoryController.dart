import 'package:get/get.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';

import '../../data/models/category_models.dart';

class CategoryController extends GetxController {
  final isLoading = true.obs; // Observable for loading state
  final CategoryModel categoryModel = CategoryModel();

  @override
  void onInit() {
    super.onInit();
    // Simulate a network delay to fetch data
    Future.delayed(const Duration(seconds: 2), () {
      isLoading.value = false; // Set loading to false after data is fetched
    });
  }

  final Map<String, List<Map<String, dynamic>>> categoryProducts = {
    'Reel': [
      {'name': 'Okuma Helios SX Spinning Reel  HSX-40', 'price': 500, 'image': 'https://www.tackletips.in/uploads/product/thumb_images/17333775456111.jpg'},
      {'name': 'DAIWA 2024 REVROS R LT SPINNING FISHING REEL  LT5000-CXH', 'price': 200, 'image': 'https://www.tackletips.in/uploads/product/thumb_images/17337210927056.jpg'},
      {'name': 'Okuma Helios SX Spinning Reel  HSX-40', 'price': 500, 'image': 'https://www.tackletips.in/uploads/product/thumb_images/17333775456111.jpg'},
      {'name': 'DAIWA 2024 REVROS R LT SPINNING FISHING REEL  LT5000-CXH', 'price': 200, 'image': 'https://www.tackletips.in/uploads/product/thumb_images/17337210927056.jpg'},
    ],
    'Line': [
      {'name': 'TERRY XTREAM PRO X8 100m  CHARTREUSE GREEN 20LB', 'price': 1000, 'image': 'https://www.tackletips.in/uploads/product/thumb_images/17181753126191.jpg'},
      {'name': 'SHIMANO HARDBULL 8+ 100m  FRESH GREEN 20.6LB', 'price': 1456, 'image': 'https://www.tackletips.in/uploads/product/thumb_images/17249311931514.jpg'},
    ],

  };

  List<Map<String, dynamic>> getProductsByCategory(String categoryName) {
    return categoryProducts[categoryName] ?? [];
  }

}