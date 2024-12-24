import 'package:fishing_tackles/core/constants/Rest.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../model/Home_Model.dart';

class ApiService {
  final String baseUrl = 'https://tackletips.in/api/index';
  final box = GetStorage();
  Future<ApiResponse?> fetchApiResponse() async {
    try {
      final response = await http.get(Uri.parse(baseUrl));
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        return ApiResponse.fromJson(data['data']);
      } else {
        throw Exception('Failed to load data: ${response.statusCode}');
      }
    } catch (e) {
      print("Error in fetchApiResponse: $e");
      return null;
    }
  }
}
