import 'package:fishing_tackles/core/constants/Rest.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../model/Home_Model.dart';

class ApiService {
  static Future<ApiResponse?> fetchHomeData() async {
    final url = Uri.parse('${RestApi.Base_URL}/api/index'); // Adjust endpoint as needed
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return ApiResponse.fromJson(data['data']); // Assuming 'data' contains carousel and brands
      } else {
        print('Failed to load home data. Status Code: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('Error in fetchHomeData: $e');
      return null;
    }
  }
}
