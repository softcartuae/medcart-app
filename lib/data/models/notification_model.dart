class NotificationResponse {
  final bool success;
  final int count;
  final List<NotificationModel> data;

  NotificationResponse({
    required this.success,
    required this.count,
    required this.data,
  });

  factory NotificationResponse.fromJson(Map<String, dynamic> json) {
    return NotificationResponse(
      success: json['success'],
      count: json['count'],
      data: (json['data'] as List)
          .map((item) => NotificationModel.fromJson(item))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'count': count,
      'data': data.map((item) => item.toJson()).toList(),
    };
  }
}

class NotificationModel {
  final int id;
  final String? orderId;
  final String message;
  final String datetime;
  bool isRead;

  NotificationModel({
    required this.id,
    this.orderId, // Make this optional
    required this.message,
    required this.datetime,
    this.isRead = false,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'],
      orderId: json['order_id'], // Can be null
      message: json['message'],
      datetime: json['datetime'],
      isRead: json['read'] == 1, // Convert int to bool (1 -> true, 0 -> false)
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'order_id': orderId, // Will be null if not set
      'message': message,
      'datetime': datetime,
      'read': isRead ? 1 : 0, // Convert bool to int (true -> 1, false -> 0)
    };
  }
}