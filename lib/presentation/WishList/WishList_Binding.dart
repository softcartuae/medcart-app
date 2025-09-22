import 'package:get/get.dart';
import 'package:armaan_mini_market/presentation/WishList/WishList_Controller.dart';

class WishlistBinding implements Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => WishlistController());
  }
}