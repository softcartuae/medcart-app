import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:armaan_mini_market/data/apiClient/api.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:developer';

import '../../../data/models/notification_model.dart';

class NotificationController extends GetxController {
  final notifications = <NotificationModel>[].obs;
  final isLoading = true.obs;
  final unreadCount = 0.obs;
  final count = 0.obs;
  final String? token = GetStorage().read('access_token');
  final int? userId = GetStorage().read('user_id');
  // final String? selectedStoreId = GetStorage().read('selected_shop_id');

  Future<void> fetchNotifications() async {
    if (userId == null) {
      log('User ID is not available');
      isLoading.value = false;
      return;
    }

    isLoading.value = true;
    final String? selectedStoreId = GetStorage().read('selected_shop_id');
    if (selectedStoreId == null) {
      log('Shop ID is not available');
      isLoading.value = false;
      return;
    }
    final url = Uri.parse(
        '${Api.ApiUrl}/notifications?shop_id=$selectedStoreId&user_id=$userId');

    try {
      final response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        print(response.request);
        print(token);
        final responseData = json.decode(response.body);
        if (responseData['success']) {
          count.value = responseData['count'];
          final fetchedNotifications = (responseData['data'] as List)
              .map((item) => NotificationModel.fromJson(item))
              .toList();
          notifications.assignAll(fetchedNotifications);
          unreadCount.value =
              fetchedNotifications.where((n) => !n.isRead).length;
        }
      } else {
        print(
            'Failed to load notifications. Status code: ${response.statusCode}');
        print('Response body: ${response.body}');
      }
    } catch (e) {
      print('Error fetching notifications: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> markNotificationAsRead(int notificationId) async {
    final String? token = GetStorage().read('access_token');

    try {
      final response = await http.post(
        Uri.parse("${Api.ApiUrl}/notifications"),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: json.encode({
          "notification_id": notificationId,
        }),
      );

      if (response.statusCode == 200) {
        print(response.body);
        final jsonData = json.decode(response.body);
        if (jsonData['success'] == true) {
          final index = notifications.indexWhere((n) => n.id == notificationId);
          if (index != -1) {
            notifications[index].isRead = true;
            notifications.refresh();
          }

          unreadCount.value = notifications.where((n) => !n.isRead).length;
        } else {
          print('Failed to mark notification as read: ${jsonData['message']}');
        }
      } else {
        print(
            'Failed to mark notification as read. Status code: ${response.statusCode}');
      }
    } catch (e) {
      print('Error marking notification as read: $e');
    }
  }

  Future<void> clearAllNotifications() async {
    final String? token = GetStorage().read('access_token');
    final String? selectedShopId = GetStorage().read('selected_shop_id');

    if (selectedShopId == null) {
      print('No shop selected');
      return;
    }

    try {
      final response = await http.post(
        Uri.parse("${Api.ApiUrl}/notifications/delete"),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: json.encode({
          "shop_id": selectedShopId,
          "user_id": userId,
        }),
      );

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        if (jsonData['success'] == true) {
          // Clear the local notifications list
          notifications.clear();

          // Reset the counts
          count.value = 0;
          unreadCount.value = 0;

          print('Notifications deleted successfully');
        } else {
          print('Failed to delete notifications: ${jsonData['message']}');
        }
      } else {
        print(
            'Failed to delete notifications. Status code: ${response.statusCode}');
      }
    } catch (e) {
      print('Error clearing notifications: $e');
    }
  }

  @override
  void onInit() {
    super.onInit();
    fetchNotifications();
  }
}
