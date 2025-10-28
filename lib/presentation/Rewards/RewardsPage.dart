import 'package:armaan_mini_market/data/apiClient/api.dart';
import 'package:flutter/material.dart';
import 'package:armaan_mini_market/constants/app_colors.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../Cart/cart_controller.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class RewardsController extends GetxController {
  var transactions = <Transaction>[].obs;
  var isLoading = false.obs;
  var userData = Rx<Map<String, dynamic>?>(null);
  var showTransactions = false.obs;
  final hasLoadedInitialData = false.obs;
  final errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchUserData(); // Fetch user data immediately when controller initializes
  }

  Future<void> fetchUserData() async {
    try {
      isLoading.value = true;
      final url = Uri.parse('${Api.BaseUrl}/api/rewards');
      final String? token = GetStorage().read('access_token');
      final headers = {'Authorization': 'Bearer $token'};

      final response = await http.get(url, headers: headers);
      final jsonData = json.decode(response.body);

      if (jsonData['success']) {
        userData.value = jsonData['data']['user'];
        hasLoadedInitialData.value = true;
      }
    } catch (e) {
      errorMessage.value = "Error loading user data: $e";
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchTransactions() async {
    try {
      isLoading.value = true;
      final url = Uri.parse('${Api.BaseUrl}/api/rewards');
      final String? token = GetStorage().read('access_token');
      final headers = {'Authorization': 'Bearer $token'};

      final response = await http.get(url, headers: headers);
      final jsonData = json.decode(response.body);

      if (jsonData['success']) {
        final List list = jsonData['data']['transactions'];
        transactions.value = list.map((e) => Transaction.fromJson(e)).toList();
        userData.value = jsonData['data']['user']; // Update user data if needed
        hasLoadedInitialData.value = true;
      }
    } catch (e) {
      errorMessage.value = "Error loading transactions: $e";
    } finally {
      isLoading.value = false;
    }
  }
}

class RewardsPage extends StatelessWidget {
  const RewardsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final RewardsController controller = Get.put(RewardsController());

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text("Reward Point", style: TextStyle(color: Colors.white)),
        iconTheme: IconThemeData(color: Colors.white),
        backgroundColor: AppColors.primary,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 20),
            Obx(() {
              // Show loading only if we haven't loaded user data yet
              if (controller.userData.value == null &&
                  controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }

              // Show error if something went wrong
              if (controller.errorMessage.value.isNotEmpty) {
                return Center(child: Text(controller.errorMessage.value));
              }

              // Show the reward points card with available data
              final rewardPoints = controller
                      .userData.value?['total_reward_points']
                      ?.toDouble() ??
                  0.0;
              final userName = controller.userData.value?['name'] ?? '';

              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFF2E2E), Color(0xFFFFC371)],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Reward Point",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            rewardPoints.toStringAsFixed(2),
                            style: const TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: Colors.yellow,
                            ),
                          ),
                          const SizedBox(height: 5),
                          const Text(
                            "1000 Points = 5 AED",
                            style: TextStyle(color: Colors.white, fontSize: 12),
                          ),
                          const SizedBox(height: 15),
                          Text(
                            userName.toUpperCase(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Image.asset(
                      'assets/Gift.png',
                      height: 80,
                      width: 80,
                    )
                  ],
                ),
              );
            }),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Align(
                alignment: Alignment.centerLeft,
                child: GestureDetector(
                  onTap: () {
                    if (!controller.showTransactions.value) {
                      // Only fetch if we haven't loaded transactions yet
                      if (controller.transactions.isEmpty) {
                        controller.fetchTransactions();
                      }
                      controller.showTransactions.value = true;
                    } else {
                      controller.showTransactions.value = false;
                    }
                  },
                  child: Obx(() => Text(
                        controller.showTransactions.value
                            ? 'Hide Transactions'
                            : 'See Transactions',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      )),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Obx(() {
              if (!controller.showTransactions.value) {
                return const SizedBox();
              }

              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }

              if (controller.transactions.isEmpty) {
                return const Center(child: Text("No transactions found."));
              }

              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: controller.transactions.length,
                itemBuilder: (context, index) {
                  final transaction = controller.transactions[index];
                  final order = transaction.order;

                  return Card(
                    margin:
                        const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    elevation: 4,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Order #${order?.orderId ?? 'N/A'}",
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          _infoRow(Icons.stars, "Points Used",
                              "${transaction.points}"),
                          _infoRow(Icons.swap_horiz, "Transaction Type",
                              transaction.type),
                          _infoRow(Icons.date_range, "Order Date",
                              order?.orderDate ?? "N/A"),
                          _infoRow(Icons.delivery_dining, "Delivery Date",
                              order?.deliveryDate ?? "N/A"),
                          _infoRow(Icons.payment, "Payment Method",
                              order?.paymentMethod ?? "N/A"),
                          _infoRow(Icons.info_outline, "Status",
                              order?.status ?? "N/A"),
                        ],
                      ),
                    ),
                  );
                },
              );
            })
          ],
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.blueGrey),
          const SizedBox(width: 8),
          Text(
            "$label: ",
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(color: Colors.black87),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class Transaction {
  final int id;
  final int userId;
  final int orderId;
  final String orderDate;
  final double points; // <-- Change this to double
  final String type;
  final String createdAt;
  final String updatedAt;
  final Order order;

  Transaction({
    required this.id,
    required this.userId,
    required this.orderId,
    required this.orderDate,
    required this.points,
    required this.type,
    required this.createdAt,
    required this.updatedAt,
    required this.order,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'],
      userId: json['user_id'],
      orderId: json['order_id'],
      orderDate: json['order_date'],
      points: json['points'].toDouble(), // <-- Ensure it's parsed as double
      type: json['type'],
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
      order: Order.fromJson(json['order']),
    );
  }
}

class Order {
  final int id;
  final String orderId;
  final String orderDate;
  final int userId;
  final int? staffId;
  final String type;
  final String collectionDate;
  final String collectionTimeFrom;
  final String collectionTimeTo;
  final String deliveryDate;
  final String timeSlotFrom;
  final String timeSlotTo;
  final String paymentMethod;
  final String? paymentChange;
  final int totalCount;
  final String totalAmount;
  final String deliveryCharge;
  final String status;
  final bool? isConfirmed;
  final String createdAt;
  final String updatedAt;

  Order({
    required this.id,
    required this.orderId,
    required this.orderDate,
    required this.userId,
    this.staffId,
    required this.type,
    required this.collectionDate,
    required this.collectionTimeFrom,
    required this.collectionTimeTo,
    required this.deliveryDate,
    required this.timeSlotFrom,
    required this.timeSlotTo,
    required this.paymentMethod,
    this.paymentChange,
    required this.totalCount,
    required this.totalAmount,
    required this.deliveryCharge,
    required this.status,
    this.isConfirmed,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'],
      orderId: json['order_id'],
      orderDate: json['order_date'],
      userId: json['user_id'],
      staffId: json['staff_id'],
      type: json['type'],
      collectionDate: json['collection_date'],
      collectionTimeFrom: json['collection_time_from'],
      collectionTimeTo: json['collection_time_to'],
      deliveryDate: json['delivery_date'],
      timeSlotFrom: json['time_slot_from'],
      timeSlotTo: json['time_slot_to'],
      paymentMethod: json['payment_method'],
      paymentChange: json['payment_change'],
      totalCount: json['total_count'],
      totalAmount: json['total_amount'],
      deliveryCharge: json['delivery_charge'],
      status: json['status'],
      isConfirmed:
          json['is_confirmed'] == null ? null : json['is_confirmed'] == 1,
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'order_id': orderId,
      'order_date': orderDate,
      'user_id': userId,
      'staff_id': staffId,
      'type': type,
      'collection_date': collectionDate,
      'collection_time_from': collectionTimeFrom,
      'collection_time_to': collectionTimeTo,
      'delivery_date': deliveryDate,
      'time_slot_from': timeSlotFrom,
      'time_slot_to': timeSlotTo,
      'payment_method': paymentMethod,
      'payment_change': paymentChange,
      'total_count': totalCount,
      'total_amount': totalAmount,
      'delivery_charge': deliveryCharge,
      'status': status,
      'is_confirmed': isConfirmed,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }
}
