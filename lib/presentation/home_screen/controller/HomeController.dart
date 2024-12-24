import 'package:get/get.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';
import '../../../tst.dart';
import '../model/Home_Model.dart';
import '../service/HomeServcie.dart';

class HomeController extends GetxController {
  var isLoading = true.obs;
  var apiResponse = Rx<ApiResponse?>(null);
  var activeIndex = 0.obs;

  final ApiService _apiService = ApiService();

  Future<void> fetchApiResponse() async {
    try {
      isLoading.value = true;
      final result = await _apiService.fetchApiResponse();
      if (result != null) {
        apiResponse.value = result;
      } else {
        throw Exception("No data received from the API");
      }
    } catch (e) {
      print("Error in fetchApiResponse: $e");
    } finally {
      isLoading.value = false;
    }
  }

  void setActiveIndex(int index) {
    activeIndex.value = index;
  }
}